import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/attendance/presentation/view/attendance_calendar_style.dart';
import 'package:bravynix_school_erp/features/home/domain/home_overview.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_section.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// A figure from the API as short text: `45` for 45.0, `45.5` for 45.5.
String _figure(num value) => value == value.roundToDouble() ? value.toInt().toString() : value.toStringAsFixed(1);

String _classSection(String? className, String? sectionName) => [?className, ?sectionName].join(' - ');

/// Today's periods, for a teacher and a parent (PRD 6.1), with a link to the full week.
class HomeTimetableCard extends StatelessWidget {
  const new({required this.lessons, required this.open, super.key});

  final List<HomeLesson> lessons;
  final HomeOpen open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return HomeSection(
      key: const Key('home.timetable'),
      title: l10n.homeTimetableToday,
      empty: l10n.homeTimetableNone,
      actionLabel: l10n.homeFullWeek,
      onAction: () => open(AppRoutes.timetable),
      children: [for (final lesson in lessons) _LessonCard(lesson: lesson)],
    );
  }
}

class _LessonCard extends StatelessWidget {
  const new({required this.lesson});

  final HomeLesson lesson;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final title = lesson.isBreak
        ? lesson.label ?? l10n.homeBreak
        : lesson.subjectName ?? lesson.label ?? l10n.homePeriod(lesson.periodNo);
    final who = [
      ?lesson.teacherName,
      if (_classSection(lesson.className, lesson.sectionName).isNotEmpty)
        _classSection(lesson.className, lesson.sectionName),
    ];
    return AppCard(
      key: ValueKey('home.lesson.${lesson.periodNo}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.titleSmall),
          Text(l10n.homeLessonTimes(lesson.startTime, lesson.endTime), style: text.bodySmall),
          if (who.isNotEmpty) Text(who.join(' · '), style: text.bodySmall),
        ],
      ),
    );
  }
}

/// How the section a teacher leads stands today, with Mark while it can be marked.
class HomeClassAttendanceCard extends StatelessWidget {
  const new({required this.attendance, required this.open, super.key});

  final HomeClassAttendance attendance;
  final HomeOpen open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final holiday = attendance.isHoliday ? attendance.holidayTitle ?? '' : null;
    return HomeSection(
      key: const Key('home.attendance'),
      title: l10n.homeAttendanceTitle,
      empty: '',
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_classSection(attendance.className, attendance.sectionName), style: text.titleSmall),
              if (holiday != null)
                Text(l10n.homeAttendanceHoliday(holiday), style: text.bodyMedium)
              else ...[
                Text(l10n.homeAttendanceClass(attendance.presentCount, attendance.rosterCount), style: text.bodyMedium),
                const SizedBox(height: AppSpacing.xxs),
                StatusChip(
                  label: attendance.isSubmitted ? l10n.homeAttendanceSubmitted : l10n.homeAttendanceNotSubmitted,
                  tone: attendance.isSubmitted ? StatusTone.success : StatusTone.warning,
                ),
              ],
              if (attendance.canMark) ...[
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  key: const Key('home.mark'),
                  label: l10n.homeAttendanceMark,
                  onPressed: () => open(AppRoutes.attendance),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// A child's day today and the month so far; a tap opens the calendar.
class HomeChildAttendanceCard extends StatelessWidget {
  const new({required this.attendance, required this.open, super.key});

  final HomeChildAttendance attendance;
  final HomeOpen open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final percentage = attendance.monthPercentage;
    return HomeSection(
      key: const Key('home.attendance'),
      title: l10n.homeAttendanceTitle,
      empty: '',
      children: [
        AppCard(
          onTap: () => open(AppRoutes.attendanceCalendar),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.homeAttendanceToday(attendance.todayStatus.label(l10n)), style: text.titleSmall),
              if (attendance.holidayTitle != null) Text(attendance.holidayTitle!, style: text.bodyMedium),
              if (percentage != null) Text(l10n.homeAttendanceMonth(_figure(percentage)), style: text.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

/// The diary entries on the home: what a teacher wrote last, or what the child's section was told today.
class HomeDiaryCard extends StatelessWidget {
  const new({required this.title, required this.entries, required this.open, super.key});

  final String title;
  final List<HomeDiaryEntry> entries;
  final HomeOpen open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return HomeSection(
      key: const Key('home.diary'),
      title: title,
      empty: l10n.homeDiaryNone,
      actionLabel: l10n.homeSeeAll,
      onAction: () => open(AppRoutes.diary),
      children: [
        for (final entry in entries)
          AppCard(
            key: ValueKey('home.diary.${entry.id}'),
            onTap: () => open(AppRoutes.diary),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.subjectName, style: text.titleSmall),
                Text(
                  [
                    Formatters.schoolDate(Formatters.isoDay(entry.day)),
                    if (_classSection(entry.className, entry.sectionName).isNotEmpty)
                      _classSection(entry.className, entry.sectionName),
                    ?entry.teacherName,
                  ].join(' · '),
                  style: text.bodySmall,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(entry.description, style: text.bodyMedium),
              ],
            ),
          ),
      ],
    );
  }
}

/// The results last published for a teacher's sections.
class HomeResultsCard extends StatelessWidget {
  const new({required this.results, super.key});

  final List<HomeResult> results;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return HomeSection(
      key: const Key('home.results'),
      title: l10n.homeRecentResults,
      empty: l10n.homeRecentResultsNone,
      children: [
        for (final result in results)
          AppCard(
            key: ValueKey('home.result.${result.publicationId}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(result.examName, style: text.titleSmall),
                if (_classSection(result.className, result.sectionName).isNotEmpty)
                  Text(_classSection(result.className, result.sectionName), style: text.bodySmall),
                Text(l10n.resultsSummary(result.passedStudents, result.totalStudents), style: text.bodyMedium),
                if (result.classAveragePercentage != null)
                  Text(l10n.resultsAverage(result.classAveragePercentage!), style: text.bodySmall),
              ],
            ),
          ),
      ],
    );
  }
}

/// The latest published results of a parent's child, without the subjects.
class HomeMarksCard extends StatelessWidget {
  const new({required this.marks, required this.open, super.key});

  final List<HomeMarks> marks;
  final HomeOpen open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return HomeSection(
      key: const Key('home.marks'),
      title: l10n.homeRecentMarks,
      empty: l10n.homeRecentMarksNone,
      actionLabel: l10n.homeSeeAll,
      onAction: () => open(AppRoutes.childResults),
      children: [
        for (final result in marks)
          AppCard(
            onTap: () => open(AppRoutes.childResults),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(result.examName, style: text.titleSmall),
                Text(
                  l10n.homeMarksLine(
                    _figure(result.totalObtained),
                    _figure(result.totalMax),
                    _figure(result.percentage),
                  ),
                  style: text.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (result.gradeName != null) Text(l10n.resultsGrade(result.gradeName!), style: text.bodySmall),
                    StatusChip(
                      label: result.isPassed ? l10n.resultsPassed : l10n.resultsFailed,
                      tone: result.isPassed ? StatusTone.success : StatusTone.error,
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}
