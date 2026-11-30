import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/sticky_bottom_actions.dart';
import 'package:bravynix_school_erp/features/grade_bands/domain/grade_band.dart';
import 'package:bravynix_school_erp/features/grade_bands/presentation/bloc/grade_band_form_bloc.dart';
import 'package:bravynix_school_erp/features/grade_bands/presentation/view/grade_band_form_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/grade_bands.dart';
import '../../helpers/leaving_a_form.dart';
import '../../helpers/pump_app.dart';

class _MockFormBloc extends MockBloc<GradeBandFormEvent, GradeBandFormState> implements GradeBandFormBloc;

ApiFailure _failure(int status, String code, {List<FieldError> fields = const []}) =>
    ApiFailure(statusCode: status, code: code, message: 'server words', fieldErrors: fields);

void main() {
  late _MockFormBloc bloc;
  setUpAll(
    () => registerFallbackValue(
      const GradeBandFormSubmitted(
        GradeBandFields(name: '', minPercentage: '', maxPercentage: '', gradePoint: '', description: ''),
      ),
    ),
  );
  setUp(() => bloc = _MockFormBloc());

  Future<void> pump(
    WidgetTester tester,
    GradeBandFormState state, {
    GradeBand? band,
    double textScale = 1,
    Size size = const Size(400, 1400),
  }) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpAppScaled(
      BlocProvider<GradeBandFormBloc>.value(
        value: bloc,
        child: GradeBandFormView(band: band),
      ),
      textScale: textScale,
      size: size,
    );
  }

  Finder inputOf(String key) => find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField));

  String textOf(WidgetTester tester, String key) => tester.widget<TextField>(inputOf(key)).controller!.text;

  GradeBandFormSubmitted submitted() => verify(() => bloc.add(captureAny())).captured.single as GradeBandFormSubmitted;

  testWidgets('an empty form to add', (tester) async {
    await pump(tester, const GradeBandFormEditing());
    expect(find.text('Add grade band'), findsOneWidget);
    for (final key in ['name', 'min', 'max', 'point', 'description']) {
      expect(textOf(tester, 'gradeBandForm.$key'), isEmpty);
    }
  });

  testWidgets('an edit starts from the band, writing the numbers as a person does', (tester) async {
    await pump(tester, const GradeBandFormEditing(), band: lowBand);
    expect(find.text('Edit grade band'), findsOneWidget);
    expect(textOf(tester, 'gradeBandForm.name'), 'B2');
    expect(textOf(tester, 'gradeBandForm.min'), '60.5');
    expect(textOf(tester, 'gradeBandForm.max'), '70.99');
    expect(textOf(tester, 'gradeBandForm.point'), isEmpty);
    expect(textOf(tester, 'gradeBandForm.description'), isEmpty);
  });

  testWidgets('an edit shows a whole number without a point, and the grade point and description', (tester) async {
    await pump(tester, const GradeBandFormEditing(), band: topBand);
    expect(textOf(tester, 'gradeBandForm.min'), '91');
    expect(textOf(tester, 'gradeBandForm.max'), '100');
    expect(textOf(tester, 'gradeBandForm.point'), '10');
    expect(textOf(tester, 'gradeBandForm.description'), 'Outstanding');
  });

  testWidgets('Save sends what is typed', (tester) async {
    await pump(tester, const GradeBandFormEditing());
    await tester.enterText(inputOf('gradeBandForm.name'), 'A2');
    await tester.enterText(inputOf('gradeBandForm.min'), '81');
    await tester.enterText(inputOf('gradeBandForm.max'), '90.99');
    await tester.enterText(inputOf('gradeBandForm.point'), '9');
    await tester.enterText(inputOf('gradeBandForm.description'), 'Excellent');
    await tester.tap(find.text('Save'));
    expect(
      submitted().fields,
      const GradeBandFields(
        name: 'A2',
        minPercentage: '81',
        maxPercentage: '90.99',
        gradePoint: '9',
        description: 'Excellent',
      ),
    );
  });

  testWidgets('the percentages and the grade point take digits and one point, two decimals at most', (tester) async {
    await pump(tester, const GradeBandFormEditing());
    for (final key in ['min', 'max', 'point']) {
      await tester.enterText(inputOf('gradeBandForm.$key'), '12.34');
      for (final refused in ['12.345', '12.3.4', '1234.5', '1a', '-5']) {
        await tester.enterText(inputOf('gradeBandForm.$key'), refused);
        expect(textOf(tester, 'gradeBandForm.$key'), '12.34', reason: refused);
      }
    }
  });

  testWidgets('the name holds 20 characters and the description 100', (tester) async {
    await pump(tester, const GradeBandFormEditing());
    await tester.enterText(inputOf('gradeBandForm.name'), 'x' * 30);
    expect(textOf(tester, 'gradeBandForm.name'), hasLength(20));
    await tester.enterText(inputOf('gradeBandForm.description'), 'y' * 120);
    expect(textOf(tester, 'gradeBandForm.description'), hasLength(100));
  });

  testWidgets('while saving, Save does nothing', (tester) async {
    await pump(tester, const GradeBandFormEditing(saving: true), band: topBand);
    final save = find.descendant(of: find.byType(StickyBottomActions), matching: find.byType(FilledButton));
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
  });

  testWidgets('shows a field left empty as required, and a lone point as not a number, under that field', (
    tester,
  ) async {
    await pump(
      tester,
      const GradeBandFormEditing(
        failure: ApiFailure.invalid([
          FieldError.required('name'),
          FieldError(field: 'minPercentage', code: 'INVALID_NUMBER', message: ''),
        ]),
      ),
    );
    expect(find.text('This field is required.'), findsOneWidget);
    expect(find.text('Enter a number, such as 90 or 90.5.'), findsOneWidget);
    expect(find.byKey(const Key('gradeBandForm.error')), findsNothing);
  });

  testWidgets('says a percentage or grade point out of range under its field, in the app words', (tester) async {
    await pump(
      tester,
      GradeBandFormEditing(
        failure: _failure(
          400,
          'VALIDATION_FAILED',
          fields: const [
            FieldError(field: 'minPercentage', code: 'OUT_OF_RANGE', message: 'A value is out of the allowed range'),
            FieldError(field: 'maxPercentage', code: 'OUT_OF_RANGE', message: 'A value is out of the allowed range'),
            FieldError(field: 'gradePoint', code: 'OUT_OF_RANGE', message: 'A value is out of the allowed range'),
          ],
        ),
      ),
    );
    Finder under(String key, String text) => find.descendant(of: find.byKey(Key(key)), matching: find.text(text));
    expect(under('gradeBandForm.min', 'Enter a percentage from 0 to 100.'), findsOneWidget);
    expect(under('gradeBandForm.max', 'Enter a percentage from 0 to 100, not below the lowest.'), findsOneWidget);
    expect(under('gradeBandForm.point', 'Enter a grade point from 0 to 10.'), findsOneWidget);
    expect(find.byKey(const Key('gradeBandForm.error')), findsNothing);
  });

  testWidgets('says an overlap under the lowest percentage, and a taken name under the name, in the app words', (
    tester,
  ) async {
    await pump(
      tester,
      GradeBandFormEditing(
        failure: _failure(
          409,
          'GRADE_BAND_OVERLAP',
          fields: const [
            FieldError(field: 'minPercentage', code: 'GRADE_BAND_OVERLAP', message: 'x'),
            FieldError(field: 'name', code: 'DUPLICATE', message: 'x'),
          ],
        ),
      ),
    );
    Finder under(String key, String text) =>
        find.descendant(of: find.byKey(Key(key)), matching: find.textContaining(text));
    expect(under('gradeBandForm.min', 'shares a percentage with another grade band'), findsOneWidget);
    expect(under('gradeBandForm.name', 'has this name'), findsOneWidget);
    expect(find.byKey(const Key('gradeBandForm.error')), findsNothing);
  });

  testWidgets('says a refusal that names no field above the form', (tester) async {
    await pump(tester, GradeBandFormEditing(failure: _failure(404, 'NOT_FOUND')), band: lowBand);
    expect(find.byKey(const Key('gradeBandForm.error')), findsOneWidget);
    expect(find.textContaining('could not be found'), findsOneWidget);
    expect(find.byKey(const Key('gradeBandForm.backToList')), findsNothing);
  });

  leavingAFormTests(
    backToList: const Key('gradeBandForm.backToList'),
    setFailure: (failure) => when(() => bloc.state).thenReturn(GradeBandFormEditing(failure: failure)),
    form: () => BlocProvider<GradeBandFormBloc>.value(
      value: bloc,
      child: const GradeBandFormView(band: lowBand),
    ),
  );

  testWidgets('closes with true and says so once saved', (tester) async {
    whenListen(
      bloc,
      Stream.value(const GradeBandFormSaved(topBand)),
      initialState: const GradeBandFormEditing(saving: true),
    );
    bool? closedWith;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () async => closedWith = await context.push<bool>('/form'),
              child: const Text('open'),
            ),
          ),
        ),
        GoRoute(
          path: '/form',
          builder: (_, _) => BlocProvider<GradeBandFormBloc>.value(value: bloc, child: const GradeBandFormView()),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light(),
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(closedWith, isTrue);
    expect(find.text('Grade band saved'), findsOneWidget);
  });

  for (final band in [null, topBand]) {
    testWidgets('reads whole at a large text scale on a small phone, ${band == null ? 'to add' : 'to edit'}', (
      tester,
    ) async {
      await pump(
        tester,
        GradeBandFormEditing(failure: _failure(404, 'NOT_FOUND')),
        band: band,
        textScale: 2,
        size: const Size(320, 2400),
      );
      expect(tester.takeException(), isNull);
      expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
    });
  }
}
