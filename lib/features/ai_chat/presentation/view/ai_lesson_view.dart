import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_lesson.dart';
import 'package:bravynix_school_erp/features/ai_chat/presentation/view/ai_picture_view.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';

/// The heading a part is drawn under; an explanation has none.
String? _headingOf(AppLocalizations l10n, AiPart part) => switch (part) {
  AiTextPart(kind: AiTextKind.example) => l10n.aiLessonExample,
  AiTextPart(kind: AiTextKind.yourTurn) => l10n.aiLessonTurn,
  AiTextPart() || AiUnreadPart() => null,
  AiFormulaPart() => l10n.aiLessonFormula,
  AiStepsPart() => l10n.aiLessonSteps,
  AiPicturePart() => l10n.aiLessonPicture,
};

/// The lesson as a screen reader says it: each part after its heading.
String aiLessonLabel(AppLocalizations l10n, List<AiPart> parts) => [
  for (final part in parts) ...[?_headingOf(l10n, part), spokenOf(part)],
].join('\n');

/// A learning answer drawn part by part (PRD 7.15). The caller draws only a lesson that `canDrawLesson`.
class AiLessonView extends StatelessWidget {
  const new(this.parts, {super.key});

  final List<AiPart> parts;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (index, part) in parts.indexed) ...[
        if (index > 0) const SizedBox(height: AppSpacing.sm),
        _Part(part),
      ],
    ],
  );
}

class _Part extends StatelessWidget {
  const new(this.part);

  final AiPart part;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final body = theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurface);
    final heading = _headingOf(AppLocalizations.of(context), part);
    final content = switch (part) {
      AiTextPart(:final text) => Text(text, style: body),
      AiFormulaPart(:final maths, :final caption) => _Card(
        child: Column(
          children: [
            _Maths(maths, style: theme.textTheme.titleLarge!, alignment: WrapAlignment.center),
            if (caption != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(caption, style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
      AiStepsPart(:final steps) => _Steps(steps),
      AiPicturePart(:final picture) => _Card(child: AiPictureView(picture)),
      AiUnreadPart() => const SizedBox.shrink(),
    };
    final section = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (heading != null) ...[
          Text(heading.toUpperCase(), style: theme.textTheme.labelSmall?.copyWith(color: scheme.primary)),
          const SizedBox(height: AppSpacing.xxs),
        ],
        content,
      ],
    );
    // The question to try stands out from the rest of the lesson.
    if (part case AiTextPart(kind: AiTextKind.yourTurn)) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
        child: section,
      );
    }
    return section;
  }
}

/// A white panel for a picture or a formula.
class _Card extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AppSpacing.sm),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      // The panel is told apart from the bubble it lies on by its edge.
      border: Border.all(color: AppColors.border),
      borderRadius: BorderRadius.circular(AppRadius.button),
    ),
    child: child,
  );
}

/// The marks that join the letters of the Indian scripts. The maths library sets one code point at a time, so it would
/// draw those letters apart.
final _joiningMarks = RegExp(r'\p{M}', unicode: true);

/// The signs a line of maths may go on to the next line after: two things are equal or compared, or one becomes another.
const _breakSigns = {
  '=',
  '<',
  '>',
  r'\approx',
  r'\ne',
  r'\neq',
  r'\le',
  r'\leq',
  r'\ge',
  r'\geq',
  r'\to',
  r'\rightarrow',
  r'\longrightarrow',
  r'\Rightarrow',
};

/// A command, an escaped character or one character of TeX.
final _texToken = RegExp(r'\\[a-zA-Z]+|\\.|.', dotAll: true);

/// The line cut after each of its break signs that stands outside braces.
List<String> _piecesOf(String tex) {
  final pieces = <String>[];
  final piece = StringBuffer();
  var depth = 0;
  for (final match in _texToken.allMatches(tex)) {
    final token = match[0]!;
    piece.write(token);
    if (token == '{') depth++;
    if (token == '}') depth--;
    if (depth == 0 && _breakSigns.contains(token)) {
      pieces.add(piece.toString());
      piece.clear();
    }
  }
  return [...pieces, if (piece.toString().trim().isNotEmpty) piece.toString()];
}

/// A line of maths drawn properly, going on to the next line after a sign when it is wider than the card; written in
/// plain characters when it cannot be drawn.
class _Maths extends StatelessWidget {
  const new(this.maths, {required this.style, this.alignment = WrapAlignment.start});

  final AiMaths maths;
  final TextStyle style;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final drawn = style.copyWith(color: Theme.of(context).colorScheme.onSurface);
    final plain = Text(maths.plain, style: drawn);
    if (_joiningMarks.hasMatch(maths.tex)) return plain;
    Math draw(String tex) => Math.tex(tex, textStyle: drawn, onErrorFallback: (_) => plain);
    var pieces = [for (final piece in _piecesOf(maths.tex)) draw(piece)];
    // A cut inside a bracket that grows, or a table, leaves a piece that cannot be read: the line then stays whole.
    if (pieces.any((piece) => piece.parseError != null)) pieces = [draw(maths.tex)];
    if (pieces.any((piece) => piece.parseError != null)) return plain;
    return Wrap(
      alignment: alignment,
      crossAxisAlignment: WrapCrossAlignment.center,
      // The room TeX leaves after such a sign, which a cut there takes away.
      spacing: MediaQuery.textScalerOf(context).scale(drawn.fontSize!) * 5 / 18,
      runSpacing: AppSpacing.xxs,
      // A piece that is wider than the card by itself is made smaller to fit.
      children: [for (final piece in pieces) FittedBox(fit: BoxFit.scaleDown, child: piece)],
    );
  }
}

/// The solving steps, numbered.
class _Steps extends StatelessWidget {
  const new(this.steps);

  final List<AiStep> steps;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // The circle grows with the number in it.
    final circle = MediaQuery.textScalerOf(context).scale(24);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, step) in steps.indexed) ...[
          if (index > 0) const SizedBox(height: AppSpacing.xs),
          Row(
            // A sentence starts beside its number; maths, which may stand two lines tall, is centred on it.
            crossAxisAlignment: step.maths != null ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            children: [
              Container(
                width: circle,
                height: circle,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
                child: Text('${index + 1}', style: theme.textTheme.labelSmall?.copyWith(color: scheme.onPrimary)),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: step.maths != null
                    ? _Maths(step.maths!, style: theme.textTheme.bodyLarge!)
                    : Text(step.text!, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurface)),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
