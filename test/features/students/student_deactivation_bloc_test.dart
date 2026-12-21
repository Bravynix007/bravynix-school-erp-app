import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/students/domain/student.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/student_deactivation_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

void main() {
  late MockStudentsRepository students;
  setUpAll(() => registerFallbackValue(LeavingReason.left));
  setUp(() => students = MockStudentsRepository());

  StudentDeactivationBloc build() => StudentDeactivationBloc(students, 'p1');

  test('starts idle', () => expect(build().state, const StudentDeactivationIdle()));

  blocTest<StudentDeactivationBloc, StudentDeactivationState>(
    'deactivates the student by ID with the reason, then is done',
    setUp: () => when(() => students.deactivate('p1', LeavingReason.mistake)).thenAnswer((_) async {}),
    build: build,
    act: (bloc) => bloc.add(const StudentDeactivationConfirmed(LeavingReason.mistake)),
    expect: () => [const StudentDeactivationWorking(), const StudentDeactivationDone()],
    verify: (_) => verify(() => students.deactivate('p1', LeavingReason.mistake)).called(1),
  );

  blocTest<StudentDeactivationBloc, StudentDeactivationState>(
    'says why it was refused, and can be asked again',
    setUp: () => when(() => students.deactivate(any(), any())).thenThrow(const ApiFailure.network()),
    build: build,
    act: (bloc) async {
      bloc.add(const StudentDeactivationConfirmed(LeavingReason.left));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const StudentDeactivationConfirmed(LeavingReason.left));
    },
    expect: () => [
      const StudentDeactivationWorking(),
      const StudentDeactivationRefused(ApiFailure.network()),
      const StudentDeactivationWorking(),
      const StudentDeactivationRefused(ApiFailure.network()),
    ],
  );

  blocTest<StudentDeactivationBloc, StudentDeactivationState>(
    'a student deactivated meanwhile is a refusal the screen tells apart by its code',
    setUp: () => when(() => students.deactivate(any(), any())).thenThrow(
      const ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x'),
    ),
    build: build,
    act: (bloc) => bloc.add(const StudentDeactivationConfirmed(LeavingReason.other)),
    expect: () => [
      const StudentDeactivationWorking(),
      const StudentDeactivationRefused(ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x')),
    ],
  );

  test('a second confirmation while the first is on its way is ignored', () async {
    final answer = Completer<void>();
    when(() => students.deactivate(any(), any())).thenAnswer((_) => answer.future);
    final bloc = build()
      ..add(const StudentDeactivationConfirmed(LeavingReason.left))
      ..add(const StudentDeactivationConfirmed(LeavingReason.mistake));
    await Future<void>.delayed(Duration.zero);
    answer.complete();
    await bloc.stream.firstWhere((state) => state is StudentDeactivationDone);
    verify(() => students.deactivate('p1', LeavingReason.left)).called(1);
    verifyNever(() => students.deactivate('p1', LeavingReason.mistake));
    await bloc.close();
  });
}
