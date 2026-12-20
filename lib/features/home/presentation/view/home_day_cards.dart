import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/a11y/large_text.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_progress.dart';
import 'package:bravynix_school_erp/core/widgets/app_tag.dart';
import 'package:bravynix_school_erp/core/widgets/icon_blob.dart';
import 'package:bravynix_school_erp/core/widgets/row_card.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/attendance/presentation/view/attendance_calendar_style.dart';
import 'package:bravynix_school_erp/features/home/domain/home_overview.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_period_strip.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_section.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// A figure from the API as short text: `45` for 45.0, `45.5` for 45.5.
String _figure(num value) => value == value.roundToDouble() ? value.toInt().toString() : value.toStringAsFixed(1);

String _classSection(String? className, String? sectionName) => [?className, ?sectionName].join(' ');

/// Today's periods, for a teacher and a parent (PRD 6.1), as cards that scroll sideways, with a link to the full week.
class HomeTimetableCard extends StatelessWidget {
  const new({required this.lessons, required this.clock, required this.open, super.key});

  final List<HomeLesson> lessons;

  /// The instant now, which tells the period that is on now.
  final DateTime Function() clock;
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
      children: [if (lessons.isNotEmpty) HomePeriodStrip(lessons: lessons, clock: clock)],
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

/// The diary entries on the home: what a teacher wrote last, or what the child's section was told today. One card, a
/// row each: the subject, who and when, the words.
class HomeDiaryCard extends StatelessWidget {
  const new({required this.title, required this.entries, required this.open, super.key});

  final String title;
  final List<HomeDiaryEntry> entries;
  final HomeOpen open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final stacked = largeText(context);
    return HomeSection(
      key: const Key('home.diary'),
      title: title,
      empty: l10n.homeDiaryNone,
      actionLabel: l10n.homeSeeAll,
      onAction: () => open(AppRoutes.diary),
      children: [
        if (entries.isNotEmpty)
          RowCard(
            onTap: () => open(AppRoutes.diary),
            rows: [
              for (final entry in entries)
                Row(
                  key: ValueKey('home.diary.${entry.id}'),
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xxs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              AppTag(entry.subjectName),
                              Text(
                                [
                                  if (_classSection(entry.className, entry.sectionName).isNotEmpty)
                                    _classSection(entry.className, entry.sectionName),
                                  Formatters.schoolDate(Formatters.isoDay(entry.day)),
                                  ?entry.teacherName,
                                ].join(' · '),
                                style: text.bodySmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          // An entry can run to 2,000 characters; the diary has the whole of it.
                          Text(entry.description, style: text.bodyLarge, maxLines: 3, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    // At large text the words get the whole width; the row is a button all the same.
                    if (!stacked) ...[
                      const SizedBox(width: AppSpacing.xs),
                      const Icon(Icons.chevron_right, color: AppColors.inkTertiary),
                    ],
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

/// The results last published for a teacher's sections. One card, a row each: the exam, the section and how many
/// passed, a bar of those who did, and the class average.
class HomeResultsCard extends StatelessWidget {
  const new({required this.results, super.key});

  final List<HomeResult> results;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    // At large text the average goes under the bar, with the figure and its words on one line, not in a column beside.
    final stacked = largeText(context);
    return HomeSection(
      key: const Key('home.results'),
      title: l10n.homeRecentResults,
      empty: l10n.homeRecentResultsNone,
      children: [
        if (results.isNotEmpty)
          RowCard(
            rows: [
              for (final result in results)
                Row(
                  key: ValueKey('home.result.${result.publicationId}'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const IconBlob(icon: Icons.fact_check_outlined),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(result.examName, style: text.titleSmall),
                          Text(
                            [
                              if (_classSection(result.className, result.sectionName).isNotEmpty)
                                _classSection(result.className, result.sectionName),
                              l10n.homeResultPassed(result.passedStudents, result.totalStudents),
                            ].join(' · '),
                            style: text.bodySmall,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          // The words above carry the figure; the bar only draws it.
                          ExcludeSemantics(
                            child: AppProgressBar(
                              value: result.totalStudents == 0
                                  ? 0
                                  : (result.passedStudents / result.totalStudents).clamp(0, 1).toDouble(),
                              semanticLabel: l10n.resultsSummary(result.passedStudents, result.totalStudents),
                            ),
                          ),
                          if (stacked && _averageOf(result) != null) ...[
                            const SizedBox(height: AppSpacing.xs),
                            _ClassAverage(percentage: _averageOf(result)!, inline: true),
                          ],
                        ],
                      ),
                    ),
                    if (!stacked && _averageOf(result) != null) ...[
                      const SizedBox(width: AppSpacing.sm),
                      _ClassAverage(percentage: _averageOf(result)!),
                    ],
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

/// The class average of a result as text with one decimal ("72.5"), or null when no mark was entered.
String? _averageOf(HomeResult result) => double.tryParse(result.classAveragePercentage ?? '')?.toStringAsFixed(1);

class _ClassAverage extends StatelessWidget {
  const new({required this.percentage, this.inline = false});

  final String percentage;

  /// The figure and its words on one line, for a narrow row; else the figure over the words, to the right.
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final figure = (inline ? text.titleSmall : text.titleLarge)?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      container: true,
      label: l10n.resultsAverage(percentage),
      child: ExcludeSemantics(
        child: inline
            ? Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '$percentage%', style: figure),
                    TextSpan(text: ' ${l10n.homeClassAverageShort}', style: text.bodySmall),
                  ],
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('$percentage%', style: figure),
                  Text(l10n.homeClassAverageShort, style: text.bodySmall),
                ],
              ),
      ),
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
