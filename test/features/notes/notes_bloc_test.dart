import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/notes/domain/note.dart';
import 'package:bravynix_school_erp/features/notes/presentation/bloc/note_bloc.dart';
import 'package:bravynix_school_erp/features/notes/presentation/bloc/note_form_bloc.dart';
import 'package:bravynix_school_erp/features/notes/presentation/bloc/notes_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';
import '../../helpers/notes.dart';

void main() {
  late MockNotesRepository repository;
  final first = note();
  const refused = ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x');

  setUp(() => repository = MockNotesRepository());

  group('NotesBloc', () {
    blocTest<NotesBloc, NotesState>(
      'reads the notes',
      build: () {
        when(() => repository.notes()).thenAnswer((_) async => [first]);
        return NotesBloc(repository);
      },
      act: (bloc) => bloc.add(const NotesRequested()),
      expect: () => [
        const NotesLoading(),
        NotesLoaded([first]),
      ],
    );

    blocTest<NotesBloc, NotesState>(
      'says why they could not be read',
      build: () {
        when(() => repository.notes()).thenThrow(const ApiFailure.network());
        return NotesBloc(repository);
      },
      act: (bloc) => bloc.add(const NotesRequested()),
      expect: () => [const NotesLoading(), const NotesFailed(ApiFailure.network())],
    );

    blocTest<NotesBloc, NotesState>(
      'keeps the notes shown while they are read again, and drops the answer of an older read',
      build: () {
        final answers = [
          Future<List<Note>>.delayed(const Duration(milliseconds: 30), () => [first]),
          Future<List<Note>>.value([first, note(id: 'n2')]),
        ];
        when(() => repository.notes()).thenAnswer((_) => answers.removeAt(0));
        return NotesBloc(repository);
      },
      seed: () => NotesLoaded([first]),
      act: (bloc) => bloc
        ..add(const NotesRequested())
        ..add(const NotesRequested()),
      wait: const Duration(milliseconds: 80),
      expect: () => [
        NotesLoaded([first, note(id: 'n2')]),
      ],
    );
  });

  group('NoteBloc', () {
    blocTest<NoteBloc, NoteState>(
      'pins an unpinned note and shows it as the server answers',
      build: () {
        when(() => repository.pin('n1', pinned: true)).thenAnswer((_) async => note(isPinned: true));
        return NoteBloc(repository, first);
      },
      act: (bloc) => bloc.add(const NotePinToggled()),
      expect: () => [NoteShown(first, busy: true), NoteShown(note(isPinned: true))],
    );

    blocTest<NoteBloc, NoteState>(
      'unpins a pinned note',
      build: () {
        when(() => repository.pin('n1', pinned: false)).thenAnswer((_) async => first);
        return NoteBloc(repository, note(isPinned: true));
      },
      act: (bloc) => bloc.add(const NotePinToggled()),
      expect: () => [NoteShown(note(isPinned: true), busy: true), NoteShown(first)],
    );

    blocTest<NoteBloc, NoteState>(
      'a refused pin leaves the note as it was and says why',
      build: () {
        when(() => repository.pin(any(), pinned: any(named: 'pinned'))).thenThrow(const ApiFailure.network());
        return NoteBloc(repository, first);
      },
      act: (bloc) => bloc.add(const NotePinToggled()),
      expect: () => [NoteShown(first, busy: true), NoteShown(first, failure: const ApiFailure.network())],
    );

    blocTest<NoteBloc, NoteState>(
      'shows the note as the form saved it',
      build: () => NoteBloc(repository, first),
      act: (bloc) => bloc.add(NoteReplaced(note(title: 'New title'))),
      expect: () => [NoteShown(note(title: 'New title'))],
    );

    blocTest<NoteBloc, NoteState>(
      'deletes the note',
      build: () {
        when(() => repository.delete('n1')).thenAnswer((_) async {});
        return NoteBloc(repository, first);
      },
      act: (bloc) => bloc.add(const NoteDeleteConfirmed()),
      expect: () => [NoteShown(first, busy: true), const NoteDeleted()],
    );

    blocTest<NoteBloc, NoteState>(
      'a note that is already gone counts as deleted',
      build: () {
        when(() => repository.delete('n1')).thenThrow(refused);
        return NoteBloc(repository, first);
      },
      act: (bloc) => bloc.add(const NoteDeleteConfirmed()),
      expect: () => [NoteShown(first, busy: true), const NoteDeleted()],
    );

    blocTest<NoteBloc, NoteState>(
      'a refused delete keeps the note and says why',
      build: () {
        when(() => repository.delete('n1')).thenThrow(const ApiFailure.network());
        return NoteBloc(repository, first);
      },
      act: (bloc) => bloc.add(const NoteDeleteConfirmed()),
      expect: () => [NoteShown(first, busy: true), NoteShown(first, failure: const ApiFailure.network())],
    );

    blocTest<NoteBloc, NoteState>(
      'ignores a second change while one is on its way',
      build: () => NoteBloc(repository, first),
      seed: () => NoteShown(first, busy: true),
      act: (bloc) => bloc
        ..add(const NotePinToggled())
        ..add(const NoteDeleteConfirmed()),
      expect: () => <NoteState>[],
    );
  });

  group('NoteFormBloc', () {
    blocTest<NoteFormBloc, NoteFormState>(
      'adds a note',
      build: () {
        when(() => repository.create(content: 'text', title: 'T')).thenAnswer((_) async => first);
        return NoteFormBloc(repository);
      },
      act: (bloc) => bloc.add(const NoteFormSubmitted(title: 'T', content: 'text')),
      expect: () => [const NoteFormEditing(saving: true), NoteFormSaved(first)],
    );

    blocTest<NoteFormBloc, NoteFormState>(
      'changes the note it was opened on',
      build: () {
        when(() => repository.change('n1', content: 'text', title: '')).thenAnswer((_) async => first);
        return NoteFormBloc(repository, existing: first);
      },
      act: (bloc) => bloc.add(const NoteFormSubmitted(title: '', content: 'text')),
      expect: () => [const NoteFormEditing(saving: true), NoteFormSaved(first)],
    );

    blocTest<NoteFormBloc, NoteFormState>(
      'a note with no text is refused before anything is sent',
      build: () => NoteFormBloc(repository),
      act: (bloc) => bloc.add(const NoteFormSubmitted(title: 'T', content: '   ')),
      expect: () => [
        isA<NoteFormEditing>().having((state) => state.failure?.fieldError('content'), 'content', isNotNull),
      ],
      verify: (_) => verifyNever(() => repository.create(content: any(named: 'content'))),
    );

    blocTest<NoteFormBloc, NoteFormState>(
      'a refused save keeps the form open and says why',
      build: () {
        when(
          () => repository.create(
            content: any(named: 'content'),
            title: any(named: 'title'),
          ),
        ).thenThrow(refused);
        return NoteFormBloc(repository);
      },
      act: (bloc) => bloc.add(const NoteFormSubmitted(title: 'T', content: 'x')),
      expect: () => [const NoteFormEditing(saving: true), const NoteFormEditing(failure: refused)],
    );
  });
}
