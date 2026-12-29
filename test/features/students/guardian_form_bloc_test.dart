import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/model/phone.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/students/data/student_models.dart';
import 'package:bravynix_school_erp/features/students/domain/student_draft.dart';
import 'package:bravynix_school_erp/features/students/domain/student_profile.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/guardian_entry.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/guardian_form_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';
import '../../helpers/students.dart';

/// Anil, the primary of [ashaRecord], with an email, and Mini, the second guardian, with neither email nor relation.
final Guardian _anil = ashaRecord.guardians.first;
final Guardian _mini = ashaRecord.guardians.last;

const _typed = GuardianTexts(firstName: ' Meena ', countryCode: '+91', number: '98450 99999');

const _meena = GuardianDraft(
  firstName: 'Meena',
  relation: GuardianRelation.mother,
  phone: Phone(countryCode: '91', number: '9845099999'),
  isPrimary: false,
  isEmergencyContact: false,
);

ApiFailure _failure(int status, String code) => ApiFailure(statusCode: status, code: code, message: 'x');

void main() {
  late MockStudentsRepository students;

  setUpAll(() => registerFallbackValue(_meena));
  setUp(() {
    students = MockStudentsRepository();
    when(() => students.student('p1')).thenAnswer((_) async => ashaRecord);
    when(() => students.addGuardian(any(), any())).thenAnswer((_) async {});
    when(() => students.updateGuardian(any(), any(), any())).thenAnswer((_) async {});
  });

  Future<GuardianFormBloc> opened([String? guardianId]) async {
    final bloc = GuardianFormBloc(students, studentId: 'p1', guardianId: guardianId)..add(const GuardianFormStarted());
    await bloc.stream.firstWhere((state) => state is! GuardianFormLoading);
    addTearDown(bloc.close);
    return bloc;
  }

  GuardianFormReady ready(GuardianFormBloc bloc) => bloc.state as GuardianFormReady;

  /// Adds [events] and waits for them to be handled.
  Future<void> send(GuardianFormBloc bloc, List<GuardianFormEvent> events) async {
    events.forEach(bloc.add);
    await Future<void>.delayed(Duration.zero);
  }

  group('adding', () {
    test('opens with an empty guardian who is not the primary, and reads nothing', () async {
      final bloc = await opened();
      expect(ready(bloc).entry, const GuardianEntry.blank(0));
      expect(ready(bloc).entry.texts.countryCode, '91');
      expect(ready(bloc).existing, isNull);
      verifyZeroInteractions(students);
    });

    test('sends what was typed and chosen, trimmed, and says whom it saved', () async {
      final bloc = await opened();
      await send(bloc, [
        const GuardianFormEdited(_typed),
        const GuardianFormRelationChosen(GuardianRelation.mother),
        const GuardianFormSubmitted(),
      ]);
      verify(() => students.addGuardian('p1', _meena)).called(1);
      expect(bloc.state, const GuardianFormSaved('Meena'));
    });

    test(
      'asks for the name, the relation and the mobile number, and for no email, without asking the server',
      () async {
        final bloc = await opened();
        await send(bloc, [const GuardianFormSubmitted()]);
        expect(ready(bloc).failure!.fieldErrors.map((error) => error.field), [
          'firstName',
          'relation',
          'phone.number',
        ]);
        verifyZeroInteractions(students);
      },
    );

    test('asks a new primary for the email, and sends the guardian once it is given', () async {
      final bloc = await opened();
      await send(bloc, [
        const GuardianFormEdited(_typed),
        const GuardianFormRelationChosen(GuardianRelation.mother),
        const GuardianFormPrimaryChosen(isPrimary: true),
        const GuardianFormSubmitted(),
      ]);
      expect(ready(bloc).failure!.fieldErrors.map((error) => [error.field, error.code]), [
        ['email', 'REQUIRED'],
      ]);
      verifyZeroInteractions(students);

      await send(bloc, [
        const GuardianFormEdited(
          GuardianTexts(firstName: 'Meena', countryCode: '91', number: '9845099999', email: ' meena@example.com '),
        ),
        const GuardianFormEmergencyChosen(isEmergencyContact: true),
        const GuardianFormSubmitted(),
      ]);
      final sent = verify(() => students.addGuardian('p1', captureAny())).captured.single as GuardianDraft;
      expect([sent.email, sent.isPrimary, sent.isEmergencyContact], ['meena@example.com', true, true]);
    });

    test('keeps what was typed and says why a save was refused, and can save again', () async {
      final refusal = _failure(409, 'ALREADY_GUARDIAN');
      when(() => students.addGuardian(any(), any())).thenThrow(refusal);
      final bloc = await opened();
      await send(bloc, [
        const GuardianFormEdited(_typed),
        const GuardianFormRelationChosen(GuardianRelation.mother),
        const GuardianFormSubmitted(),
      ]);
      expect([ready(bloc).saving, ready(bloc).failure, ready(bloc).entry.texts], [false, refusal, _typed]);
      await send(bloc, [const GuardianFormSubmitted()]);
      verify(() => students.addGuardian(any(), any())).called(2);
    });

    for (final (name, refusal) in [
      ('a lost answer', const ApiFailure.network()),
      ('a server error', _failure(500, 'INTERNAL_ERROR')),
      ('a guardian someone else added', _failure(409, 'ALREADY_GUARDIAN')),
    ]) {
      test('knows the profile may be old after $name', () async {
        when(() => students.addGuardian(any(), any())).thenThrow(refusal);
        final bloc = await opened();
        await send(bloc, [
          const GuardianFormEdited(_typed),
          const GuardianFormRelationChosen(GuardianRelation.mother),
          const GuardianFormSubmitted(),
        ]);
        expect([ready(bloc).failure, ready(bloc).stale], [refusal, true]);
      });
    }

    test('a form refused before it is sent leaves the profile as it is', () async {
      final bloc = await opened();
      await send(bloc, [const GuardianFormSubmitted()]);
      expect([ready(bloc).failure!.code, ready(bloc).stale], [ApiFailure.validationFailed, false]);
      verifyNever(() => students.addGuardian(any(), any()));
    });

    test('does not save a second time while a save is out', () async {
      final answer = Completer<void>();
      when(() => students.addGuardian(any(), any())).thenAnswer((_) => answer.future);
      final bloc = await opened();
      expect(bloc.state.stale, isFalse);
      await send(bloc, [
        const GuardianFormEdited(_typed),
        const GuardianFormRelationChosen(GuardianRelation.mother),
        const GuardianFormSubmitted(),
        const GuardianFormSubmitted(),
      ]);
      // Already: the form can be left before the answer comes, and the save can still go through.
      expect([ready(bloc).saving, ready(bloc).stale], [true, true]);
      answer.complete();
      await Future<void>.delayed(Duration.zero);
      verify(() => students.addGuardian(any(), any())).called(1);
    });
  });

  group('editing', () {
    test('opens with the guardian as read now', () async {
      final bloc = await opened('g1');
      expect(ready(bloc).existing, _anil);
      expect(ready(bloc).entry, GuardianEntry.of(_anil));
      expect(ready(bloc).entry.texts.email, 'anil.rao@example.com');
      expect([ready(bloc).entry.isPrimary, ready(bloc).entry.isEmergencyContact], [true, true]);
      expect(ready(bloc).outdated, isFalse);
    });

    blocTest<GuardianFormBloc, GuardianFormState>(
      'fails as not found for a guardian who is gone',
      build: () => GuardianFormBloc(students, studentId: 'p1', guardianId: 'gone'),
      act: (bloc) => bloc.add(const GuardianFormStarted()),
      expect: () => [
        const GuardianFormLoading(),
        isA<GuardianFormFailed>().having((state) => state.failure.code, 'code', 'NOT_FOUND'),
      ],
    );

    blocTest<GuardianFormBloc, GuardianFormState>(
      'fails as not found for a student deactivated meanwhile',
      setUp: () => when(() => students.student('p2')).thenAnswer((_) async => balaRecord),
      build: () => GuardianFormBloc(students, studentId: 'p2', guardianId: 'g3'),
      act: (bloc) => bloc.add(const GuardianFormStarted()),
      expect: () => [
        const GuardianFormLoading(),
        isA<GuardianFormFailed>().having((state) => state.failure.code, 'code', 'NOT_FOUND'),
      ],
    );

    blocTest<GuardianFormBloc, GuardianFormState>(
      'fails when the student cannot be read',
      setUp: () => when(() => students.student('p1')).thenThrow(const ApiFailure.network()),
      build: () => GuardianFormBloc(students, studentId: 'p1', guardianId: 'g1'),
      act: (bloc) => bloc.add(const GuardianFormStarted()),
      expect: () => [const GuardianFormLoading(), const GuardianFormFailed(ApiFailure.network())],
    );

    test('saved unchanged, sends every field as read, and does not add a guardian', () async {
      final bloc = await opened('g1');
      await send(bloc, [const GuardianFormSubmitted()]);
      const asRead = GuardianDraft(
        firstName: 'Anil',
        lastName: 'Rao',
        relation: GuardianRelation.father,
        phone: Phone(countryCode: '91', number: '9876511111'),
        alternatePhone: '9876522222',
        email: 'anil.rao@example.com',
        occupation: 'Engineer',
        isPrimary: true,
        isEmergencyContact: true,
      );
      verify(() => students.updateGuardian('g1', 1, asRead)).called(1);
      verifyNever(() => students.addGuardian(any(), any()));
      expect(bloc.state, const GuardianFormSaved('Anil Rao'));
    });

    test('saves with the version that was read', () async {
      final record = StudentModels.record({
        ...studentJson(),
        'guardians': [
          {
            'id': 'g1',
            'firstName': 'Anil',
            'relation': 1,
            'phone': {'countryCode': '91', 'number': '9876511111'},
            'email': 'anil.rao@example.com',
            'isPrimary': true,
            'isEmergencyContact': false,
            'version': 7,
          },
        ],
      });
      when(() => students.student('p1')).thenAnswer((_) async => record);
      final bloc = await opened('g1');
      await send(bloc, [const GuardianFormSubmitted()]);
      verify(() => students.updateGuardian('g1', 7, any())).called(1);
    });

    test('keeps what is typed while a save is out, and drops the old refusal when saved again', () async {
      final answer = Completer<void>();
      when(() => students.updateGuardian(any(), any(), any())).thenAnswer((_) => answer.future);
      final bloc = await opened('g1');
      const later = GuardianTexts(firstName: 'Anil', countryCode: '91', number: '9876511111', email: 'a@example.com');
      await send(bloc, [const GuardianFormSubmitted(), const GuardianFormEdited(later)]);
      answer.completeError(_failure(409, 'ALREADY_GUARDIAN'));
      await Future<void>.delayed(Duration.zero);
      expect(
        [ready(bloc).saving, ready(bloc).failure!.code, ready(bloc).entry.texts],
        [
          false,
          'ALREADY_GUARDIAN',
          later,
        ],
      );

      final second = Completer<void>();
      when(() => students.updateGuardian(any(), any(), any())).thenAnswer((_) => second.future);
      await send(bloc, [const GuardianFormSubmitted()]);
      expect([ready(bloc).saving, ready(bloc).failure], [true, null]);
      second.complete();
    });

    test('keeps the primary from being saved without an email', () async {
      final bloc = await opened('g1');
      await send(bloc, [
        const GuardianFormEdited(GuardianTexts(firstName: 'Anil', countryCode: '91', number: '9876511111')),
        const GuardianFormSubmitted(),
      ]);
      expect(ready(bloc).failure!.fieldError('email')!.code, 'REQUIRED');
      verifyNever(() => students.updateGuardian(any(), any(), any()));
    });

    test('asks a guardian without an email for none, until they are made the primary', () async {
      final bloc = await opened('g2');
      await send(bloc, [const GuardianFormRelationChosen(GuardianRelation.mother)]);
      expect(ready(bloc).problems, isNull);
      await send(bloc, [const GuardianFormPrimaryChosen(isPrimary: true)]);
      expect(ready(bloc).problems!.fieldErrors.map((error) => error.field), ['email']);
    });

    test('tells a save that changes the login, or takes it away, from one that does not', () async {
      final bloc = await opened('g1');
      GuardianTexts email(String typed) =>
          GuardianTexts(firstName: 'Anil', countryCode: '91', number: '9876511111', email: typed);
      expect(ready(bloc).changesLogin, isFalse);
      await send(bloc, [GuardianFormEdited(email(' Anil.Rao@Example.com '))]);
      expect(ready(bloc).changesLogin, isFalse);
      await send(bloc, [GuardianFormEdited(email('anil@example.com'))]);
      expect(ready(bloc).changesLogin, isTrue);
      await send(bloc, [GuardianFormEdited(email(''))]);
      expect(ready(bloc).changesLogin, isTrue);
    });

    test('gives a first login without calling it a change', () async {
      expect(_mini.email, isNull);
      final bloc = await opened('g2');
      await send(bloc, [
        const GuardianFormEdited(
          GuardianTexts(firstName: 'Mini', countryCode: '91', number: '9876533333', email: 'mini@example.com'),
        ),
      ]);
      expect(ready(bloc).changesLogin, isFalse);
    });

    test('reads the guardian again after VERSION_CONFLICT, and remembers that the profile is old', () async {
      when(() => students.updateGuardian(any(), any(), any())).thenThrow(_failure(409, 'VERSION_CONFLICT'));
      final bloc = await opened('g1');
      await send(bloc, [const GuardianFormSubmitted()]);
      expect(ready(bloc).failure!.code, 'VERSION_CONFLICT');
      await send(bloc, [const GuardianFormStarted()]);
      expect([ready(bloc).outdated, ready(bloc).failure], [true, null]);
      verify(() => students.student('p1')).called(2);
    });

    test('knows the profile may be old after a save that got no answer', () async {
      when(() => students.updateGuardian(any(), any(), any())).thenThrow(const ApiFailure.network());
      final bloc = await opened('g1');
      await send(bloc, [const GuardianFormSubmitted()]);
      expect(ready(bloc).stale, isTrue);
    });

    test('keeps that knowledge through a later refusal of another kind', () async {
      when(() => students.updateGuardian(any(), any(), any())).thenThrow(_failure(409, 'VERSION_CONFLICT'));
      final bloc = await opened('g1');
      await send(bloc, [const GuardianFormSubmitted()]);
      when(() => students.updateGuardian(any(), any(), any())).thenThrow(_failure(409, 'ALREADY_GUARDIAN'));
      await send(bloc, [const GuardianFormSubmitted()]);
      expect([ready(bloc).failure!.code, ready(bloc).stale], ['ALREADY_GUARDIAN', true]);
    });

    test('keeps that knowledge while the guardian read again is typed into', () async {
      when(() => students.updateGuardian(any(), any(), any())).thenThrow(_failure(409, 'VERSION_CONFLICT'));
      final bloc = await opened('g1');
      await send(bloc, [const GuardianFormSubmitted()]);
      await send(bloc, [const GuardianFormStarted()]);
      await send(bloc, [const GuardianFormEdited(_typed)]);
      expect([ready(bloc).entry.texts, ready(bloc).stale], [_typed, true]);
    });

    test('still knows the profile is old when that read fails, and after Try again works', () async {
      final bloc = await opened('g1');
      when(() => students.student('p1')).thenThrow(const ApiFailure.network());
      final states = <GuardianFormState>[];
      final watching = bloc.stream.listen(states.add);
      addTearDown(watching.cancel);
      await send(bloc, [const GuardianFormStarted()]);
      expect(bloc.state, isA<GuardianFormFailed>());
      when(() => students.student('p1')).thenAnswer((_) async => ashaRecord);
      await send(bloc, [const GuardianFormStarted()]);
      expect(bloc.state, isA<GuardianFormReady>());
      expect(states.map((state) => state.stale), [true, true, true, true]);
    });
  });
}
