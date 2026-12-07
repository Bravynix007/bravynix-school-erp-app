import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/widgets/menu_list_tile.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/student_fees_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The row on a student's profile that opens their Fees tab. A caller who may not read fees (a teacher) is told so by
/// the tab.
class StudentFeesTile extends StatelessWidget {
  const new({required this.studentId, required this.name, this.institutionId, super.key});

  final String studentId;
  final String name;

  /// The Institution of the student, for the proof of a payment; left out for a teacher, who is refused the tab.
  final String? institutionId;

  @override
  Widget build(BuildContext context) => MenuListTile(
    key: const Key('student.fees'),
    icon: Icons.account_balance_wallet_outlined,
    title: AppLocalizations.of(context).feesTabTitle,
    onTap: () => context.push(
      AppRoutes.studentFees,
      extra: StudentFeesArgs(studentId: studentId, name: name, institutionId: institutionId),
    ),
  );
}
