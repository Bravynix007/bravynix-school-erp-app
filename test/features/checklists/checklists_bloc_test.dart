import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/checklists/domain/checklist.dart';
import 'package:bravynix_school_erp/features/checklists/presentation/bloc/checklist_bloc.dart';
import 'package:bravynix_school_erp/features/checklists/presentation/bloc/checklist_form_bloc.dart';
import 'package:bravynix_school_erp/features/checklists/presentation/bloc/checklists_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/checklists.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockChecklistsRepository repository;
  final card = checklist(card: true);
  final full = checklist();
  const gone = ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x');

  setUp(() => repository = MockChecklistsRepository());

  group('ChecklistsBloc', () {
    blocTest<ChecklistsBloc, ChecklistsState>(
      'reads the cards',
      build: () {
        when(() => repository.checklists()).thenAnswer((_) async => [card]);
        return ChecklistsBloc(repository);
      },
      act: (bloc) => bloc.add(const ChecklistsRequested()),
      expect: () => [
        const ChecklistsLoading(),
        ChecklistsLoaded([card]),
      ],
    );

    blocTest<ChecklistsBloc, ChecklistsState>(
      'says why they could not be read',
      build: () {
        when(() => repository.checklists()).thenThrow(const ApiFailure.network());
        return ChecklistsBloc(repository);
      },
      act: (bloc) => bloc.add(const ChecklistsRequested()),
      expect: () => [const ChecklistsLoading(), const ChecklistsFailed(ApiFailure.network())],
    );

    blocTest<ChecklistsBloc, ChecklistsState>(
      'keeps the cards shown while they are read again, and drops the answer of an older read',
      build: () {
        final answers = [
          Future<List<Checklist>>.delayed(const Duration(milliseconds: 30), () => [card]),
          Future<List<Checklist>>.value([card, checklist(id: 'c2', card: true)]),
        ];
        when(() => repository.checklists()).thenAnswer((_) => answers.removeAt(0));
        return ChecklistsBloc(repository);
      },
      seed: () => ChecklistsLoaded([card]),
      act: (bloc) => bloc
        ..add(const ChecklistsRequested())
        ..add(const ChecklistsRequested()),
      wait: const Duration(milliseconds: 80),
      expect: () => [
        ChecklistsLoaded([card, checklist(id: 'c2', card: true)]),
      ],
    );
  });

  group('ChecklistBloc', () {
    ChecklistBloc build() => ChecklistBloc(repository, 'c1');

    blocTest<ChecklistBloc, ChecklistState>(
      'reads the checklist with its points',
      build: () {
        when(() => repository.checklist('c1')).thenAnswer((_) async => full);
        return build();
      },
      act: (bloc) => bloc.add(const ChecklistRequested()),
      expect: () => [const ChecklistLoading(), ChecklistShown(full)],
    );

    blocTest<ChecklistBloc, ChecklistState>(
      'says why it could not be read',
      build: () {
        when(() => repository.checklist('c1')).thenThrow(gone);
        return build();
      },
      act: (bloc) => bloc.add(const ChecklistRequested()),
      expect: () => [const ChecklistLoading(), const ChecklistFailed(gone)],
    );

    blocTest<ChecklistBloc, ChecklistState>(
      'ticks a point and shows the checklist as the answer has it',
      build: () {
        when(() => repository.setDone('c1', 'p1', done: true)).thenAnswer(
          (_) async => checklist(
            items: [
              point(isDone: true),
              point(id: 'p2', position: 2, isDone: true),
            ],
          ),
        );
        return build();
      },
      seed: () => ChecklistShown(full),
      act: (bloc) => bloc.add(const ChecklistItemToggled('p1', done: true)),
      expect: () => [
        ChecklistShown(full, busy: true),
        ChecklistShown(
          checklist(
            items: [
              point(isDone: true),
              point(id: 'p2', position: 2, isDone: true),
            ],
          ),
        ),
      ],
    );

    blocTest<ChecklistBloc, ChecklistState>(
      'keeps the checklist and says why a change was refused',
      build: () {
        when(() => repository.addItem('c1', 'Call')).thenThrow(const ApiFailure.network());
        return build();
      },
      seed: () => ChecklistShown(full),
      act: (bloc) => bloc.add(const ChecklistItemAdded('Call')),
      expect: () => [
        ChecklistShown(full, busy: true),
        ChecklistShown(full, failure: const ApiFailure.network()),
      ],
    );

    blocTest<ChecklistBloc, ChecklistState>(
      'removes a point, renames and marks all done, each with the answer',
      build: () {
        when(() => repository.removeItem('c1', 'p1')).thenAnswer((_) async => full);
        when(() => repository.rename('c1', 'New')).thenAnswer((_) async => full);
        when(() => repository.markAllDone('c1')).thenAnswer((_) async => full);
        return build();
      },
      seed: () => ChecklistShown(full),
      act: (bloc) async {
        bloc.add(const ChecklistItemRemoved('p1'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ChecklistRenamed('New'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ChecklistAllMarkedDone());
      },
      verify: (_) {
        verify(() => repository.removeItem('c1', 'p1')).called(1);
        verify(() => repository.rename('c1', 'New')).called(1);
        verify(() => repository.markAllDone('c1')).called(1);
      },
    );

    blocTest<ChecklistBloc, ChecklistState>(
      'does nothing while a change is on its way',
      build: build,
      seed: () => ChecklistShown(full, busy: true),
      act: (bloc) => bloc.add(const ChecklistAllMarkedDone()),
      expect: () => <ChecklistState>[],
      verify: (_) => verifyNever(() => repository.markAllDone(any())),
    );

    blocTest<ChecklistBloc, ChecklistState>(
      'deletes the checklist',
      build: () {
        when(() => repository.delete('c1')).thenAnswer((_) async {});
        return build();
      },
      seed: () => ChecklistShown(full),
      act: (bloc) => bloc.add(const ChecklistDeleteConfirmed()),
      expect: () => [ChecklistShown(full, busy: true), const ChecklistDeleted()],
    );

    blocTest<ChecklistBloc, ChecklistState>(
      'counts a checklist that is already gone as deleted',
      build: () {
        when(() => repository.delete('c1')).thenThrow(gone);
        return build();
      },
      seed: () => ChecklistShown(full),
      act: (bloc) => bloc.add(const ChecklistDeleteConfirmed()),
      expect: () => [ChecklistShown(full, busy: true), const ChecklistDeleted()],
    );

    blocTest<ChecklistBloc, ChecklistState>(
      'keeps the checklist when its deletion fails for another reason',
      build: () {
        when(() => repository.delete('c1')).thenThrow(const ApiFailure.network());
        return build();
      },
      seed: () => ChecklistShown(full),
      act: (bloc) => bloc.add(const ChecklistDeleteConfirmed()),
      expect: () => [
        ChecklistShown(full, busy: true),
        ChecklistShown(full, failure: const ApiFailure.network()),
      ],
    );
  });

  group('ChecklistFormBloc', () {
    blocTest<ChecklistFormBloc, ChecklistFormState>(
      'saves the title with the points that are not blank',
      build: () {
        when(() => repository.create(title: 'Sports day', items: ['A', 'B'])).thenAnswer((_) async => full);
        return ChecklistFormBloc(repository);
      },
      act: (bloc) => bloc.add(const ChecklistFormSubmitted(title: 'Sports day', items: ['A', '  ', 'B', ''])),
      expect: () => [const ChecklistFormEditing(saving: true), ChecklistFormSaved(full)],
    );

    blocTest<ChecklistFormBloc, ChecklistFormState>(
      'names a missing title and no points before sending anything',
      build: () => ChecklistFormBloc(repository),
      act: (bloc) => bloc.add(const ChecklistFormSubmitted(title: ' ', items: [' '])),
      verify: (bloc) {
        final failure = (bloc.state as ChecklistFormEditing).failure!;
        expect(failure.fieldError('title')?.code, FieldError.requiredCode);
        expect(failure.fieldError('items')?.code, 'TOO_FEW');
        verifyNever(
          () => repository.create(
            title: any(named: 'title'),
            items: any(named: 'items'),
          ),
        );
      },
    );

    blocTest<ChecklistFormBloc, ChecklistFormState>(
      'refuses more than a hundred points',
      build: () => ChecklistFormBloc(repository),
      act: (bloc) => bloc.add(
        ChecklistFormSubmitted(title: 'T', items: [for (var i = 0; i <= maxChecklistItems; i += 1) 'p$i']),
      ),
      verify: (bloc) {
        expect((bloc.state as ChecklistFormEditing).failure!.fieldError('items')?.code, 'TOO_MANY');
        verifyNever(
          () => repository.create(
            title: any(named: 'title'),
            items: any(named: 'items'),
          ),
        );
      },
    );

    blocTest<ChecklistFormBloc, ChecklistFormState>(
      'says why a save was refused and lets the person try again',
      build: () {
        when(
          () => repository.create(
            title: any(named: 'title'),
            items: any(named: 'items'),
          ),
        ).thenThrow(const ApiFailure.network());
        return ChecklistFormBloc(repository);
      },
      act: (bloc) => bloc.add(const ChecklistFormSubmitted(title: 'T', items: ['A'])),
      expect: () => [
        const ChecklistFormEditing(saving: true),
        const ChecklistFormEditing(failure: ApiFailure.network()),
      ],
    );
  });
}
