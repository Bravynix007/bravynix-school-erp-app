import 'package:bravynix_school_erp/core/widgets/choice_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  const options = [(id: 'a', name: 'Alpha'), (id: 'b', name: 'Beta')];

  Future<void> open(
    WidgetTester tester, {
    required void Function(({String? id})?) done,
    String? anyLabel,
    String? selected,
  }) async {
    await tester.pumpApp(
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => done(
            await showChoiceSheet(
              context,
              title: 'Pick',
              options: options,
              selected: selected,
              keyPrefix: 'pick',
              anyLabel: anyLabel,
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('answers the ID of the option chosen, and offers no "any" unless asked', (tester) async {
    ({String? id})? answer;
    await open(tester, done: (value) => answer = value);
    expect(find.text('Pick'), findsOneWidget);
    expect(find.byKey(const Key('pick.any')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('pick.option.b')));
    await tester.pumpAndSettle();
    expect(answer?.id, 'b');
  });

  testWidgets('with an "any" label it offers no choice, which answers a null ID', (tester) async {
    ({String? id})? answer = (id: 'unset');
    await open(tester, anyLabel: 'Any', selected: 'a', done: (value) => answer = value);
    expect(find.text('Any'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pick.any')));
    await tester.pumpAndSettle();
    expect(answer, isNotNull);
    expect(answer!.id, isNull);
  });

  testWidgets('a sheet dismissed without a choice answers nothing', (tester) async {
    ({String? id})? answer = (id: 'unset');
    await open(tester, done: (value) => answer = value);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(answer, isNull);
  });
}
