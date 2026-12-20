import 'package:flutter/widgets.dart';

/// Whether the person has set the text size well above the default (over 130%), where a row of words and figures
/// should stack one under another instead of sitting side by side.
bool largeText(BuildContext context) => MediaQuery.textScalerOf(context).scale(14) / 14 > 1.3;
