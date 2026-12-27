import 'package:flutter/material.dart';

/// The platform's calendar has fixed columns and its clock a fixed dial: above this size their numbers and letters no
/// longer fit them, and are cut or drawn over each other.
Widget withPickerTextScale(Widget picker) => MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: picker);
