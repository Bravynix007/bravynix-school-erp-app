import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheets_repository.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/marks_sheet_lookup_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/marks_sheet_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/marks_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// What a notice about a marks sheet opens: the sheet is read by its ID, then the marks of its paper open in its place,
/// whatever has become of it since (a Locked sheet opens read-only there). A sheet cancelled since says so, as the
/// paper's marks would show a blank form.
class MarksOfNoticePage extends StatelessWidget {
  const new({required this.sheetId, super.key});

  final String sheetId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: l10n.marksVerifyTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          Expanded(
            child: BlocProvider(
              create: (_) => MarksSheetLookupBloc(getIt<MarksSheetsRepository>(), sheetId)..add(const ListRequested()),
              child: const _Lookup(),
            ),
          ),
        ],
      ),
    );
  }
}

class _Lookup extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<MarksSheetLookupBloc, ListState<SheetSummary>>(
      listenWhen: (_, state) => state is ListLoaded<SheetSummary> && state.items.first.status != SheetStatus.cancelled,
      listener: (context, state) {
        if (state is! ListLoaded<SheetSummary>) return;
        final sheet = state.items.first;
        context.pushReplacement(
          AppRoutes.marksSheet,
          extra: MarksSheetArgs(paperId: sheet.paperId, subject: sheet.subjectName, examName: sheet.examName),
        );
      },
      builder: (context, state) => switch (state) {
        ListFailed<SheetSummary>(:final failure) when failure.refused => StatePanel.forbidden(
          key: const Key('marksNotice.forbidden'),
          title: marksErrorText(l10n, failure),
        ),
        ListFailed<SheetSummary>(:final failure) => StatePanel.error(
          key: const Key('marksNotice.failed'),
          title: marksErrorText(l10n, failure),
          actionLabel: l10n.retry,
          onAction: () => context.read<MarksSheetLookupBloc>().add(const ListRequested()),
        ),
        ListLoaded<SheetSummary>(:final items) when items.first.status == SheetStatus.cancelled => StatePanel.empty(
          key: const Key('marksNotice.cancelled'),
          title: l10n.marksNoticeCancelledTitle,
          message: l10n.marksNoticeCancelledMessage,
        ),
        _ => SkeletonCards(semanticLabel: l10n.loading, heights: const [96]),
      },
    );
  }
}
