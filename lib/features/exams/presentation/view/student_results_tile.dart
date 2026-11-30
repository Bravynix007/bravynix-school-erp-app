import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/widgets/menu_list_tile.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/student_results_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The row on a student's profile that opens their exam results, for staff.
class StudentResultsTile extends StatelessWidget {
  const new({required this.studentId, required this.name, required this.institutionId, super.key});

  final String studentId;
  final String name;
  final String institutionId;

  @override
  Widget build(BuildContext context) => MenuListTile(
    key: const Key('student.results'),
    icon: Icons.emoji_events_outlined,
    title: AppLocalizations.of(context).resultsTitle,
    onTap: () => context.push(
      AppRoutes.studentResults,
      extra: StudentResultsArgs(studentId: studentId, name: name, institutionId: institutionId),
    ),
  );
}
