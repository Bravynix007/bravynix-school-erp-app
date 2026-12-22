import 'package:flutter/widgets.dart';

/// Whether the person has set the text size well above the default (over 130%), where a row of words and figures
/// should stack one under another instead of sitting side by side.
bool largeText(BuildContext context) => MediaQuery.textScalerOf(context).scale(14) / 14 > 1.3;

/// Whether the text is at twice the default size or more, where a row's words need the room a picture or an icon beside
/// them would take.
bool largestText(BuildContext context) => MediaQuery.textScalerOf(context).scale(14) / 14 >= 2;
