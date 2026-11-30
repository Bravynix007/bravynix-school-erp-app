import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_switch_tile.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/decimal_input.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/core/widgets/sticky_bottom_actions.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheets_repository.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/marks_sheet_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/marks_text.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/paper_widgets.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Which paper the marks screen opens for, and what to call it ("Mathematics, Term 1").
class MarksSheetArgs {
  const new({required this.paperId, required this.subject, required this.examName});

  final String paperId;
  final String subject;
  final String examName;
}

/// A paper's marks: the roll with a marks field and an Absent switch for each student, saved as a Draft, corrected while
/// Submitted, and submitted for checking (EXM-11 to EXM-13).
class MarksSheetPage extends StatelessWidget {
  const new({required this.args, super.key});

  final MarksSheetArgs args;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: l10n.marksTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          Expanded(
            child: BlocProvider(
              create: (_) =>
                  MarksSheetBloc(getIt<MarksSheetsRepository>(), args.paperId)..add(const MarksSheetRequested()),
              child: MarksSheetView(args: args),
            ),
          ),
        ],
      ),
    );
  }
}

class MarksSheetView extends StatelessWidget {
  const new({required this.args, super.key});

  final MarksSheetArgs args;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<MarksSheetBloc, MarksSheetState>(
      listenWhen: (previous, current) =>
          current is MarksSheetReady && current.notice != null && (previous is! MarksSheetReady || previous != current),
      listener: (context, state) {
        if (state is! MarksSheetReady) return;
        AppSnackbar.show(
          context,
          message: state.notice == MarksNotice.submitted ? l10n.marksSubmitted : l10n.marksSaved,
          kind: AppSnackbarKind.success,
        );
      },
      builder: (context, state) => switch (state) {
        MarksSheetLoading() => SkeletonCards(semanticLabel: l10n.loading, heights: const [88, 88, 88]),
        MarksSheetFailed(:final failure) when failure.refused => StatePanel.forbidden(
          key: const Key('marks.forbidden'),
          title: marksErrorText(l10n, failure),
        ),
        MarksSheetFailed(:final failure) => StatePanel.error(
          key: const Key('marks.failed'),
          title: marksErrorText(l10n, failure),
          actionLabel: l10n.retry,
          onAction: () => context.read<MarksSheetBloc>().add(const MarksSheetRequested()),
        ),
        MarksSheetReady(:final sheet) when sheet.roster.isEmpty => StatePanel.empty(
          key: const Key('marks.empty'),
          title: l10n.marksEmptyTitle,
          message: l10n.marksEmptyMessage,
        ),
        MarksSheetReady() => _MarksForm(args: args, ready: state),
      },
    );
  }
}

/// The marks as typed. It is kept while the sheet is saved or refused, so nothing typed is lost, and built again when the
/// sheet is read again.
class _MarksForm extends StatefulWidget {
  const new({required this.args, required this.ready});

  final MarksSheetArgs args;
  final MarksSheetReady ready;

  @override
  State<_MarksForm> createState() => _MarksFormState();
}

class _MarksFormState extends State<_MarksForm> {
  late final Map<String, TextEditingController> _marks;
  late final Set<String> _absent;

  @override
  void initState() {
    super.initState();
    final lines = {for (final line in widget.ready.sheet.lines) line.enrolmentId: line};
    _marks = {
      for (final student in widget.ready.sheet.roster)
        student.enrolmentId: TextEditingController(text: _typed(lines[student.enrolmentId]?.marks)),
    };
    _absent = {
      for (final line in lines.values)
        if (line.isAbsent) line.enrolmentId,
    };
  }

  /// 40.0 as "40" and 87.5 as "87.5".
  static String _typed(double? marks) {
    if (marks == null) return '';
    return marks == marks.roundToDouble() ? marks.toInt().toString() : marks.toString();
  }

  @override
  void dispose() {
    for (final controller in _marks.values) {
      controller.dispose();
    }
    super.dispose();
  }

  List<MarkEntry> get _entries => [
    for (final student in widget.ready.sheet.roster)
      MarkEntry(
        enrolmentId: student.enrolmentId,
        marks: _marks[student.enrolmentId]!.text,
        isAbsent: _absent.contains(student.enrolmentId),
      ),
  ];

  void _setAbsent(String enrolmentId, {required bool absent}) => setState(() {
    if (absent) {
      _absent.add(enrolmentId);
      _marks[enrolmentId]!.clear();
    } else {
      _absent.remove(enrolmentId);
    }
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ready = widget.ready;
    final sheet = ready.sheet;
    final failure = ready.failure;
    final working = ready.work != MarksWork.none;
    final status = sheet.info?.status;
    final bloc = context.read<MarksSheetBloc>();
    return Scaffold(
      body: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        itemCount: sheet.roster.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) return _Header(args: widget.args, sheet: sheet);
          final student = sheet.roster[index - 1];
          final id = student.enrolmentId;
          final absent = _absent.contains(id);
          return Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: AppCard(
              key: ValueKey('marks.row.$id'),
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.marksStudent(student.rollNumber, student.name),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  AppTextField(
                    key: ValueKey('marks.field.$id'),
                    label: l10n.marksFieldLabel,
                    controller: _marks[id],
                    enabled: sheet.editable && !absent && !working,
                    // A suffix sits where an icon does: centred on the field's line and kept off its border.
                    suffix: Padding(
                      padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
                      child: Center(widthFactor: 1, child: Text(l10n.marksOutOf(sheet.paper.maxMarks))),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: decimalInputFormatters(integerDigits: 4),
                    error: failure == null ? null : marksFieldError(l10n, failure, id, sheet.paper.maxMarks),
                  ),
                  AppSwitchTile(
                    key: ValueKey('marks.absent.$id'),
                    title: l10n.marksAbsent,
                    value: absent,
                    onChanged: sheet.editable && !working ? (value) => _setAbsent(id, absent: value) : null,
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: !sheet.editable
          ? null
          : StickyBottomActions(
              primaryLabel: status == SheetStatus.submitted ? l10n.marksSaveChanges : l10n.marksSubmit,
              primaryLoading: ready.work == (status == SheetStatus.submitted ? MarksWork.saving : MarksWork.submitting),
              onPrimary: working
                  ? null
                  : () => bloc.add(
                      status == SheetStatus.submitted ? MarksSaveRequested(_entries) : MarksSubmitRequested(_entries),
                    ),
              secondaryLabel: status == SheetStatus.submitted ? null : l10n.marksSaveDraft,
              onSecondary: status == SheetStatus.submitted || working
                  ? null
                  : () => bloc.add(MarksSaveRequested(_entries)),
              notice: failure == null ? null : _Notice(failure: failure),
            ),
    );
  }
}

/// What the sheet is and where it stands, above the roll.
class _Header extends StatelessWidget {
  const new({required this.args, required this.sheet});

  final MarksSheetArgs args;
  final MarksSheet sheet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final info = sheet.info;
    final (label, tone) = switch (info?.status) {
      null => (l10n.marksStatusNotStarted, StatusTone.neutral),
      SheetStatus.draft => (l10n.marksStatusDraft, StatusTone.warning),
      SheetStatus.submitted => (l10n.marksStatusSubmitted, StatusTone.info),
      SheetStatus.locked => (l10n.marksStatusLocked, StatusTone.success),
      SheetStatus.cancelled => (l10n.marksStatusCancelled, StatusTone.error),
    };
    final note = switch (info?.status) {
      SheetStatus.submitted => l10n.marksSubmittedNote,
      SheetStatus.locked => l10n.marksLockedNote,
      SheetStatus.cancelled => l10n.marksCancelledNote,
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.marksSheetPaper(args.subject, args.examName), style: Theme.of(context).textTheme.titleMedium),
        PaperLine(l10n.paperMarks(sheet.paper.maxMarks, sheet.paper.passingMarks)),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            StatusChip(key: const Key('marks.status'), label: label, tone: tone),
            if (info?.lockedBy case final name?) StatusChip(label: l10n.marksVerifiedBy(name)),
          ],
        ),
        if (note != null) ...[
          const SizedBox(height: AppSpacing.xs),
          InlineMessage.info(note, key: const Key('marks.note')),
        ],
      ],
    );
  }
}

/// Why a save or a submit was refused, above the buttons; a sheet that is out of date offers to be read again.
class _Notice extends StatelessWidget {
  const new({required this.failure});

  final ApiFailure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reread = marksNeedReading(failure);
    return InlineMessage.error(
      marksErrorText(l10n, failure),
      key: const Key('marks.error'),
      actionLabel: reread ? l10n.marksReload : null,
      onAction: () => context.read<MarksSheetBloc>().add(const MarksSheetRequested()),
      actionKey: const Key('marks.reload'),
    );
  }
}
