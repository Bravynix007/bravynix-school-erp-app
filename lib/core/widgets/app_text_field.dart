import 'dart:math' as math;

import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A label above the field, an optional red star, then the field. The theme
/// supplies the fill, corners and focus ring. `mono` sets IDs and codes in
/// tabular figures.
class AppTextField extends StatelessWidget {
  const new({
    required this.label,
    this.controller,
    this.hint,
    this.helper,
    this.error,
    this.required = false,
    this.requiredLabel,
    this.mono = false,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.prefixIcon,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.autofillHints,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
    this.counterFrom,
    this.showLabel = true,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? helper;

  /// Shown under the field in red, with an icon, and replaces the helper.
  final String? error;
  final bool required;

  /// The word "Required" in the app's language, spoken as a hint. VoiceOver
  /// has no required trait and older TalkBack ignores it, so the spoken word
  /// is passed in by the screen like every other string.
  final String? requiredLabel;
  final bool mono;
  final bool enabled;
  final bool readOnly;
  final bool obscureText;
  final IconData? prefixIcon;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;

  /// With [maxLines] above one, the field starts this tall and grows as it fills; left out, it is [maxLines] tall.
  final int? minLines;
  final int maxLines;
  final int? maxLength;

  /// The count under a field with a [maxLength] shows only from this many characters; left out, it always shows.
  final int? counterFrom;

  /// Whether the label is drawn above the field. A field whose hint says what it is for may leave it out; a screen
  /// reader is told the label either way.
  final bool showLabel;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    assert(!required || requiredLabel != null, 'A required field needs requiredLabel (the spoken word "Required")');
    final theme = Theme.of(context);
    final style = mono ? theme.textTheme.bodyMedium?.merge(AppTextStyles.code) : theme.textTheme.bodyMedium;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel) ...[
          FieldLabel(label: label, required: required),
          const SizedBox(height: AppSpacing.xxs),
        ],
        Semantics(
          label: label,
          isRequired: required,
          hint: required ? requiredLabel : null,
          // Typing stops at the limit, but text put in through the controller (dictation) can pass it, and a count of
          // our own gets none of Flutter's look for that, so such a field watches its controller.
          child: counterFrom == null || controller == null
              ? _field(style, over: false)
              : ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller!,
                  builder: (_, value, _) => _field(style, over: value.text.characters.length > (maxLength ?? 0)),
                ),
        ),
      ],
    );
  }

  /// [over] is a text longer than [maxLength]: the border turns to the error colour, as the count does.
  Widget _field(TextStyle? style, {required bool over}) => TextField(
    controller: controller,
    enabled: enabled,
    readOnly: readOnly,
    obscureText: obscureText,
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    inputFormatters: inputFormatters,
    autofillHints: autofillHints,
    minLines: minLines,
    maxLines: maxLines,
    maxLength: maxLength,
    buildCounter: counterFrom == null ? null : _lateCounter,
    onChanged: onChanged,
    onSubmitted: onSubmitted,
    onTap: onTap,
    style: style,
    decoration: fieldDecoration(
      hint: hint,
      helper: helper,
      // An empty error is the red border with no line of words, as Flutter does for its own count.
      error: error ?? (over ? '' : null),
      prefixIcon: prefixIcon,
      suffix: suffix,
    ),
  );

  /// The platform's count, "950/1000" read out as how many are left, once the text reaches [counterFrom].
  Widget? _lateCounter(BuildContext context, {required int currentLength, required bool isFocused, int? maxLength}) {
    if (maxLength == null || currentLength < counterFrom!) return null;
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall;
    return Text(
      '$currentLength/$maxLength',
      style: currentLength > maxLength ? style?.copyWith(color: theme.colorScheme.error) : style,
      // None are left once the text is over the limit, never fewer than none.
      semanticsLabel: MaterialLocalizations.of(context)
          .remainingTextFieldCharacterCount(math.max(0, maxLength - currentLength)),
    );
  }
}

/// The text above a field. The label and its star are hidden from screen
/// readers: the field speaks its own label, the platform's required state
/// and the `requiredLabel` hint, so nothing is said twice.
class FieldLabel extends StatelessWidget {
  const new({required this.label, this.required = false, super.key});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColors.ink);
    return ExcludeSemantics(
      child: Text.rich(
        TextSpan(
          text: label,
          children: [
            if (required)
              TextSpan(
                text: ' *',
                style: style?.copyWith(color: AppColors.error),
              ),
          ],
        ),
        style: style,
      ),
    );
  }
}

/// The decoration every AppTextField-family control shares.
InputDecoration fieldDecoration({
  String? hint,
  String? helper,
  String? error,
  IconData? prefixIcon,
  Widget? suffix,
}) {
  return InputDecoration(
    hintText: hint,
    // As many for the hint and the helper as an error has: at the largest text sizes even a short sentence runs to
    // several lines, and a cut one says nothing.
    hintMaxLines: 6,
    helperText: helper,
    helperMaxLines: 6,
    errorText: error,
    errorMaxLines: 6,
    prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
    suffixIcon: suffix,
  );
}
