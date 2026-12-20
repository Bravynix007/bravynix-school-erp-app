import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/widgets/app_avatar.dart';
import 'package:bravynix_school_erp/core/widgets/greeting_card.dart';
import 'package:bravynix_school_erp/core/widgets/logo_avatar.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// "Good morning" over the person's name, with today's date and, once the home is read, their role and the school's logo.
/// The hour and the date are IST, as everywhere in the app.
class HomeHeader extends StatelessWidget {
  const new({
    required this.name,
    required this.now,
    this.date,
    this.roleName,
    this.roleDetail,
    this.logoUrl,
    super.key,
  });

  final String name;
  final DateTime now;

  /// The day the API names as today; before it answers, the day [now] falls on.
  final DateTime? date;
  final String? roleName;

  /// What more there is to say of the role, in a pill of its own: the section a teacher leads.
  final String? roleDetail;

  /// The school's logo; with none, the card has no picture, as before logos.
  final String? logoUrl;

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
      date: shown,
      badges: [?roleName, ?roleDetail],
      // At the largest text sizes the name and the day need the whole card, as a row leaves out an avatar.
      trailing: logoUrl == null || !avatarFitsBesideText(context)
          ? null
          : LogoAvatar.network(
              key: const Key('home.logo'),
              name: l10n.homeSchoolLogo,
              url: logoUrl,
              size: AvatarSize.large,
            ),
    );
  }
}
