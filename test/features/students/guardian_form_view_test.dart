import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/model/phone.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/features/students/domain/student_draft.dart';
import 'package:bravynix_school_erp/features/students/domain/student_profile.dart';
import 'package:bravynix_school_erp/features/students/domain/students_repository.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/guardian_entry.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/guardian_form_bloc.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/guardian_form_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/app_font.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/leaving_a_form.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/students.dart';

class _MockFormBloc extends MockBloc<GuardianFormEvent, GuardianFormState> implements GuardianFormBloc;

final Guardian _anil = ashaRecord.guardians.first;
final Guardian _mini = ashaRecord.guardians.last;

final _editing = GuardianFormReady(GuardianEntry.of(_anil), existing: _anil);
const _adding = GuardianFormReady(GuardianEntry.blank(0));

/// The form for [guardian], the address now typed as [email].
GuardianFormReady _typed(Guardian guardian, {required String email}) => GuardianFormReady(
  GuardianEntry(
    0,
    GuardianTexts(
      firstName: guardian.firstName,
      countryCode: guardian.phone.countryCode,
      number: guardian.phone.number,
      email: email,
    ),
    relation: GuardianRelation.father,
    isPrimary: guardian.isPrimary,
    isEmergencyContact: guardian.isEmergencyContact,
  ),
  existing: guardian,
);

ApiFailure _failure(int status, String code, {List<FieldError> fields = const []}) =>
    ApiFailure(statusCode: status, code: code, message: 'server words', fieldErrors: fields);

void main() {
  late _MockFormBloc bloc;

  setUpAll(() {
    registerFallbackValue(const GuardianFormStarted());
    registerFallbackValue(GuardianEntry.of(_anil).draft);
  });
  setUp(() {
    bloc = _MockFormBloc();
    when(() => bloc.guardianId).thenReturn('g1');
  });

  Future<void> pump(
    WidgetTester tester,
    GuardianFormState state, {
    double textScale = 1,
    Size size = const Size(400, 2000),
  }) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpAppScaled(
      BlocProvider<GuardianFormBloc>.value(value: bloc, child: const GuardianFormView()),
      textScale: textScale,
      size: size,
    );
  }

  Finder field(String key) => find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField));
  Switch switchOf(WidgetTester tester, String key) =>
      tester.widget<Switch>(find.descendant(of: find.byKey(Key(key)), matching: find.byType(Switch)));

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  void verifySubmitted() => verify(() => bloc.add(const GuardianFormSubmitted())).called(1);
  void verifyNotSubmitted() => verifyNever(() => bloc.add(const GuardianFormSubmitted()));

  testWidgets('an edit opens with what the guardian has', (tester) async {
    await pump(tester, _editing);
    expect(find.text('Edit guardian'), findsOneWidget);
    expect(tester.widget<TextField>(field('guardianForm.firstName')).controller!.text, 'Anil');
    expect(tester.widget<TextField>(field('guardianForm.email')).controller!.text, 'anil.rao@example.com');
    expect(find.text('Father'), findsOneWidget);
  });

  testWidgets('the primary mark cannot be taken from the primary here', (tester) async {
    await pump(tester, _editing);
    expect(switchOf(tester, 'guardianForm.primary').value, isTrue);
    expect(switchOf(tester, 'guardianForm.primary').onChanged, isNull);
  });

  testWidgets('a new guardian can be made the primary, and marked for emergencies', (tester) async {
    when(() => bloc.guardianId).thenReturn(null);
    await pump(tester, _adding);
    expect(find.text('Add guardian'), findsOneWidget);
    await tester.tap(find.byKey(const Key('guardianForm.primary')));
    await tester.tap(find.byKey(const Key('guardianForm.emergency')));
    verify(() => bloc.add(const GuardianFormPrimaryChosen(isPrimary: true))).called(1);
    verify(() => bloc.add(const GuardianFormEmergencyChosen(isEmergencyContact: true))).called(1);
  });

  testWidgets('the email is marked as required for the primary only', (tester) async {
    Finder star() =>
        find.descendant(of: find.byKey(const Key('guardianForm.email')), matching: find.textContaining('*'));
    await pump(tester, _editing);
    expect(star(), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await pump(tester, GuardianFormReady(GuardianEntry.of(_mini), existing: _mini));
    expect(star(), findsNothing);
  });

  testWidgets('passes on what is typed and chosen', (tester) async {
    when(() => bloc.guardianId).thenReturn(null);
    await pump(tester, _adding);
    await tester.enterText(field('guardianForm.firstName'), 'Meena');
    verify(
      () => bloc.add(const GuardianFormEdited(GuardianTexts(firstName: 'Meena', countryCode: '91'))),
    ).called(1);
    await tester.enterText(field('guardianForm.lastName'), 'Rao');
    await tester.enterText(field('guardianForm.occupation'), 'Doctor');
    verify(
      () => bloc.add(
        const GuardianFormEdited(
          GuardianTexts(firstName: 'Meena', lastName: 'Rao', countryCode: '91', occupation: 'Doctor'),
        ),
      ),
    ).called(1);
    await tester.tap(find.byKey(const Key('guardianForm.relation')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mother').last);
    await tester.pumpAndSettle();
    verify(() => bloc.add(const GuardianFormRelationChosen(GuardianRelation.mother))).called(1);
  });

  testWidgets('shows a refusal of a field under it, and no banner', (tester) async {
    await pump(
      tester,
      _editing.copyWith(
        failure: () => _failure(
          400,
          'VALIDATION_FAILED',
          fields: const [
            FieldError(field: 'email', code: 'REQUIRED', message: 'x'),
          ],
        ),
      ),
    );
    expect(
      find.descendant(of: find.byKey(const Key('guardianForm.email')), matching: find.text('This field is required.')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('guardianForm.error')), findsNothing);
  });

  testWidgets('says any other refusal above Save, in its own words', (tester) async {
    await pump(tester, _editing.copyWith(failure: () => _failure(409, 'ALREADY_GUARDIAN')));
    expect(find.text('This person is already a guardian of this student.'), findsOneWidget);
    expect(find.byKey(const Key('guardianForm.reload')), findsNothing);
  });

  testWidgets('offers to read the guardian again after VERSION_CONFLICT', (tester) async {
    await pump(tester, _editing.copyWith(failure: () => _failure(409, 'VERSION_CONFLICT')));
    await tester.tap(find.byKey(const Key('guardianForm.reload')));
    verify(() => bloc.add(const GuardianFormStarted())).called(1);
  });

  group('saving', () {
    testWidgets('sends a save that leaves the login alone at once', (tester) async {
      await pump(tester, _editing);
      await save(tester);
      expect(find.byType(Dialog), findsNothing);
      verifySubmitted();
    });

    testWidgets('asks before the login email is changed', (tester) async {
      await pump(tester, _typed(_anil, email: 'anil@example.com'));
      await save(tester);
      expect(find.textContaining('From now on anil@example.com is their sign-in'), findsOneWidget);
      verifyNotSubmitted();
      await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Cancel')));
      await tester.pumpAndSettle();
      verifyNotSubmitted();

      await save(tester);
      await tester.tap(find.text('Change email'));
      await tester.pumpAndSettle();
      verifySubmitted();
    });

    testWidgets('asks before a login is taken away', (tester) async {
      // Only a guardian who is not the primary may be left without one.
      const ravi = Guardian(
        id: 'g5',
        firstName: 'Ravi',
        phone: Phone(countryCode: '91', number: '9876555555'),
        email: 'ravi@example.com',
        isPrimary: false,
        isEmergencyContact: false,
        version: 2,
      );
      await pump(tester, _typed(ravi, email: ''));
      await save(tester);
      expect(find.text('Remove their login?'), findsOneWidget);
      await tester.tap(find.text('Remove login'));
      await tester.pumpAndSettle();
      verifySubmitted();
    });

    testWidgets('asks nothing while the form still has a field to fill, and lets the bloc refuse it', (tester) async {
      await pump(tester, _typed(_anil, email: ''));
      await save(tester);
      expect(find.byType(Dialog), findsNothing);
      verifySubmitted();
    });

    testWidgets('cannot be pressed twice', (tester) async {
      await pump(tester, _editing.copyWith(saving: true));
      await tester.tap(find.byType(FilledButton));
      verifyNotSubmitted();
    });
  });

  group('when the guardian cannot be opened', () {
    testWidgets('a refusal says so, with nothing to try again', (tester) async {
      await pump(tester, GuardianFormFailed(_failure(403, 'FORBIDDEN')));
      expect(find.byKey(const Key('guardianForm.forbidden')), findsOneWidget);
    });

    testWidgets('a guardian who is gone says so', (tester) async {
      await pump(tester, GuardianFormFailed(_failure(404, 'NOT_FOUND')));
      expect(find.byKey(const Key('guardianForm.notFound')), findsOneWidget);
      expect(find.text('This guardian or student is no longer available.'), findsOneWidget);
    });

    testWidgets('any other failure offers to try again', (tester) async {
      await pump(tester, const GuardianFormFailed(ApiFailure.network()));
      await tester.tap(find.descendant(of: find.byType(StatePanel), matching: find.text('Try again')));
      verify(() => bloc.add(const GuardianFormStarted())).called(1);
    });
  });

  group('leaving the form', () {
    final arrow = ('the arrow in the top bar', (WidgetTester tester) => tester.tap(find.byTooltip('Back')));
    final back = ('the system back', (WidgetTester tester) => tester.binding.handlePopRoute());
    final cancel = ('Cancel', (WidgetTester tester) => tester.tap(find.text('Cancel')));
    final cases = <(String, GuardianFormState, List<(String, Future<void> Function(WidgetTester))>, bool)>[
      ('no save', _editing, [cancel, arrow, back], false),
      (
        'a form refused before it was sent',
        _editing.copyWith(failure: () => const ApiFailure.invalid([])),
        [cancel, arrow, back],
        false,
      ),
      (
        'a save that was sent and not confirmed',
        _editing.copyWith(outdated: true, failure: () => const ApiFailure.network()),
        [cancel, arrow, back],
        true,
      ),
      (
        'a reload that worked',
        GuardianFormReady(GuardianEntry.of(_anil), existing: _anil, outdated: true),
        [cancel, arrow, back],
        true,
      ),
      ('a guardian who is gone', GuardianFormFailed(_failure(404, 'NOT_FOUND')), [arrow, back], true),
      (
        'a reload that failed',
        const GuardianFormFailed(ApiFailure.network(), outdated: true),
        [arrow, back],
        true,
      ),
      ('a first read that failed', const GuardianFormFailed(ApiFailure.network()), [arrow, back], false),
    ];
    for (final (after, state, exits, reads) in cases) {
      for (final (name, exit) in exits) {
        testWidgets('$name after $after ${reads ? 'closes with true' : 'leaves the profile alone'}', (tester) async {
          when(() => bloc.state).thenReturn(state);
          final closedWith = await leaveForm(
            tester,
            () => BlocProvider<GuardianFormBloc>.value(value: bloc, child: const GuardianFormView()),
            () => exit(tester),
          );
          expect(closedWith ?? false, reads);
        });
      }
    }
  });

  testWidgets('says a new guardian was added', (tester) async {
    when(() => bloc.guardianId).thenReturn(null);
    whenListen(bloc, Stream<GuardianFormState>.value(const GuardianFormSaved('Lata Rao')), initialState: _adding);
    await leaveForm(
      tester,
      () => BlocProvider<GuardianFormBloc>.value(value: bloc, child: const GuardianFormView()),
      () async {},
    );
    expect(find.text('Lata Rao added'), findsOneWidget);
  });

  testWidgets('the page reads the guardian, saves, says so and closes with true', (tester) async {
    final students = MockStudentsRepository();
    when(() => students.student('p1')).thenAnswer((_) async => ashaRecord);
    when(() => students.updateGuardian(any(), any(), any())).thenAnswer((_) async {});
    getIt.registerSingleton<StudentsRepository>(students);
    addTearDown(getIt.reset);
    tester.view
      ..physicalSize = const Size(400, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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
          builder: (_, _) => const GuardianFormPage(args: GuardianFormArgs.edit('p1', 'g1')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      noPhotos(
        MaterialApp.router(
          theme: AppTheme.light(),
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await save(tester);
    verify(() => students.updateGuardian('g1', 1, any<GuardianDraft>())).called(1);
    expect(find.text('Anil Rao saved'), findsOneWidget);
    expect(closedWith, isTrue);
  });

  // Last in the file: loadAppFont keeps the real font for every test after it.
  testWidgets('is readable at a large text scale, with a refusal shown', (tester) async {
    await loadAppFont();
    await pump(
      tester,
      _editing.copyWith(failure: () => _failure(409, 'VERSION_CONFLICT')),
      textScale: 2,
      size: const Size(320, 4000),
    );
    expect(tester.takeException(), isNull);
    expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
  });
}
