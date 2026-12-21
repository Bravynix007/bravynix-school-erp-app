import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/widgets/count_up.dart';
import 'package:bravynix_school_erp/core/widgets/stat_tile.dart';
import 'package:bravynix_school_erp/features/home/domain/home_overview.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_section.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// A teacher's two tiles: the periods they teach today, and the diary entries they still owe for them. Each opens the
/// screen it counts. A tile whose number could not be read is left out.
class HomeTeacherTiles extends StatelessWidget {
  const new({required this.lessons, required this.diaryDue, required this.open, super.key});

  /// Today's periods, breaks and all; null when the timetable could not be read.
  final List<HomeLesson>? lessons;
  final int? diaryDue;
  final HomeOpen open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final periods = lessons?.where((lesson) => !lesson.isBreak).length;
    return StatTileRow(
      tiles: [
        if (periods != null)
          StatTile(
            key: const Key('home.tile.periods'),
            label: l10n.homeTilePeriods,
            value: periods.toString(),
            count: StatCount.of(periods),
            icon: Icons.schedule_outlined,
            onTap: () => open(AppRoutes.timetable),
          ),
        if (diaryDue != null)
          StatTile(
            key: const Key('home.tile.diaryDue'),
            label: l10n.homeTileDiaryDue,
            value: diaryDue.toString(),
            count: StatCount.of(diaryDue!),
            icon: Icons.edit_note_outlined,
            onTap: () => open(AppRoutes.diary),
          ),
      ],
    );
  }
}
