import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/widgets/date_badge_card.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/events/domain/event.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_section.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// The next events, for every role, with See all.
class HomeEventsCard extends StatelessWidget {
  const new({required this.events, required this.open, super.key});

  final List<SchoolEvent> events;
  final HomeOpen open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return HomeSection(
      key: const Key('home.events'),
      title: l10n.homeUpcomingEvents,
      empty: l10n.homeEventsNone,
      actionLabel: l10n.homeSeeAll,
      onAction: () => open(AppRoutes.events),
      children: [
        for (final event in events)
          DateBadgeCard(
            key: ValueKey('home.event.${event.id}'),
            date: event.startDate,
            title: event.title,
            subtitle: [event.durationLabel, ?event.venue].join(' · '),
            trailing: event.isHoliday ? StatusChip(label: l10n.eventHolidayTag, tone: StatusTone.info) : null,
            onTap: () => open(AppRoutes.event(event.id)),
          ),
      ],
    );
  }
}
