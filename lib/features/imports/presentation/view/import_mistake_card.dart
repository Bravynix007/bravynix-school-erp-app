import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/features/imports/domain/bulk_import.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// One mistake of a refused row: where it is, what the file holds there, what is wrong and how to fix it.
class ImportMistakeCard extends StatelessWidget {
  const new({required this.mistake, super.key});

  final ImportRowError mistake;

  static const _edgeWidth = 4.0;

  /// [sentence] with [part] of it, what the file holds, in bold, so it stands out from the words around it.
  static TextSpan _withStrong(String sentence, String part, TextStyle? strong) {
    final at = sentence.lastIndexOf(part);
    return TextSpan(
      children: [
        TextSpan(text: sentence.substring(0, at)),
        TextSpan(text: part, style: strong),
        TextSpan(text: sentence.substring(at + part.length)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final column = mistake.column;
    return AppCard(
      padding: EdgeInsets.zero,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: AppColors.error, width: _edgeWidth),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  column == null ? l10n.importMistakeRow(mistake.row) : l10n.importMistakeColumn(mistake.row, column),
                  style: text.titleMedium,
                ),
                if (column != null) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  if (mistake.value case final value?)
                    Text.rich(
                      _withStrong(
                        l10n.importInYourFile(value),
                        value,
                        text.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      style: text.bodyMedium,
                    )
                  else
                    Text(l10n.importEmptyInFile, style: text.bodyMedium),
                ],
                const SizedBox(height: AppSpacing.xxs),
                Text(mistake.message, style: text.bodyMedium?.copyWith(color: AppColors.error)),
                if (mistake.fix case final fix?) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(l10n.importHowToFix(fix), style: text.bodySmall),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
