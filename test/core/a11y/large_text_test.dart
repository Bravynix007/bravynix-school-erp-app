import 'package:bravynix_school_erp/core/a11y/large_text.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<bool> at(WidgetTester tester, double scale) async {
    late bool result;
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Builder(
          builder: (context) {
            result = largeText(context);
            return const SizedBox();
          },
        ),
      ),
    );
    return result;
  }

  testWidgets('is false up to 130% and true above it', (tester) async {
    expect(await at(tester, 1), isFalse);
    expect(await at(tester, 1.3), isFalse);
    expect(await at(tester, 1.31), isTrue);
    expect(await at(tester, 2), isTrue);
  });
}
