import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_dialog.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_switch_tile.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/decimal_input.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/reason_sheet.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/core/widgets/sticky_bottom_actions.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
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
/// Submitted, and submitted for checking (EXM-11 to EXM-13). An Owner or an Admin also verifies and locks the sheet or
/// cancels it, and the Owner unlocks a locked one (EXM-15, EXM-16, EXM-24).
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
              child: MarksSheetView(args: args, role: context.read<SessionBloc>().state.activeRole),
            ),
          ),
        ],
      ),
    );
  }
}

class MarksSheetView extends StatelessWidget {
  const new({required this.args, required this.role, super.key});

  final MarksSheetArgs args;

  /// Who is looking: an Owner or an Admin verifies, and only the Owner unlocks.
  final RoleCode? role;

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
          message: switch (state.notice!) {
            MarksNotice.saved => l10n.marksSaved,
            MarksNotice.submitted => l10n.marksSubmitted,
            MarksNotice.locked => l10n.marksLockedDone,
            MarksNotice.cancelled => l10n.marksCancelledDone,
            MarksNotice.unlocked => l10n.marksUnlockedDone,
          },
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
        MarksSheetReady() => _MarksForm(args: args, role: role, ready: state),
      },
    );
  }
}

/// The marks as typed. It is kept while the sheet is saved or refused, so nothing typed is lost, and built again when the
/// sheet is read again.
class _MarksForm extends StatefulWidget {
  const new({required this.args, required this.role, required this.ready});

  final MarksSheetArgs args;
  final RoleCode? role;
  final MarksSheetReady ready;

  @override
  State<_MarksForm> createState() => _MarksFormState();
}

class _MarksFormState extends State<_MarksForm> {
  late Map<String, TextEditingController> _marks;
  late Set<String> _absent;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// A sheet cancelled leaves a blank one in its place, a different sheet: what was typed is for the old one.
  @override
  void didUpdateWidget(_MarksForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final was = oldWidget.ready.sheet.info?.id;
    if (was != null && was != widget.ready.sheet.info?.id) {
      _release();
      _load();
    }
  }

  void _load() {
    final lines = {for (final line in widget.ready.sheet.lines) line.enrolmentId: line};
    _marks = {
      for (final student in widget.ready.sheet.roster)
        student.enrolmentId: TextEditingController(text: _typed(lines[student.enrolmentId]?.marks)),
    };
    _absent = {
      for (final line in lines.values)
        if (line.isAbsent) line.enrolmentId,
    };
    // The sheet is locked from what is saved, so a change not yet saved is known.
    for (final controller in _marks.values) {
      controller.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  /// Whether what is typed is not what the sheet holds.
  bool get _dirty {
    final lines = {for (final line in widget.ready.sheet.lines) line.enrolmentId: line};
    for (final student in widget.ready.sheet.roster) {
      final line = lines[student.enrolmentId];
      if ((line?.isAbsent ?? false) != _absent.contains(student.enrolmentId)) return true;
      if (!_sameMarks(_marks[student.enrolmentId]!.text, line?.marks)) return true;
    }
    return false;
  }

  /// Typed "40.0", "040" and "40.50" are the 40 and 40.5 the sheet holds: numbers are compared, not text.
  static bool _sameMarks(String typed, double? saved) {
    final text = typed.trim();
    if (text.isEmpty || saved == null) return text.isEmpty && saved == null;
    return double.tryParse(text) == saved;
  }

  /// 40.0 as "40" and 87.5 as "87.5".
  static String _typed(double? marks) {
    if (marks == null) return '';
    return marks == marks.roundToDouble() ? marks.toInt().toString() : marks.toString();
  }

  void _release() {
    for (final controller in _marks.values) {
      controller.dispose();
    }
  }

  @override
  void dispose() {
    _release();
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
    final bloc = context.read<MarksSheetBloc>();
    return Scaffold(
      body: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        itemCount: sheet.roster.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return _Header(
              args: widget.args,
              sheet: sheet,
              onCancel: _admin && sheet.editable && sheet.info != null && !working
                  ? () => unawaited(_cancel(context, l10n, bloc))
                  : null,
            );
          }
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
      bottomNavigationBar: _bar(context, l10n, ready),
    );
  }

  bool get _admin => widget.role == RoleCode.societyOwner || widget.role == RoleCode.institutionAdmin;

  /// The buttons under the roll for who is looking and where the sheet stands: a Draft is saved or submitted, a
  /// Submitted one corrected (and, for an admin, locked), a Locked one unlocked by the Owner, and a Cancelled one is
  /// not touched.
  Widget? _bar(BuildContext context, AppLocalizations l10n, MarksSheetReady ready) {
    final bloc = context.read<MarksSheetBloc>();
    final status = ready.sheet.info?.status;
    final failure = ready.failure;
    final working = ready.work != MarksWork.none;
    final notice = failure == null ? null : _Notice(failure: failure);
    if (status == SheetStatus.locked) {
      if (widget.role != RoleCode.societyOwner) return null;
      return StickyBottomActions(
        primaryLabel: l10n.marksUnlock,
        primaryLoading: ready.work == MarksWork.unlocking,
        onPrimary: working ? null : () => unawaited(_unlock(context, l10n, bloc)),
        notice: notice,
      );
    }
    if (!ready.sheet.editable) return null;
    final submitted = status == SheetStatus.submitted;
    final locking = submitted && _admin;
    final dirty = locking && _dirty;
    return StickyBottomActions(
      primaryLabel: locking ? l10n.marksLock : (submitted ? l10n.marksSaveChanges : l10n.marksSubmit),
      primaryLoading:
          ready.work == (locking ? MarksWork.locking : (submitted ? MarksWork.saving : MarksWork.submitting)),
      onPrimary: working || dirty
          ? null
          : () {
              if (locking) {
                unawaited(_lock(context, l10n, bloc));
              } else {
                bloc.add(submitted ? MarksSaveRequested(_entries) : MarksSubmitRequested(_entries));
              }
            },
      secondaryLabel: locking ? l10n.marksSaveChanges : (submitted ? null : l10n.marksSaveDraft),
      onSecondary: (!locking && submitted) || working ? null : () => bloc.add(MarksSaveRequested(_entries)),
      notice:
          notice ?? (dirty ? InlineMessage.info(l10n.marksSaveBeforeLock, key: const Key('marks.saveFirst')) : null),
    );
  }

  Future<void> _lock(BuildContext context, AppLocalizations l10n, MarksSheetBloc bloc) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.marksLockTitle,
      message: l10n.marksLockMessage,
      confirmLabel: l10n.marksLock,
      cancelLabel: l10n.cancel,
    );
    if (confirmed ?? false) bloc.add(const MarksLockRequested());
  }

  Future<void> _cancel(BuildContext context, AppLocalizations l10n, MarksSheetBloc bloc) async {
    final reason = await showReasonSheet(
      context,
      title: l10n.marksCancelTitle,
      message: l10n.marksCancelMessage,
      fieldLabel: l10n.marksCancelReason,
      tooShort: l10n.marksCancelReasonShort,
      confirmLabel: l10n.marksCancelConfirm,
      cancelLabel: l10n.marksKeep,
      keyPrefix: 'marksCancel',
    );
    if (reason != null) bloc.add(MarksCancelRequested(reason));
  }

  Future<void> _unlock(BuildContext context, AppLocalizations l10n, MarksSheetBloc bloc) async {
    final reason = await showReasonSheet(
      context,
      title: l10n.marksUnlockTitle,
      message: l10n.marksUnlockMessage,
      fieldLabel: l10n.marksUnlockReason,
      tooShort: l10n.marksUnlockReasonShort,
      confirmLabel: l10n.marksUnlockConfirm,
      cancelLabel: l10n.cancel,
      keyPrefix: 'marksUnlock',
    );
    if (reason != null) bloc.add(MarksUnlockRequested(reason));
  }
}

/// What the sheet is and where it stands, above the roll.
class _Header extends StatelessWidget {
  const new({required this.args, required this.sheet, required this.onCancel});

  final MarksSheetArgs args;
  final MarksSheet sheet;

  /// Cancelling the sheet, for an admin while it can still be changed; null when it is not offered.
  final VoidCallback? onCancel;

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
        if (onCancel != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(
              key: const Key('marks.cancel'),
              label: l10n.marksCancelSheet,
              variant: AppButtonVariant.text,
              size: AppButtonSize.medium,
              onPressed: onCancel,
            ),
          ),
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
