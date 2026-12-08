import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/features/checklists/domain/checklist.dart';
import 'package:bravynix_school_erp/features/checklists/presentation/bloc/checklist_bloc.dart';
import 'package:bravynix_school_erp/features/checklists/presentation/bloc/checklist_form_bloc.dart';
import 'package:bravynix_school_erp/features/checklists/presentation/bloc/checklists_bloc.dart';
import 'package:bravynix_school_erp/features/checklists/presentation/view/checklist_form_page.dart';
import 'package:bravynix_school_erp/features/checklists/presentation/view/checklist_page.dart';
import 'package:bravynix_school_erp/features/checklists/presentation/view/checklists_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/checklists.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/pump_app.dart';

class _MockChecklistsBloc extends MockBloc<ChecklistsEvent, ChecklistsState> implements ChecklistsBloc;

class _MockChecklistBloc extends MockBloc<ChecklistEvent, ChecklistState> implements ChecklistBloc;

class _MockFormBloc extends MockBloc<ChecklistFormEvent, ChecklistFormState> implements ChecklistFormBloc;

void main() {
  setUpAll(() {
    registerFallbackValue(const ChecklistsRequested());
    registerFallbackValue(const ChecklistRequested());
    registerFallbackValue(const ChecklistFormSubmitted(title: '', items: []));
  });

  /// [home] on a router that has the locations the screens open, and what each opening was given.
  Future<List<String>> pumpRouter(WidgetTester tester, Widget home, {Object? formResult}) async {
    final opened = <String>[];
    tester.view
      ..physicalSize = const Size(400, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => home),
        GoRoute(
          path: AppRoutes.checklistForm,
          builder: (context, _) {
            opened.add('form');
            return TextButton(onPressed: () => context.pop(formResult), child: const Text('close form'));
          },
        ),
        GoRoute(
          path: AppRoutes.checklistPattern,
          builder: (context, state) {
            opened.add(state.pathParameters['id']!);
            return TextButton(onPressed: () => context.pop(true), child: const Text('close checklist'));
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

  group('ChecklistsView', () {
    late _MockChecklistsBloc bloc;
    setUp(() => bloc = _MockChecklistsBloc());

    Widget home() => BlocProvider<ChecklistsBloc>.value(value: bloc, child: const ChecklistsView());

    final done = checklist(
      id: 'c2',
      title: 'Exam week',
      items: [point(isDone: true)],
      card: true,
    );

    testWidgets('lists the checklists with their progress and status in words', (tester) async {
      when(() => bloc.state).thenReturn(ChecklistsLoaded([checklist(card: true), done]));
      await pumpRouter(tester, home());
      expect(find.text('Sports day'), findsOneWidget);
      expect(find.text('1 of 2 done'), findsOneWidget);
      expect(find.text('In progress'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Sports day, 1 of 2 points done')), findsOneWidget);
    });

    testWidgets('a tap on a checklist opens it, and the list is read again when it closes', (tester) async {
      when(() => bloc.state).thenReturn(ChecklistsLoaded([checklist(card: true)]));
      final opened = await pumpRouter(tester, home());
      await tester.tap(find.byKey(const ValueKey('checklists.item.c1')));
      await tester.pumpAndSettle();
      expect(opened, ['c1']);
      await tester.tap(find.text('close checklist'));
      await tester.pumpAndSettle();
      verify(() => bloc.add(const ChecklistsRequested())).called(1);
    });

    testWidgets('Add checklist opens the form, and reads the list again once one was saved', (tester) async {
      when(() => bloc.state).thenReturn(ChecklistsLoaded([checklist(card: true)]));
      final opened = await pumpRouter(tester, home(), formResult: checklist(id: 'c3'));
      await tester.tap(find.byKey(const Key('checklists.add')));
      await tester.pumpAndSettle();
      expect(opened, ['form']);
      await tester.tap(find.text('close form'));
      await tester.pumpAndSettle();
      verify(() => bloc.add(const ChecklistsRequested())).called(1);
    });

    testWidgets('a form backed out of leaves the list as it is', (tester) async {
      when(() => bloc.state).thenReturn(ChecklistsLoaded([checklist(card: true)]));
      await pumpRouter(tester, home());
      await tester.tap(find.byKey(const Key('checklists.add')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('close form'));
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('says that there are none, and that they are private', (tester) async {
      when(() => bloc.state).thenReturn(const ChecklistsLoaded([]));
      await pumpRouter(tester, home());
      expect(find.text('No checklists yet'), findsOneWidget);
      expect(find.text('Checklists you make are private. No one else can read them.'), findsOneWidget);
    });

    testWidgets('offers Try again when they could not be read', (tester) async {
      when(() => bloc.state).thenReturn(const ChecklistsFailed(ApiFailure.network()));
      await pumpRouter(tester, home());
      await tester.tap(find.text('Try again'));
      verify(() => bloc.add(const ChecklistsRequested())).called(1);
    });

    testWidgets('shows a placeholder while it loads', (tester) async {
      when(() => bloc.state).thenReturn(const ChecklistsLoading());
      await pumpRouter(tester, home());
      expect(find.bySemanticsLabel('Loading'), findsWidgets);
    });

    testWidgets('reads whole at a large text scale on a small phone', (tester) async {
      when(() => bloc.state).thenReturn(
        ChecklistsLoaded([checklist(title: 'Annual day preparation and the final rehearsal', card: true)]),
      );
      await tester.pumpAppScaled(
        BlocProvider<ChecklistsBloc>.value(value: bloc, child: const ChecklistsView()),
        textScale: 2,
      );
      expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
    });
  });

  group('ChecklistView', () {
    late _MockChecklistBloc bloc;
    setUp(() => bloc = _MockChecklistBloc());

    Widget home() => BlocProvider<ChecklistBloc>.value(value: bloc, child: const ChecklistView());

    testWidgets('shows the points with the ticked one ticked, and the progress in words', (tester) async {
      when(() => bloc.state).thenReturn(ChecklistShown(checklist()));
      await pumpRouter(tester, home());
      expect(find.text('Print the circular'), findsOneWidget);
      expect(find.text('Book the ground'), findsOneWidget);
      expect(find.text('1 of 2 done'), findsOneWidget);
      expect(find.byIcon(Icons.check_box), findsOneWidget);
      expect(find.byIcon(Icons.check_box_outline_blank), findsOneWidget);
    });

    testWidgets('a tap on a point ticks it, and on a ticked one unticks it', (tester) async {
      when(() => bloc.state).thenReturn(ChecklistShown(checklist()));
      await pumpRouter(tester, home());
      await tester.tap(find.text('Print the circular'));
      verify(() => bloc.add(const ChecklistItemToggled('p1', done: true))).called(1);
      await tester.tap(find.text('Book the ground'));
      verify(() => bloc.add(const ChecklistItemToggled('p2', done: false))).called(1);
    });

    testWidgets('removes a point', (tester) async {
      when(() => bloc.state).thenReturn(ChecklistShown(checklist()));
      await pumpRouter(tester, home());
      await tester.tap(find.byKey(const ValueKey('checklist.remove.p2')));
      verify(() => bloc.add(const ChecklistItemRemoved('p2'))).called(1);
    });

    testWidgets('Add point asks for the text and adds it', (tester) async {
      when(() => bloc.state).thenReturn(ChecklistShown(checklist()));
      await pumpRouter(tester, home());
      await tester.tap(find.byKey(const Key('checklist.addPoint')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('checklist.addPoint.reason')), ' Call the vendor ');
      await tester.tap(find.byKey(const Key('checklist.addPoint.confirm')));
      await tester.pumpAndSettle();
      verify(() => bloc.add(const ChecklistItemAdded('Call the vendor'))).called(1);
    });

    testWidgets('Rename asks for the name and sends it', (tester) async {
      when(() => bloc.state).thenReturn(ChecklistShown(checklist()));
      await pumpRouter(tester, home());
      await tester.tap(find.byKey(const Key('checklist.rename')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('checklist.rename.reason')), 'Annual day');
      await tester.tap(find.byKey(const Key('checklist.rename.confirm')));
      await tester.pumpAndSettle();
      verify(() => bloc.add(const ChecklistRenamed('Annual day'))).called(1);
    });

    testWidgets('Mark all done is offered until every point is ticked', (tester) async {
      when(() => bloc.state).thenReturn(ChecklistShown(checklist()));
      await pumpRouter(tester, home());
      await tester.tap(find.byKey(const Key('checklist.markAllDone')));
      verify(() => bloc.add(const ChecklistAllMarkedDone())).called(1);

      when(() => bloc.state).thenReturn(ChecklistShown(checklist(items: [point(isDone: true)])));
      await pumpRouter(tester, home());
      expect(find.byKey(const Key('checklist.markAllDone')), findsNothing);
      expect(find.text('Completed'), findsOneWidget);
    });

    testWidgets('Add point is offered below a hundred points and not at a hundred', (tester) async {
      List<ChecklistItem> points(int count) => [
        for (var i = 1; i <= count; i += 1) point(id: 'p$i', position: i, text: 'Point $i'),
      ];
      VoidCallback? onPressed() {
        final add = find.byKey(const Key('checklist.addPoint'));
        return tester.widget<OutlinedButton>(find.descendant(of: add, matching: find.byType(OutlinedButton))).onPressed;
      }

      Future<void> show(int count) async {
        when(() => bloc.state).thenReturn(ChecklistShown(checklist(items: points(count))));
        await pumpRouter(tester, home());
        await tester.scrollUntilVisible(
          find.byKey(const Key('checklist.addPoint')),
          300,
          scrollable: find.byType(Scrollable).first,
        );
      }

      await show(maxChecklistItems - 1);
      expect(onPressed(), isNotNull);
      await show(maxChecklistItems);
      expect(onPressed(), isNull);
    });

    testWidgets('a checklist with no points says so and has no Mark all done', (tester) async {
      when(() => bloc.state).thenReturn(ChecklistShown(checklist(items: const [])));
      await pumpRouter(tester, home());
      expect(find.byKey(const Key('checklist.noPoints')), findsOneWidget);
      expect(find.byKey(const Key('checklist.markAllDone')), findsNothing);
    });

    testWidgets('Delete asks first, and deletes only once confirmed', (tester) async {
      when(() => bloc.state).thenReturn(ChecklistShown(checklist()));
      await pumpRouter(tester, home());
      await tester.tap(find.byKey(const Key('checklist.delete')));
      await tester.pumpAndSettle();
      expect(find.text('Delete this checklist?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(any()));
      await tester.tap(find.byKey(const Key('checklist.delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
      verify(() => bloc.add(const ChecklistDeleteConfirmed())).called(1);
    });

    testWidgets('the controls wait while a change is on its way', (tester) async {
      when(() => bloc.state).thenReturn(ChecklistShown(checklist(), busy: true));
      await pumpRouter(tester, home());
      await tester.tap(find.text('Print the circular'), warnIfMissed: false);
      await tester.tap(find.byKey(const Key('checklist.addPoint')), warnIfMissed: false);
      await tester.tap(find.byKey(const Key('checklist.delete')), warnIfMissed: false);
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('says why a change was refused', (tester) async {
      when(() => bloc.state).thenReturn(ChecklistShown(checklist(), failure: const ApiFailure.network()));
      await pumpRouter(tester, home());
      expect(find.byKey(const Key('checklist.error')), findsOneWidget);
    });

    testWidgets('says that the checklist is gone, with Try again', (tester) async {
      when(() => bloc.state).thenReturn(
        const ChecklistFailed(ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x')),
      );
      await pumpRouter(tester, home());
      expect(find.text('This checklist no longer exists.'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      verify(() => bloc.add(const ChecklistRequested())).called(1);
    });

    testWidgets('once deleted, says so and goes back', (tester) async {
      whenListen(bloc, Stream.value(const ChecklistDeleted()), initialState: ChecklistShown(checklist()));
      tester.view
        ..physicalSize = const Size(400, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, _) => Scaffold(
              body: TextButton(onPressed: () => context.push('/c'), child: const Text('open')),
            ),
          ),
          GoRoute(path: '/c', builder: (_, _) => home()),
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
      expect(find.text('Checklist deleted'), findsOneWidget);
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('reads whole at a large text scale on a small phone', (tester) async {
      when(() => bloc.state).thenReturn(
        ChecklistShown(
          checklist(
            title: 'Annual day preparation and the final rehearsal',
            items: [
              point(text: 'Print the circular and send it home with every student'),
              point(id: 'p2'),
            ],
          ),
        ),
      );
      await tester.pumpAppScaled(
        BlocProvider<ChecklistBloc>.value(value: bloc, child: const ChecklistView()),
        textScale: 2,
      );
      expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
    });
  });

  group('ChecklistFormView', () {
    late _MockFormBloc bloc;
    setUp(() => bloc = _MockFormBloc());

    Future<void> pump(WidgetTester tester, ChecklistFormState state, {double textScale = 1}) {
      when(() => bloc.state).thenReturn(state);
      return tester.pumpAppScaled(
        BlocProvider<ChecklistFormBloc>.value(value: bloc, child: const ChecklistFormView()),
        textScale: textScale,
        size: const Size(320, 900),
      );
    }

    testWidgets('starts with a title and one point, and Save sends what was typed', (tester) async {
      await pump(tester, const ChecklistFormEditing());
      expect(find.text('New checklist'), findsOneWidget);
      expect(find.text('Point 1'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('checklistForm.title')), 'Trip');
      await tester.enterText(find.byType(TextField).at(1), 'Book the bus');
      await tester.tap(find.text('Save'));
      verify(() => bloc.add(const ChecklistFormSubmitted(title: 'Trip', items: ['Book the bus']))).called(1);
    });

    testWidgets('Add another point adds a field, and a point can be taken out again', (tester) async {
      await pump(tester, const ChecklistFormEditing());
      expect(find.byKey(const ValueKey('checklistForm.remove.0')), findsNothing);
      await tester.ensureVisible(find.byKey(const Key('checklistForm.addPoint')));
      await tester.tap(find.byKey(const Key('checklistForm.addPoint')));
      await tester.pump();
      expect(find.text('Point 2'), findsOneWidget);
      await tester.enterText(find.byType(TextField).at(1), 'First');
      await tester.enterText(find.byType(TextField).at(2), 'Second');
      await tester.tap(find.byKey(const ValueKey('checklistForm.remove.0')));
      await tester.pumpAndSettle();
      expect(find.text('Point 2'), findsNothing);
      expect(find.text('Second'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('checklistForm.title')), 'T');
      await tester.tap(find.text('Save'));
      verify(() => bloc.add(const ChecklistFormSubmitted(title: 'T', items: ['Second']))).called(1);
    });

    testWidgets('stops adding fields at a hundred points', (tester) async {
      await pump(tester, const ChecklistFormEditing());
      final add = find.byKey(const Key('checklistForm.addPoint'));
      for (var i = 1; i < maxChecklistItems; i += 1) {
        await tester.scrollUntilVisible(add, 300, scrollable: find.byType(Scrollable).first);
        await tester.tap(add);
        await tester.pump();
      }
      await tester.scrollUntilVisible(add, 300, scrollable: find.byType(Scrollable).first);
      final button = tester.widget<OutlinedButton>(find.descendant(of: add, matching: find.byType(OutlinedButton)));
      expect(button.onPressed, isNull);
    });

    testWidgets('a point takes no more than the server does', (tester) async {
      await pump(tester, const ChecklistFormEditing());
      await tester.enterText(find.byKey(const Key('checklistForm.title')), 'a' * 200);
      await tester.enterText(find.byType(TextField).at(1), 'b' * 600);
      await tester.tap(find.text('Save'));
      final submitted = verify(() => bloc.add(captureAny())).captured.single as ChecklistFormSubmitted;
      expect(submitted.title.length, maxChecklistTitle);
      expect(submitted.items.single.length, maxChecklistPoint);
    });

    testWidgets('names a missing title, and says when there is no point', (tester) async {
      await pump(
        tester,
        const ChecklistFormEditing(
          failure: ApiFailure.invalid([
            FieldError.required('title'),
            FieldError(field: 'items', code: 'TOO_FEW', message: ''),
          ]),
        ),
      );
      expect(find.text('This field is required.'), findsOneWidget);
      expect(find.byKey(const Key('checklistForm.itemsError')), findsOneWidget);
      expect(find.text('Add at least one point.'), findsOneWidget);
      expect(find.byKey(const Key('checklistForm.error')), findsNothing);
    });

    testWidgets('says that a checklist cannot hold more than a hundred points', (tester) async {
      await pump(
        tester,
        const ChecklistFormEditing(
          failure: ApiFailure.invalid([FieldError(field: 'items', code: 'TOO_MANY', message: '')]),
        ),
      );
      expect(find.text('A checklist holds up to 100 points.'), findsOneWidget);
    });

    testWidgets('says other refusals above the form', (tester) async {
      await pump(tester, const ChecklistFormEditing(failure: ApiFailure.network()));
      expect(find.byKey(const Key('checklistForm.error')), findsOneWidget);
    });

    testWidgets('Save cannot be pressed again while it saves', (tester) async {
      await pump(tester, const ChecklistFormEditing(saving: true));
      expect(find.text('Save'), findsNothing);
    });

    testWidgets('keeps every word readable at a large text scale', (tester) async {
      await pump(tester, const ChecklistFormEditing(), textScale: 2);
      expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
    });

    testWidgets('once saved, says so and closes with the checklist', (tester) async {
      final saved = checklist();
      whenListen(bloc, Stream.value(ChecklistFormSaved(saved)), initialState: const ChecklistFormEditing());
      tester.view
        ..physicalSize = const Size(400, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Checklist? result;
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, _) => Scaffold(
              body: TextButton(
                onPressed: () async => result = await context.push<Checklist>('/f'),
                child: const Text('open'),
              ),
            ),
          ),
          GoRoute(
            path: '/f',
            builder: (_, _) => BlocProvider<ChecklistFormBloc>.value(value: bloc, child: const ChecklistFormView()),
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
      expect(find.text('Checklist saved'), findsOneWidget);
      expect(result, saved);
    });
  });
}
