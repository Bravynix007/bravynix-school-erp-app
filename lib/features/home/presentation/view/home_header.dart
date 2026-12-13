import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/widgets/greeting_card.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// "Good morning" over the person's name, with today's date and, once the home is read, their role. The hour and the
/// date are IST, as everywhere in the app.
class HomeHeader extends StatelessWidget {
  const new({required this.name, required this.now, this.date, this.roleName, super.key});

  final String name;
  final DateTime now;

  /// The day the API names as today; before it answers, the day [now] falls on.
  final DateTime? date;
  final String? roleName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hour = Formatters.schoolHour(now);
    final greeting = hour < 12
        ? l10n.homeGreetingMorning
        : hour < 17
        ? l10n.homeGreetingAfternoon
        : l10n.homeGreetingEvening;
    final day = date ?? Formatters.parseDay(Formatters.schoolDay(now))!;
    final shown = DateFormat('EEE, d MMM', Localizations.localeOf(context).toString()).format(day);
    return GreetingCard(
      key: const Key('home.greeting'),
      greeting: greeting,
      name: name,
      message: roleName == null ? shown : l10n.homeDateRole(shown, roleName!),
    );
  }
}
