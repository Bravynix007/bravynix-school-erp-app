import 'dart:async';

import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/accent_surface.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_progress.dart';
import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:bravynix_school_erp/features/home/domain/home_overview.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// Where a period stands at this minute of the day.
enum PeriodStanding { past, now, next, later }

/// `HH:mm` as the minute of the day.
int _minuteOf(String time) {
  final parts = time.split(':');
  return int.parse(parts[0]) * 60 + int.parse(parts[1]);
}

/// The standing of each period at [minute]: the one that has begun and not ended is now, the first that has not begun is
/// next, those after it are later, and those that ended are past.
List<PeriodStanding> standingsAt(List<HomeLesson> lessons, int minute) {
  var nextTaken = false;
  final standings = <PeriodStanding>[];
  for (final lesson in lessons) {
    if (minute >= _minuteOf(lesson.endTime)) {
      standings.add(PeriodStanding.past);
    } else if (minute >= _minuteOf(lesson.startTime)) {
      standings.add(PeriodStanding.now);
    } else if (nextTaken) {
      standings.add(PeriodStanding.later);
    } else {
      nextTaken = true;
      standings.add(PeriodStanding.next);
    }
  }
  return standings;
}

/// Today's periods as cards that scroll sideways, in order. The period that is on now is filled with the accent and
/// shows how far it has gone, the one after it says "Next", and the strip opens at whichever of the two there is. It
/// reads the clock again at every minute and when the app comes back to the screen, so what it says is on now stays so.
class HomePeriodStrip extends StatefulWidget {
  const new({required this.lessons, required this.clock, super.key});

  final List<HomeLesson> lessons;

  /// The instant now; the minute of the school's day (IST) tells where each period stands.
  final DateTime Function() clock;

  @override
  State<HomePeriodStrip> createState() => _HomePeriodStripState();
}

class _HomePeriodStripState extends State<HomePeriodStrip> with WidgetsBindingObserver {
  ScrollController? _controller;
  late DateTime _now = widget.clock();
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleTick();
  }

  /// Reads the clock again at the next minute boundary.
  void _scheduleTick() {
    _tick?.cancel();
    _tick = Timer(Duration(seconds: 60 - widget.clock().toUtc().second), _readClock);
  }

  void _readClock() {
    if (!mounted) return;
    setState(() => _now = widget.clock());
    _scheduleTick();
  }

  // A timer can miss the minutes the app slept through.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _readClock();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tick?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minute = Formatters.schoolMinuteOfDay(_now);
    final standings = standingsAt(widget.lessons, minute);
    final cards = [
      for (final (i, lesson) in widget.lessons.indexed)
        _PeriodCard(lesson: lesson, standing: standings[i], minute: minute),
    ];
    final width = _cardWidth(context, widget.lessons);
    final first = standings.indexWhere((standing) => standing == PeriodStanding.now || standing == PeriodStanding.next);
    _controller ??= ScrollController(initialScrollOffset: first <= 0 ? 0 : first * (width + AppSpacing.xs));
    return SingleChildScrollView(
      key: const Key('home.periods'),
      controller: _controller,
      scrollDirection: Axis.horizontal,
      // The glass lift of a card reaches past it, so the strip does not cut it short.
      clipBehavior: Clip.none,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, card) in cards.indexed) ...[
              if (i > 0) const SizedBox(width: AppSpacing.xs),
              SizedBox(width: width, child: card),
            ],
          ],
        ),
      ),
    );
  }

  /// Wide enough for the longest word of any card, never narrower than the board's.
  static double _cardWidth(BuildContext context, List<HomeLesson> lessons) {
    final text = Theme.of(context).textTheme;
    var widest = 0.0;
    for (final lesson in lessons) {
      for (final (words, style) in [
        (_title(AppLocalizations.of(context), lesson), text.titleMedium),
        (_who(lesson).join(' '), text.bodySmall),
      ]) {
        final word = longestWordWidth(context, words, style);
        if (word > widest) widest = word;
      }
    }
    return (widest + 2 * AppSpacing.md + 2).clamp(_minCardWidth, double.infinity);
  }

  static const double _minCardWidth = 148;
}

String _title(AppLocalizations l10n, HomeLesson lesson) => lesson.isBreak
    ? lesson.label ?? l10n.homeBreak
    : lesson.subjectName ?? lesson.label ?? l10n.homePeriod(lesson.periodNo);

/// Who and where: the teacher, and the class and section.
List<String> _who(HomeLesson lesson) {
  if (lesson.isBreak) return const [];
  final place = [?lesson.className, ?lesson.sectionName].join(' ');
  return [?lesson.teacherName, if (place.isNotEmpty) place];
}

class _PeriodCard extends StatelessWidget {
  const new({required this.lesson, required this.standing, required this.minute});

  final HomeLesson lesson;
  final PeriodStanding standing;
  final int minute;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final filled = standing == PeriodStanding.now;
    final ink = filled ? scheme.onPrimary : null;
    final muted = standing == PeriodStanding.past ? AppColors.inkTertiary : null;
    final title = _title(l10n, lesson);
    final who = _who(lesson);
    final start = _minuteOf(lesson.startTime);
    final end = _minuteOf(lesson.endTime);
    final tag = switch (standing) {
      PeriodStanding.now => l10n.homeLessonNow,
      PeriodStanding.next => l10n.homeLessonNext,
      _ => null,
    };
    final gone = end > start ? ((minute - start) / (end - start)).clamp(0, 1).toDouble() : 0.0;
    final spoken = [
      ?tag,
      title,
      ...who,
      l10n.homeLessonTimes(lesson.startTime, lesson.endTime),
      if (filled) l10n.homeLessonProgress((gone * 100).round()),
    ].join(', ');
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.xs,
          children: [
            Text(lesson.startTime, style: text.titleSmall?.copyWith(color: ink ?? muted)),
            if (tag != null && filled)
              DecoratedBox(
                decoration: ShapeDecoration(
                  color: scheme.onPrimary.withValues(alpha: 0.2),
                  shape: const StadiumBorder(),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xxs),
                  child: Text(tag, style: text.labelMedium?.copyWith(color: ink)),
                ),
              )
            else if (tag != null)
              Text(tag, style: text.labelMedium?.copyWith(color: AppColors.inkSecondary)),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (lesson.isBreak)
              Row(
                children: [
                  Icon(Icons.schedule_outlined, size: 20, color: ink ?? muted),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(title, style: text.titleMedium?.copyWith(color: ink ?? muted)),
                  ),
                ],
              )
            else
              Text(title, style: text.titleMedium?.copyWith(color: ink ?? muted)),
            if (lesson.isBreak)
              Text(l10n.homeBreakMinutes(end - start), style: text.bodySmall?.copyWith(color: ink ?? muted))
            else
              for (final line in who) Text(line, style: text.bodySmall?.copyWith(color: ink ?? muted)),
            if (filled && end > start) ...[
              const SizedBox(height: AppSpacing.xs),
              AppProgressBar(
                value: gone,
                semanticLabel: l10n.homeLessonProgress((gone * 100).round()),
                color: scheme.onPrimary,
                trackColor: scheme.onPrimary.withValues(alpha: 0.25),
                height: 4,
              ),
            ],
          ],
        ),
      ],
    );
    final card = filled
        ? AccentSurface(
            onTap: null,
            child: Padding(padding: const EdgeInsets.all(AppSpacing.md), child: content),
          )
        : AppCard(child: content);
    return Semantics(
      key: ValueKey('home.lesson.${lesson.periodNo}'),
      container: true,
      label: spoken,
      child: ExcludeSemantics(child: card),
    );
  }
}
