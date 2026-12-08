import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/router/app_router.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/features/notes/domain/note.dart';
import 'package:bravynix_school_erp/features/notes/presentation/bloc/note_bloc.dart';
import 'package:bravynix_school_erp/features/notes/presentation/bloc/note_form_bloc.dart';
import 'package:bravynix_school_erp/features/notes/presentation/bloc/notes_bloc.dart';
import 'package:bravynix_school_erp/features/notes/presentation/view/note_form_page.dart';
import 'package:bravynix_school_erp/features/notes/presentation/view/note_page.dart';
import 'package:bravynix_school_erp/features/notes/presentation/view/notes_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/notes.dart';
import '../../helpers/pump_app.dart';

class _MockNotesBloc extends MockBloc<NotesEvent, NotesState> implements NotesBloc;

class _MockNoteBloc extends MockBloc<NoteEvent, NoteState> implements NoteBloc;

class _MockFormBloc extends MockBloc<NoteFormEvent, NoteFormState> implements NoteFormBloc;

void main() {
  setUpAll(() {
    registerFallbackValue(const NotesRequested());
    registerFallbackValue(const NotePinToggled());
    registerFallbackValue(const NoteFormSubmitted(title: '', content: ''));
  });

  /// [home] on a router that has the locations the notes screens open, and the notes each opening carried.
  Future<List<Object?>> pumpRouter(WidgetTester tester, Widget home, {Object? formResult}) async {
    final opened = <Object?>[];
    tester.view
      ..physicalSize = const Size(400, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => home),
        GoRoute(
          path: AppRoutes.noteForm,
          builder: (context, state) {
            opened.add(state.extra);
            return TextButton(onPressed: () => context.pop(formResult), child: const Text('close form'));
          },
        ),
        GoRoute(
          path: AppRoutes.note,
          builder: (context, state) {
            opened.add(state.extra);
            return TextButton(onPressed: () => context.pop(true), child: const Text('close note'));
          },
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
    return opened;
  }

  group('NotesView', () {
    late _MockNotesBloc bloc;
    setUp(() => bloc = _MockNotesBloc());

    Widget home() => BlocProvider<NotesBloc>.value(value: bloc, child: const NotesView());

    testWidgets('lists the notes with their date, and marks the pinned one', (tester) async {
      when(() => bloc.state)
          .thenReturn(NotesLoaded([note(isPinned: true), note(id: 'n2', title: null, content: 'Buy chalk')]));
      await pumpRouter(tester, home());
      expect(find.text('Parent meeting'), findsOneWidget);
      expect(find.text('Buy chalk'), findsOneWidget);
      expect(find.text('02-12-2026 10:15'), findsNWidgets(2));
      expect(find.bySemanticsLabel(RegExp('Pinned')), findsOneWidget);
    });

    testWidgets('a tap on a note opens it, and the list is read again when it closes', (tester) async {
      when(() => bloc.state).thenReturn(NotesLoaded([note()]));
      final opened = await pumpRouter(tester, home());
      await tester.tap(find.byKey(const ValueKey('notes.item.n1')));
      await tester.pumpAndSettle();
      expect(opened.single, note());
      await tester.tap(find.text('close note'));
      await tester.pumpAndSettle();
      verify(() => bloc.add(const NotesRequested())).called(1);
    });

    testWidgets('Add note opens the form, and reads the list again once a note was saved', (tester) async {
      when(() => bloc.state).thenReturn(NotesLoaded([note()]));
      final opened = await pumpRouter(tester, home(), formResult: note(id: 'n3'));
      await tester.tap(find.byKey(const Key('notes.add')));
      await tester.pumpAndSettle();
      expect(opened.single, isNull);
      await tester.tap(find.text('close form'));
      await tester.pumpAndSettle();
      verify(() => bloc.add(const NotesRequested())).called(1);
    });

    testWidgets('a form backed out of leaves the list as it is', (tester) async {
      when(() => bloc.state).thenReturn(NotesLoaded([note()]));
      await pumpRouter(tester, home());
      await tester.tap(find.byKey(const Key('notes.add')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('close form'));
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('says that there are no notes, and that they are private', (tester) async {
      when(() => bloc.state).thenReturn(const NotesLoaded([]));
      await pumpRouter(tester, home());
      expect(find.text('No notes yet'), findsOneWidget);
      expect(find.text('Notes you write are private. No one else can read them.'), findsOneWidget);
    });

    testWidgets('offers Try again when the notes could not be read', (tester) async {
      when(() => bloc.state).thenReturn(const NotesFailed(ApiFailure.network()));
      await pumpRouter(tester, home());
      await tester.tap(find.text('Try again'));
      verify(() => bloc.add(const NotesRequested())).called(1);
    });

    testWidgets('shows a placeholder while it loads', (tester) async {
      when(() => bloc.state).thenReturn(const NotesLoading());
      await pumpRouter(tester, home());
      expect(find.bySemanticsLabel('Loading'), findsWidgets);
    });

    testWidgets('reads whole at a large text scale on a small phone', (tester) async {
      when(() => bloc.state).thenReturn(
        NotesLoaded([note(isPinned: true, content: 'Bring the progress cards and the signed forms to the hall. ' * 3)]),
      );
      await tester.pumpAppScaled(
        BlocProvider<NotesBloc>.value(value: bloc, child: const NotesView()),
        textScale: 2,
      );
      // The preview is three lines on purpose, and the note is read whole on its own screen; nothing else is cut.
      final cut = clippedParagraphs(tester, unbreakable: 320 - 4 * 16);
      expect(cut.where((text) => !text.endsWith('exceeds maxLines')), isEmpty);
      expect(cut, hasLength(1));
    });
  });

  group('NoteView', () {
    late _MockNoteBloc bloc;
    setUp(() => bloc = _MockNoteBloc());

    Widget home() => BlocProvider<NoteBloc>.value(value: bloc, child: const NoteView());

    testWidgets('reads the note in full, with its date', (tester) async {
      when(() => bloc.state).thenReturn(NoteShown(note()));
      await pumpRouter(tester, home());
      expect(find.byKey(const Key('note.title')), findsOneWidget);
      expect(find.text('Bring the progress cards.'), findsOneWidget);
      expect(find.text('Updated 02-12-2026 10:15'), findsOneWidget);
    });

    testWidgets('pins an unpinned note, and offers to unpin a pinned one', (tester) async {
      when(() => bloc.state).thenReturn(NoteShown(note()));
      await pumpRouter(tester, home());
      expect(find.byTooltip('Pin note'), findsOneWidget);
      await tester.tap(find.byKey(const Key('note.pin')));
      verify(() => bloc.add(const NotePinToggled())).called(1);
    });

    testWidgets('a pinned note offers Unpin', (tester) async {
      when(() => bloc.state).thenReturn(NoteShown(note(isPinned: true)));
      await pumpRouter(tester, home());
      expect(find.byTooltip('Unpin note'), findsOneWidget);
    });

    testWidgets('Edit opens the form on this note and shows it as the form saved it', (tester) async {
      when(() => bloc.state).thenReturn(NoteShown(note()));
      final saved = note(title: 'Changed');
      final opened = await pumpRouter(tester, home(), formResult: saved);
      await tester.tap(find.byKey(const Key('note.edit')));
      await tester.pumpAndSettle();
      expect(opened.single, note());
      await tester.tap(find.text('close form'));
      await tester.pumpAndSettle();
      verify(() => bloc.add(NoteReplaced(saved))).called(1);
    });

    testWidgets('Delete asks first, and deletes only once confirmed', (tester) async {
      when(() => bloc.state).thenReturn(NoteShown(note()));
      await pumpRouter(tester, home());
      await tester.tap(find.byKey(const Key('note.delete')));
      await tester.pumpAndSettle();
      expect(find.text('Delete this note?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(any()));
      await tester.tap(find.byKey(const Key('note.delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
      verify(() => bloc.add(const NoteDeleteConfirmed())).called(1);
    });

    testWidgets('the buttons wait while a change is on its way', (tester) async {
      when(() => bloc.state).thenReturn(NoteShown(note(), busy: true));
      await pumpRouter(tester, home());
      await tester.tap(find.byKey(const Key('note.pin')), warnIfMissed: false);
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('says why a change was refused', (tester) async {
      when(() => bloc.state).thenReturn(NoteShown(note(), failure: const ApiFailure.network()));
      await pumpRouter(tester, home());
      expect(find.byKey(const Key('note.failed')), findsOneWidget);
    });

    testWidgets('once deleted, says so and goes back', (tester) async {
      whenListen(bloc, Stream.value(const NoteDeleted()), initialState: NoteShown(note()));
      tester.view
        ..physicalSize = const Size(400, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // The note screen is opened from the list, so deleting returns to it.
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, _) => Scaffold(
              body: TextButton(onPressed: () => context.push('/n'), child: const Text('open')),
            ),
          ),
          GoRoute(path: '/n', builder: (_, _) => home()),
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
      expect(find.text('Note deleted'), findsOneWidget);
      expect(find.text('open'), findsOneWidget);
    });
  });

  group('NoteFormView', () {
    late _MockFormBloc bloc;
    setUp(() => bloc = _MockFormBloc());

    Future<void> pump(WidgetTester tester, NoteFormState state, {Note? existing, double textScale = 1}) {
      when(() => bloc.state).thenReturn(state);
      return tester.pumpAppScaled(
        BlocProvider<NoteFormBloc>.value(
          value: bloc,
          child: NoteFormView(note: existing),
        ),
        textScale: textScale,
        size: const Size(320, 900),
      );
    }

    testWidgets('a new note starts empty, and Save sends what was typed', (tester) async {
      await pump(tester, const NoteFormEditing());
      expect(find.text('New note'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('noteForm.title')), 'Trip');
      await tester.enterText(find.byKey(const Key('noteForm.content')), 'Book the bus');
      await tester.tap(find.text('Save'));
      verify(() => bloc.add(const NoteFormSubmitted(title: 'Trip', content: 'Book the bus'))).called(1);
    });

    testWidgets('a note being changed shows its title and text', (tester) async {
      await pump(tester, const NoteFormEditing(), existing: note());
      expect(find.text('Edit note'), findsOneWidget);
      expect(find.text('Parent meeting'), findsOneWidget);
      expect(find.text('Bring the progress cards.'), findsOneWidget);
    });

    testWidgets('the title and the text take no more than the server does', (tester) async {
      await pump(tester, const NoteFormEditing());
      await tester.enterText(find.byKey(const Key('noteForm.title')), 'a' * 300);
      await tester.enterText(find.byKey(const Key('noteForm.content')), 'b' * 10100);
      await tester.tap(find.text('Save'));
      final submitted = verify(() => bloc.add(captureAny())).captured.single as NoteFormSubmitted;
      expect(submitted.title.length, maxNoteTitle);
      expect(submitted.content.length, maxNoteContent);
    });

    testWidgets('names the text when it is missing, and says other refusals above the form', (tester) async {
      await pump(tester, const NoteFormEditing(failure: ApiFailure.invalid([FieldError.required('content')])));
      expect(find.text('This field is required.'), findsOneWidget);
      expect(find.byKey(const Key('noteForm.error')), findsNothing);
    });

    testWidgets('says that the note is gone', (tester) async {
      await pump(
        tester,
        const NoteFormEditing(
          failure: ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x'),
        ),
      );
      expect(find.byKey(const Key('noteForm.error')), findsOneWidget);
      expect(find.text('This note no longer exists.'), findsOneWidget);
    });

    testWidgets('Save cannot be pressed again while it saves', (tester) async {
      await pump(tester, const NoteFormEditing(saving: true));
      expect(find.text('Save'), findsNothing);
    });

    testWidgets('keeps every word readable at a large text scale', (tester) async {
      await pump(tester, const NoteFormEditing(), textScale: 2);
      expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
    });

    testWidgets('once saved, says so and closes with the note', (tester) async {
      whenListen(bloc, Stream.value(NoteFormSaved(note())), initialState: const NoteFormEditing());
      Note? closedWith;
      tester.view
        ..physicalSize = const Size(400, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, _) => Scaffold(
              body: TextButton(
                onPressed: () async => closedWith = await context.push<Note>('/f'),
                child: const Text('open'),
              ),
            ),
          ),
          GoRoute(
            path: '/f',
            builder: (_, _) => BlocProvider<NoteFormBloc>.value(value: bloc, child: const NoteFormView()),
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
      expect(find.text('Note saved'), findsOneWidget);
      expect(closedWith, note());
    });
  });

  test('a note opened any way but from the list goes back to the list', () {
    expect(noteRedirect(null), AppRoutes.notes);
    expect(noteRedirect(note()), isNull);
  });
}
