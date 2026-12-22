import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/timetable_day_card.dart';
import 'package:bravynix_school_erp/features/timetable/presentation/view/day_name.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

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
