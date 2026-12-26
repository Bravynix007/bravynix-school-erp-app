import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_progress.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/sticky_bottom_actions.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_years_repository.dart';
import 'package:bravynix_school_erp/features/files/domain/file_picking.dart';
import 'package:bravynix_school_erp/features/files/domain/file_purpose.dart';
import 'package:bravynix_school_erp/features/files/domain/files_repository.dart';
import 'package:bravynix_school_erp/features/files/presentation/bloc/file_upload_bloc.dart';
import 'package:bravynix_school_erp/features/files/presentation/view/document_upload_field.dart';
import 'package:bravynix_school_erp/features/imports/domain/bulk_import.dart';
import 'package:bravynix_school_erp/features/imports/presentation/bloc/import_bloc.dart';
import 'package:bravynix_school_erp/features/imports/presentation/view/import_column_guide.dart';
import 'package:bravynix_school_erp/features/imports/presentation/view/import_error_text.dart';
import 'package:bravynix_school_erp/features/imports/presentation/view/import_mistake_card.dart';
import 'package:bravynix_school_erp/features/masters/domain/master_entry.dart';
import 'package:bravynix_school_erp/features/masters/presentation/view/master_dropdown.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// School setup → Students or Teachers / Staff → Upload from a file (IMP-01 to IMP-05). Closes with `true` once rows
/// were sent to be added, so the list reads again: that carries on at the server whether or not the screen stays.
class ImportPage extends StatelessWidget {
  const new({required this.kind, required this.institutionId, super.key});

  final ImportKind kind;
  final String institutionId;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => ImportBloc(
          getIt<AcademicYearsRepository>(),
          getIt<ImportsRepository>(),
          getIt<FilePicking>(),
          kind: kind,
          institutionId: institutionId,
        )..add(const ImportOpened()),
      ),
      BlocProvider(
        create: (_) => FileUploadBloc(
          getIt<FilesRepository>(),
          purpose: FilePurpose.importCsv,
          institutionId: institutionId,
        ),
      ),
    ],
    child: ImportView(kind: kind, picking: getIt<FilePicking>()),
  );
}

class ImportView extends StatelessWidget {
  const new({required this.kind, required this.picking, super.key});

  final ImportKind kind;
  final FilePicking picking;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MultiBlocListener(
      listeners: [
        // The file that went up is the one the check takes; a file removed or replaced is no longer.
        BlocListener<FileUploadBloc, FileUploadState>(
          listenWhen: (previous, current) => current is FileUploadDone || previous is FileUploadDone,
          listener: (context, state) => context.read<ImportBloc>().add(
            ImportFileChosen(state is FileUploadDone ? state.uploaded.id : null),
          ),
        ),
        BlocListener<ImportBloc, ImportState>(
          listenWhen: (previous, current) =>
              previous is ImportForm &&
              previous.sample != SampleStep.saved &&
              current is ImportForm &&
              current.sample == SampleStep.saved,
          listener: (context, _) =>
              AppSnackbar.show(context, message: l10n.importSampleSaved, kind: AppSnackbarKind.success),
        ),
      ],
      child: BlocBuilder<ImportBloc, ImportState>(
        builder: (context, state) => switch (state) {
          ImportForm() => _Form(kind: kind, state: state, picking: picking),
          ImportRunning(:final attempt, :final run) => _Progress(kind: kind, attempt: attempt, run: run),
          ImportLost(:final attempt, :final run, :final failure) => _Progress(
            kind: kind,
            attempt: attempt,
            run: run,
            lost: failure,
          ),
          ImportFinished() when state.attempt.checkOnly => _Checked(kind: kind, state: state),
          ImportFinished(:final run) => _Added(kind: kind, run: run),
          ImportUnavailable(:final failure) when failure.code == 'FORBIDDEN' => _Frame(
            kind: kind,
            body: StatePanel.forbidden(key: const Key('import.forbidden'), title: importErrorText(l10n, failure)),
          ),
          ImportUnavailable(:final failure) => _Frame(
            kind: kind,
            body: StatePanel.error(
              key: const Key('import.failed'),
              title: importErrorText(l10n, failure),
              actionLabel: l10n.retry,
              onAction: () => context.read<ImportBloc>().add(const ImportOpened()),
            ),
          ),
          ImportLoading() => _Frame(
            kind: kind,
            body: SkeletonCards(semanticLabel: l10n.loading, heights: const [120, 200]),
          ),
        },
      ),
    );
  }
}

/// The screen around a body, closing with [started] once rows are on their way, by the arrow or the phone's back.
class _Frame extends StatelessWidget {
  const new({required this.kind, required this.body, this.started = false, this.bottom});

  final ImportKind kind;
  final Widget body;
  final bool started;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope<bool>(
      canPop: !started,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.pop(true);
      },
      child: Scaffold(
        body: Column(
          children: [
            AppTopBar(
              title: switch (kind) {
                ImportKind.students => l10n.importStudentsTitle,
                ImportKind.staff => l10n.importStaffTitle,
              },
              onBack: () => context.pop(started),
              backTooltip: l10n.back,
            ),
            Expanded(child: body),
          ],
        ),
        bottomNavigationBar: bottom,
      ),
    );
  }
}

/// The sample to fill, what goes in each column, and the filled file.
class _Form extends StatelessWidget {
  const new({required this.kind, required this.state, required this.picking});

  final ImportKind kind;
  final ImportForm state;
  final FilePicking picking;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final bloc = context.read<ImportBloc>();
    return _Frame(
      kind: kind,
      bottom: StickyBottomActions(
        primaryLabel: l10n.importCheck,
        primaryLoading: state.starting,
        onPrimary: state.canCheck ? () => bloc.add(const ImportCheckRequested()) : null,
        notice: switch (state.failure) {
          final failure? => InlineMessage.error(importErrorText(l10n, failure), key: const Key('import.error')),
          null => null,
        },
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(header: true, child: Text(l10n.importSampleStep, style: text.titleMedium)),
                const SizedBox(height: AppSpacing.xxs),
                Text(l10n.importSampleHint, style: text.bodySmall),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  key: const Key('import.sample'),
                  label: l10n.importDownloadSample,
                  variant: AppButtonVariant.secondary,
                  loading: state.sample == SampleStep.saving,
                  fitLabel: true,
                  onPressed: () => bloc.add(const ImportSampleRequested()),
                ),
                if (state.sampleFailure case final failure?) ...[
                  const SizedBox(height: AppSpacing.xs),
                  InlineMessage.error(
                    failure is ApiFailure ? importErrorText(l10n, failure) : l10n.errorImportSampleNotSaved,
                    key: const Key('import.sampleError'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ImportColumnGuide(kind: kind),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(header: true, child: Text(l10n.importFileStep, style: text.titleMedium)),
                const SizedBox(height: AppSpacing.xs),
                DocumentUploadField(picking: picking, csv: true, enabled: !state.starting),
                if (kind == ImportKind.students) ...[
                  const SizedBox(height: AppSpacing.md),
                  MasterDropdown(
                    key: const Key('import.year'),
                    label: l10n.importYear,
                    entries: [for (final year in state.years) MasterEntry(id: year.id, name: year.name)],
                    value: state.yearId,
                    required: true,
                    requiredLabel: l10n.fieldRequired,
                    onChanged: state.starting ? null : (id) => bloc.add(ImportYearChosen(id)),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.importNothingSaved, style: text.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

/// The check or the upload is on: how far the worker has got, and a way to look again when the connection was lost.
class _Progress extends StatelessWidget {
  const new({required this.kind, required this.attempt, this.run, this.lost});

  final ImportKind kind;
  final ImportAttempt attempt;
  final BulkImport? run;
  final ApiFailure? lost;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final total = run?.totalRows;
    final progress = run?.progress;
    final title = switch (kind) {
      _ when attempt.checkOnly => l10n.importCheckingTitle,
      ImportKind.students => l10n.importAddingStudentsTitle,
      ImportKind.staff => l10n.importAddingStaffTitle,
    };
    return _Frame(
      kind: kind,
      started: !attempt.checkOnly,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(liveRegion: true, header: true, child: Text(title, style: text.titleMedium)),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  run == null || total == null ? l10n.importWaiting : l10n.importReading(run!.processedRows, total),
                  key: const Key('import.progress'),
                  style: text.bodyMedium,
                ),
                if (progress != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  AppProgressBar(value: progress, semanticLabel: title),
                ],
                const SizedBox(height: AppSpacing.xs),
                Text(switch (kind) {
                  _ when attempt.checkOnly => l10n.importCheckLeave,
                  ImportKind.students => l10n.importStudentsLeave,
                  ImportKind.staff => l10n.importStaffLeave,
                }, style: text.bodySmall),
              ],
            ),
          ),
          if (lost case final failure?) ...[
            const SizedBox(height: AppSpacing.sm),
            InlineMessage.error(
              importStatusErrorText(l10n, failure),
              key: const Key('import.lost'),
              actionLabel: l10n.importCheckAgain,
              onAction: () => context.read<ImportBloc>().add(const ImportLookedAgain()),
            ),
          ],
        ],
      ),
    );
  }
}

/// Puts the checked file away and goes back to the form for another.
void _chooseAnotherFile(BuildContext context) {
  context.read<ImportBloc>().add(const ImportAnotherFileRequested());
  context.read<FileUploadBloc>().add(const FileUploadCleared());
}

/// What the check found, with nothing saved yet: add the rows that are ready, or choose a corrected file.
class _Checked extends StatelessWidget {
  const new({required this.kind, required this.state});

  final ImportKind kind;
  final ImportFinished state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final run = state.run;
    final ready = run.importedRows;
    final mistakes = run.skippedRows;
    final another = mistakes > 0 ? l10n.importChooseCorrected : l10n.importChooseAnother;
    final file = switch (context.watch<FileUploadBloc>().state) {
      FileUploadDone(:final file) => file.name,
      _ => null,
    };
    final failure = state.failure;
    final notice = failure == null
        ? null
        : InlineMessage.error(importErrorText(l10n, failure), key: const Key('import.error'));
    return _Frame(
      kind: kind,
      // An answer that was lost may hide an upload that did start, so the list reads again after a refusal too.
      started: state.starting || failure != null,
      bottom: state.canAdd
          ? StickyBottomActions(
              primaryLabel: switch (kind) {
                _ when mistakes > 0 => l10n.importAddCorrect(ready),
                ImportKind.students => l10n.importAddStudents(ready),
                ImportKind.staff => l10n.importAddStaff(ready),
              },
              primaryLoading: state.starting,
              onPrimary: () => context.read<ImportBloc>().add(const ImportConfirmed()),
              secondaryLabel: another,
              onSecondary: () {
                if (!state.starting) _chooseAnotherFile(context);
              },
              notice: notice,
            )
          : StickyBottomActions(primaryLabel: another, onPrimary: () => _chooseAnotherFile(context)),
      body: _Outcome(
        title: switch (run.errorCode) {
          String() => l10n.importCheckFailedTitle,
          null when mistakes == 0 => l10n.importAllReady(ready),
          null => l10n.importSomeReady(ready, mistakes),
        },
        summary: switch (run.errorCode) {
          final code? => importFailureText(l10n, code),
          null when file != null => l10n.importFileNothingSaved(file),
          null => l10n.importNothingSaved,
        },
        run: run,
      ),
    );
  }
}

/// What the upload did: how many were added, the rows that were skipped, and the section capacity warning.
class _Added extends StatelessWidget {
  const new({required this.kind, required this.run});

  final ImportKind kind;
  final BulkImport run;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // A run that read no row added nobody, so the file can simply be chosen again.
    final readNothing = run.errorCode != null && !run.stoppedPartWay;
    return _Frame(
      kind: kind,
      started: true,
      bottom: StickyBottomActions(
        primaryLabel: l10n.importDoneAction,
        onPrimary: () => context.pop(true),
        secondaryLabel: readNothing ? l10n.importChooseAnother : null,
        onSecondary: readNothing ? () => _chooseAnotherFile(context) : null,
      ),
      body: _Outcome(
        title: switch (run.errorCode) {
          null => l10n.importDoneTitle,
          _ when run.stoppedPartWay => l10n.importStoppedTitle,
          _ => l10n.importFailedTitle,
        },
        summary: switch (run.errorCode) {
          null => switch (kind) {
            ImportKind.students => l10n.importStudentsDone(run.importedRows, run.skippedRows),
            ImportKind.staff => l10n.importStaffDone(run.importedRows, run.skippedRows),
          },
          _ when run.stoppedPartWay => switch (kind) {
            ImportKind.students => l10n.importStudentsStopped(run.importedRows, run.skippedRows),
            ImportKind.staff => l10n.importStaffStopped(run.importedRows, run.skippedRows),
          },
          final code => importFailureText(l10n, code),
        },
        run: run,
      ),
    );
  }
}

/// A summary card over one card for each mistake.
class _Outcome extends StatelessWidget {
  const new({required this.title, required this.summary, required this.run});

  final String title;
  final String summary;
  final BulkImport run;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final mistakes = run.rowErrors;
    final listed = run.listedRows;
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.screenMargin),
      // The summary with its notes, then a card for each listed mistake.
      itemCount: 1 + mistakes.length,
      itemBuilder: (context, index) {
        if (index > 0) {
          final mistake = mistakes[index - 1];
          return Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: ImportMistakeCard(
              key: Key('import.row.${mistake.row}.${mistake.column ?? ''}'),
              mistake: mistake,
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              child: Semantics(
                liveRegion: true,
                header: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, key: const Key('import.outcome'), style: text.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(summary, key: const Key('import.summary'), style: text.bodyMedium),
                  ],
                ),
              ),
            ),
            if (run.overCapacity) ...[
              const SizedBox(height: AppSpacing.sm),
              InlineMessage.warning(l10n.importOverCapacity, key: const Key('import.overCapacity')),
            ],
            if (run.skippedRows > listed && listed > 0) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.importRowErrorsMore(listed, run.skippedRows),
                key: const Key('import.more'),
                style: text.bodySmall,
              ),
            ],
          ],
        );
      },
    );
  }
}
