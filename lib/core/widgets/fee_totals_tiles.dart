import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/format/money.dart';
import 'package:bravynix_school_erp/core/widgets/app_progress.dart';
import 'package:bravynix_school_erp/core/widgets/count_up.dart';
import 'package:bravynix_school_erp/core/widgets/stat_tile.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// What has come in and what is still owed: the collected fees filled with the accent, with how far along it is, beside
/// the pending amount in red. The one pair of fee tiles, on the Home of an Owner or Admin and on the Fees screen.
///
/// Amounts are the API's exact decimal strings; [percent] is 0 to 100, null while nothing is billed.
class FeeTotalsTiles extends StatelessWidget {
  const new({
    required this.collected,
    required this.pending,
    required this.total,
    required this.percent,
    required this.collectedLabel,
    required this.pendingLabel,
    this.collectedKey,
    this.pendingKey,
    this.owingLabel,
    super.key,
  });

  final String collected;
  final String pending;
  final String total;
  final double? percent;
  final String collectedLabel;
  final String pendingLabel;
  final Key? collectedKey;
  final Key? pendingKey;

  /// Who owes it, in words ("42 students owe"), as a red chip under the pending amount; none when nobody does.
  final String? owingLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final shown = shownPercentOf(collected: collected, pending: pending, percent: percent);
    final totalText = Formatters.rupees(total);
    return StatTileRow(
      tiles: [
        StatTile.hero(
          key: collectedKey,
          label: collectedLabel,
          value: Formatters.rupees(collected),
          count: StatCount.rupees(collected),
          icon: Icons.payments_outlined,
          figure: StatFigure.small,
          badge: shown == null ? null : l10n.feeTotalsPercent(shown.toString()),
          badgeLabel: shown == null ? null : l10n.feeTotalsPercentLabel(shown.toString()),
          note: l10n.feeTotalsOf(totalText),
          chart: percent == null
              ? null
              : AppProgressBar(
                  value: (percent! / 100).clamp(0, 1),
                  semanticLabel: l10n.feeTotalsProgressLabel(shown.toString(), totalText),
                  color: scheme.onPrimary,
                  trackColor: scheme.onPrimary.withValues(alpha: 0.25),
                ),
        ),
        StatTile(
          key: pendingKey,
          label: pendingLabel,
          value: Formatters.rupees(pending),
          count: StatCount.rupees(pending),
          icon: Icons.receipt_long_outlined,
          tone: StatusTone.error,
          figure: StatFigure.small,
          chart: owingLabel == null
              ? null
              : Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: StatusChip(label: owingLabel!, tone: StatusTone.error),
                ),
        ),
      ],
    );
  }
}
