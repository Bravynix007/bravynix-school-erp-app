import 'package:bravynix_school_erp/core/widgets/decimal_input.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String typed(List<TextInputFormatter> formatters, List<String> steps) {
    var value = TextEditingValue.empty;
    for (final step in steps) {
      var next = TextEditingValue(text: step);
      for (final formatter in formatters) {
        next = formatter.formatEditUpdate(value, next);
      }
      value = next;
    }
    return value.text;
  }

  test('takes digits with one point, three before it and two after by default', () {
    final formatters = decimalInputFormatters();
    expect(typed(formatters, ['9', '90', '90.', '90.5', '90.55']), '90.55');
    expect(typed(formatters, ['1', '10', '100']), '100');
    expect(typed(formatters, ['.', '.5']), '.5');
  });

  test('does not take a key that breaks the shape, keeping what was there', () {
    final formatters = decimalInputFormatters();
    expect(typed(formatters, ['1', '12', '123', '1234']), '123');
    expect(typed(formatters, ['9', '9.', '9.1', '9.12', '9.123']), '9.12');
    expect(typed(formatters, ['1', '1.', '1.2', '1.2.']), '1.2');
    expect(typed(formatters, ['1', '1a']), '1');
    expect(typed(formatters, ['-']), '');
  });

  test('can be given other widths', () {
    final formatters = decimalInputFormatters(integerDigits: 2, decimals: 1);
    expect(typed(formatters, ['9', '99', '999']), '99');
    expect(typed(formatters, ['9', '9.', '9.5', '9.55']), '9.5');
  });
}
