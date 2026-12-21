import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The confirm button of the dialog on screen: the one that is not the outlined Cancel. Where the two sit (side by
/// side, or stacked with the confirm on top) depends on the room, so no test picks it by its place.
Finder dialogConfirm() => find.descendant(
  of: find.byType(Dialog),
  matching: find.byWidgetPredicate((w) => w is AppButton && w.variant != AppButtonVariant.secondary),
);
