import 'package:flutter/services.dart';

/// What a field for a plain decimal takes (a percentage, a mark): digits and at most one point, with [integerDigits]
/// digits before it and [decimals] after. A key that would break that is not taken, so the field never holds a number the
/// API would refuse for its shape.
List<TextInputFormatter> decimalInputFormatters({int integerDigits = 3, int decimals = 2}) => [
  _ShapeFormatter(RegExp('^\\d{0,$integerDigits}(\\.\\d{0,$decimals})?\$')),
];

class _ShapeFormatter extends TextInputFormatter {
  const new(this._shape);

  final RegExp _shape;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) =>
      _shape.hasMatch(newValue.text) ? newValue : oldValue;
}
