import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/home/domain/home_overview.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_admin_cards.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_child_attendance_card.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_class_card.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_day_cards.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_section.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_teacher_tiles.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// The cards of one role between the ads and the events (PRD 6.1). A card the call left null is not drawn.
class HomeRoleCards extends StatelessWidget {
  const new({
    required this.role,
    required this.overview,
    required this.clock,
    required this.open,
    this.childName,
    super.key,
  });

  final RoleCode role;
  final HomeOverview overview;

  final DateTime Function() clock;
  final HomeOpen open;

  /// The first name of the child a parent is looking at.
  final String? childName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cards = <Widget>[
      switch (role) {
        RoleCode.societyOwner || RoleCode.institutionAdmin => HomeAdminCards(overview: overview, open: open),
        _ => const SizedBox.shrink(),
      },
      if (role == RoleCode.teacherStaff && (overview.todayTimetable != null || overview.diaryDue != null))
        HomeTeacherTiles(lessons: overview.todayTimetable, diaryDue: overview.diaryDue, open: open),
      if (role == RoleCode.teacherStaff || role == RoleCode.studentParent) ...[
        if (overview.todayTimetable case final lessons?) HomeTimetableCard(lessons: lessons, clock: clock, open: open),
        if (overview.classAttendance case final attendance?) HomeClassCard(attendance: attendance, open: open),
        if (overview.childAttendance case final attendance?)
          HomeChildAttendanceCard(attendance: attendance, childName: childName, open: open),
        if (overview.recentMarks case final marks?) HomeMarksCard(marks: marks, open: open),
        if (overview.recentDiaryEntries case final entries?)
          HomeDiaryCard(title: l10n.homeDiaryEntries, entries: entries, open: open),
        if (overview.diaryNotes case final entries?)
          HomeDiaryCard(title: l10n.homeDiaryNotes, entries: entries, open: open, byTeacher: true),
        if (overview.recentResults case final results?) HomeResultsCard(results: results),
      ],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final card in cards) ...[card, if (card is! SizedBox) const SizedBox(height: AppSpacing.md)],
      ],
    );
  }
}
