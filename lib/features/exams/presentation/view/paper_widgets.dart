import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:bravynix_school_erp/core/widgets/timetable_day_card.dart';
import 'package:bravynix_school_erp/features/timetable/presentation/view/day_name.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// One line of a paper. A word wider than the card at a large text size is drawn smaller, never broken in half.
class PaperLine extends StatelessWidget {
  const new(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return LayoutBuilder(
      builder: (context, constraints) =>
          Text(text, style: style, textScaler: fitWordScaler(context, text, style, constraints.maxWidth)),
    );
  }
}

/// The papers of one [day] (`YYYY-MM-DD`) as a card that opens and closes: "Monday, 10-08-2026", and how many. Each of
/// [papers] is one paper's card, spaced from the next.
class PaperDayCard extends StatelessWidget {
  const new({required this.day, required this.papers, super.key});

  final String day;
  final List<Widget> papers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    return TimetableDayCard(
      title: l10n.datesheetDayDate(dayName(locale, Formatters.parseDay(day)!.weekday), Formatters.schoolDate(day)),
      summary: l10n.datesheetDayCount(papers.length),
      initiallyOpen: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: papers,
      ),
    );
  }
}
