import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/guardian_removal_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

const _refusal = ApiFailure(statusCode: 422, code: 'LAST_GUARDIAN', message: 'x');

void main() {
  late MockStudentsRepository students;

  setUp(() {
    students = MockStudentsRepository();
    when(() => students.removeGuardian(any())).thenAnswer((_) async {});
  });

  blocTest<GuardianRemovalBloc, GuardianRemovalState>(
    'removes the guardian and says whom',
    build: () => GuardianRemovalBloc(students),
    act: (bloc) => bloc.add(const GuardianRemovalConfirmed('g2', 'Mini')),
    expect: () => [const GuardianRemovalWorking('g2'), const GuardianRemovalDone('Mini')],
    verify: (_) => verify(() => students.removeGuardian('g2')).called(1),
  );

  blocTest<GuardianRemovalBloc, GuardianRemovalState>(
    'says why a removal was refused',
    setUp: () => when(() => students.removeGuardian(any())).thenThrow(_refusal),
    build: () => GuardianRemovalBloc(students),
    act: (bloc) => bloc.add(const GuardianRemovalConfirmed('g2', 'Mini')),
    expect: () => [const GuardianRemovalWorking('g2'), const GuardianRemovalRefused(_refusal)],
  );

  test('removes one at a time', () async {
    final answer = Completer<void>();
    when(() => students.removeGuardian(any())).thenAnswer((_) => answer.future);
    final bloc = GuardianRemovalBloc(students)
      ..add(const GuardianRemovalConfirmed('g2', 'Mini'))
      ..add(const GuardianRemovalConfirmed('g4', 'Ravi'));
    await Future<void>.delayed(Duration.zero);
    answer.complete();
    await Future<void>.delayed(Duration.zero);
    verify(() => students.removeGuardian('g2')).called(1);
    verifyNever(() => students.removeGuardian('g4'));
    await bloc.close();
  });
}
