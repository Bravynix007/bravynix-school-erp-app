import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/sticky_bottom_actions.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_paper.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/paper_form_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/paper_form_page.dart';
import 'package:bravynix_school_erp/features/sections/domain/section_options.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/exam_papers.dart';
import '../../helpers/exams.dart';
import '../../helpers/leaving_a_form.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/staff.dart';
import '../../helpers/subjects.dart';

class _MockFormBloc extends MockBloc<PaperFormEvent, PaperFormState> implements PaperFormBloc;

ApiFailure _failure(int status, String code, {List<FieldError> fields = const []}) =>
    ApiFailure(statusCode: status, code: code, message: 'server words', fieldErrors: fields);

void main() {
  late _MockFormBloc bloc;
  const options = PaperOptions(
    sections: [
      SectionChoice(id: 'e1', name: 'Class 1 · Section A', classId: 'k1'),
      SectionChoice(id: 'e2', name: 'Class 1 · Blue', classId: 'k1'),
    ],
    subjects: [maths, art],
    staff: [kavya],
  );
  const editing = PaperFormEditing(options);

  setUpAll(
    () => registerFallbackValue(
      const PaperFormSubmitted(
        PaperFields(examDate: '', startTime: '', endTime: '', maxMarks: '', passingMarks: ''),
      ),
    ),
  );
  setUp(() => bloc = _MockFormBloc());

  Future<void> pump(
    WidgetTester tester,
    PaperFormState state, {
    ExamPaper? paper,
    String? sectionId,
    double textScale = 1,
    Size size = const Size(400, 2000),
  }) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpAppScaled(
      BlocProvider<PaperFormBloc>.value(
        value: bloc,
        child: PaperFormView(exam: termOne, paper: paper, sectionId: sectionId),
      ),
      textScale: textScale,
      size: size,
    );
  }

  Finder inputOf(String key) => find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField));

  PaperFormSubmitted submitted() => verify(() => bloc.add(captureAny())).captured.single as PaperFormSubmitted;

  /// Opens the dropdown of [field] and picks [text].
  Future<void> choose(WidgetTester tester, String field, String text) async {
    await tester.tap(find.byKey(Key(field)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  Future<void> pickDay(WidgetTester tester, String day) async {
    await tester.tap(find.byKey(const Key('paperForm.date')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(day));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  Future<void> pickTime(WidgetTester tester, String field, {required int hour, required int minute}) async {
    await tester.tap(find.byKey(Key(field)));
    await tester.pumpAndSettle();
    // The clock opens on its keyboard entry: type the hour and the minute.
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    final boxes = find.descendant(of: find.byType(Dialog), matching: find.byType(TextField));
    await tester.enterText(boxes.at(0), hour.toString());
    await tester.enterText(boxes.at(1), minute.toString().padLeft(2, '0'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  testWidgets("an empty form to add: the exam's days, the usual marks, and nothing else chosen", (tester) async {
    await pump(tester, editing);
    expect(find.text('Add paper'), findsOneWidget);
    expect(
      find.text('Term 1 runs from 10-08-2026 to 14-08-2026. A paper must be on one of these days.'),
      findsOneWidget,
    );
    expect(tester.widget<TextField>(inputOf('paperForm.max')).controller!.text, '100');
    expect(tester.widget<TextField>(inputOf('paperForm.passing')).controller!.text, '35');
    expect(tester.widget<TextField>(inputOf('paperForm.room')).controller!.text, isEmpty);
    expect(find.byKey(const Key('paperForm.fixedNote')), findsNothing);
  });

  testWidgets('a new paper starts in the section the datesheet was narrowed to', (tester) async {
    await pump(tester, editing, sectionId: 'e2');
    expect(find.text('Class 1 · Blue'), findsOneWidget);
  });

  testWidgets('an edit starts from the paper, and fixes the section and the subject', (tester) async {
    await pump(tester, editing, paper: mathsPaper);
    expect(find.text('Edit paper'), findsOneWidget);
    expect(find.text('Class 1 · Section A'), findsOneWidget);
    expect(find.text('Mathematics'), findsOneWidget);
    expect(find.text('10-08-2026'), findsOneWidget);
    expect(find.text('09:00'), findsOneWidget);
    expect(find.text('11:00'), findsOneWidget);
    expect(tester.widget<TextField>(inputOf('paperForm.room')).controller!.text, '12A');
    expect(find.text('Kavya Nair'), findsOneWidget);
    expect(find.byKey(const Key('paperForm.fixedNote')), findsOneWidget);
    await tester.tap(find.byKey(const Key('paperForm.section')));
    await tester.pumpAndSettle();
    expect(find.text('Class 1 · Blue'), findsNothing);
  });

  testWidgets('Save sends the section, subject, day, times, room, marks and people chosen', (tester) async {
    await pump(tester, editing);
    await choose(tester, 'paperForm.section', 'Class 1 · Blue');
    await choose(tester, 'paperForm.subject', 'Art');
    await pickDay(tester, '12');
    await pickTime(tester, 'paperForm.start', hour: 9, minute: 30);
    expect(find.text('09:30'), findsOneWidget);
    await pickTime(tester, 'paperForm.end', hour: 11, minute: 0);
    await tester.enterText(inputOf('paperForm.room'), '12A');
    await tester.enterText(inputOf('paperForm.max'), '80');
    await tester.enterText(inputOf('paperForm.passing'), '30');
    await choose(tester, 'paperForm.teacher', 'Kavya Nair');
    await tester.tap(find.text('Save'));
    final fields = submitted().fields;
    expect(fields.sectionId, 'e2');
    expect(fields.subjectId, 'u2');
    // The calendar opens on the exam's first day, so the month is the exam's.
    expect(fields.examDate, '2026-08-12');
    expect(fields.startTime, '09:30');
    expect(fields.endTime, '11:00');
    expect(fields.roomName, '12A');
    expect(fields.maxMarks, '80');
    expect(fields.passingMarks, '30');
    expect(fields.subjectTeacherId, 'f1');
    expect(fields.invigilatorId, isNull);
  });

  testWidgets('a person chosen can be taken off again with None', (tester) async {
    await pump(tester, editing, paper: mathsPaper);
    await choose(tester, 'paperForm.invigilator', 'None');
    await tester.tap(find.text('Save'));
    expect(submitted().fields.invigilatorId, isNull);
  });

  testWidgets("the calendar opens on the exam's first month", (tester) async {
    await pump(tester, editing);
    await tester.tap(find.byKey(const Key('paperForm.date')));
    await tester.pumpAndSettle();
    expect(find.text('August 2026'), findsOneWidget);
  });

  testWidgets('a clock that is cancelled changes nothing', (tester) async {
    await pump(tester, editing, paper: mathsPaper);
    await tester.tap(find.byKey(const Key('paperForm.end')));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Cancel')));
    await tester.pumpAndSettle();
    expect(find.text('11:00'), findsOneWidget);
  });

  testWidgets('the marks take digits only, four at most', (tester) async {
    await pump(tester, editing);
    await tester.enterText(inputOf('paperForm.max'), '1a2b3c4d5');
    expect(tester.widget<TextField>(inputOf('paperForm.max')).controller!.text, '1234');
  });

  testWidgets('the room holds 50 characters', (tester) async {
    await pump(tester, editing);
    await tester.enterText(inputOf('paperForm.room'), 'x' * 60);
    expect(tester.widget<TextField>(inputOf('paperForm.room')).controller!.text, hasLength(50));
  });

  testWidgets('a section or subject that is no longer offered is not sent', (tester) async {
    await pump(
      tester,
      const PaperFormEditing(PaperOptions(sections: [], subjects: [art], staff: [kavya])),
      paper: mathsPaper,
    );
    await tester.tap(find.text('Save'));
    final fields = submitted().fields;
    expect(fields.sectionId, isNull);
    expect(fields.subjectId, isNull);
  });

  testWidgets("a paper's own people stay on it when they are no longer offered, shown by name", (tester) async {
    // Kavya is offered; Dev Menon, the invigilator, has left the staff list.
    await pump(
      tester,
      const PaperFormEditing(PaperOptions(sections: [], subjects: [], staff: [kavya])),
      paper: mathsPaper,
    );
    expect(
      find.descendant(of: find.byKey(const Key('paperForm.teacher')), matching: find.text('Kavya Nair')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byKey(const Key('paperForm.invigilator')), matching: find.text('Dev Menon')),
      findsOneWidget,
    );
    await tester.tap(find.text('Save'));
    final fields = submitted().fields;
    expect(fields.subjectTeacherId, 'f1');
    expect(fields.invigilatorId, 'f3');
  });

  testWidgets('a paper whose teacher and invigilator have both left the staff list keeps both, shown by name', (
    tester,
  ) async {
    await pump(
      tester,
      const PaperFormEditing(PaperOptions(sections: [], subjects: [], staff: [])),
      paper: mathsPaper,
    );
    expect(
      find.descendant(of: find.byKey(const Key('paperForm.teacher')), matching: find.text('Kavya Nair')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byKey(const Key('paperForm.invigilator')), matching: find.text('Dev Menon')),
      findsOneWidget,
    );
    await tester.tap(find.text('Save'));
    final fields = submitted().fields;
    expect(fields.subjectTeacherId, 'f1');
    expect(fields.invigilatorId, 'f3');
  });

  testWidgets('while saving, Save does nothing', (tester) async {
    await pump(tester, const PaperFormEditing(options, saving: true));
    final save = find.descendant(of: find.byType(StickyBottomActions), matching: find.byType(FilledButton));
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
  });

  testWidgets('shows a field left empty as required, under that field', (tester) async {
    await pump(
      tester,
      const PaperFormEditing(
        options,
        failure: ApiFailure.invalid([FieldError.required('sectionId'), FieldError.required('startTime')]),
      ),
    );
    expect(find.text('This field is required.'), findsNWidgets(2));
    expect(find.byKey(const Key('paperForm.error')), findsNothing);
  });

  testWidgets('says a clash under the field to change, in the app words', (tester) async {
    await pump(
      tester,
      PaperFormEditing(
        options,
        failure: _failure(
          409,
          'PAPER_OVERLAP',
          fields: const [FieldError(field: 'startTime', code: 'PAPER_OVERLAP', message: 'x')],
        ),
      ),
    );
    expect(
      find.descendant(of: find.byKey(const Key('paperForm.start')), matching: find.textContaining('another paper')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('paperForm.error')), findsNothing);
  });

  testWidgets('says the marks and the times the form checked itself under their fields', (tester) async {
    await pump(
      tester,
      const PaperFormEditing(
        options,
        failure: ApiFailure.invalid([
          FieldError(field: 'endTime', code: 'OUT_OF_RANGE', message: ''),
          FieldError(field: 'passingMarks', code: 'OUT_OF_RANGE', message: ''),
        ]),
      ),
    );
    expect(find.text('The end must be after the start.'), findsOneWidget);
    expect(find.text('Passing marks cannot be above the maximum.'), findsOneWidget);
  });

  testWidgets('says a refusal that names no field above the form', (tester) async {
    await pump(tester, PaperFormEditing(options, failure: _failure(409, 'PAPER_HAS_MARKS')), paper: mathsPaper);
    expect(find.byKey(const Key('paperForm.error')), findsOneWidget);
    expect(find.textContaining('Marks are entered for this paper'), findsOneWidget);
    expect(find.byKey(const Key('paperForm.backToList')), findsNothing);
  });

  leavingAFormTests(
    backToList: const Key('paperForm.backToList'),
    staying: const [(409, 'PAPER_OVERLAP'), (409, 'PAPER_HAS_MARKS')],
    setFailure: (failure) => when(() => bloc.state).thenReturn(PaperFormEditing(options, failure: failure)),
    form: () => BlocProvider<PaperFormBloc>.value(
      value: bloc,
      child: const PaperFormView(exam: termOne, paper: mathsPaper),
    ),
  );

  group('before the form is ready', () {
    testWidgets('shows a placeholder while it reads, with no Save', (tester) async {
      await pump(tester, const PaperFormLoading());
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      expect(find.text('Save'), findsNothing);
    });

    testWidgets('says why it could not read, and reads again on Try again', (tester) async {
      await pump(tester, const PaperFormLoadFailed(ApiFailure.network()));
      expect(find.byKey(const Key('paperForm.failed')), findsOneWidget);
      await tester.tap(find.text('Try again'));
      verify(() => bloc.add(const PaperFormStarted())).called(1);
    });

    testWidgets('says plainly when the person may not build the datesheet', (tester) async {
      await pump(tester, PaperFormLoadFailed(_failure(403, 'FORBIDDEN')));
      expect(find.byKey(const Key('paperForm.forbidden')), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('says a paper cannot be added before there is a section and a subject, with no Save', (tester) async {
      await pump(tester, const PaperFormEditing(PaperOptions(sections: [], subjects: [maths], staff: [])));
      expect(find.byKey(const Key('paperForm.noOptions')), findsOneWidget);
      expect(find.text('Save'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await pump(tester, const PaperFormEditing(PaperOptions(sections: [], subjects: [], staff: [])));
      expect(find.byKey(const Key('paperForm.noOptions')), findsOneWidget);
    });

    testWidgets('a paper can still be changed when its section is no longer offered', (tester) async {
      await pump(
        tester,
        const PaperFormEditing(PaperOptions(sections: [], subjects: [], staff: [])),
        paper: mathsPaper,
      );
      expect(find.byKey(const Key('paperForm.noOptions')), findsNothing);
      expect(find.text('Save'), findsOneWidget);
    });
  });

  testWidgets('closes with true and says so once saved', (tester) async {
    whenListen(
      bloc,
      Stream.value(const PaperFormSaved(mathsPaper)),
      initialState: const PaperFormEditing(options, saving: true),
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
          builder: (_, _) => BlocProvider<PaperFormBloc>.value(
            value: bloc,
            child: const PaperFormView(exam: termOne),
          ),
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
    expect(find.text('Paper saved'), findsOneWidget);
  });

  for (final paper in [null, mathsPaper]) {
    testWidgets('reads whole at a large text scale on a small phone, ${paper == null ? 'to add' : 'to edit'}', (
      tester,
    ) async {
      await pump(
        tester,
        PaperFormEditing(options, failure: _failure(409, 'PAPER_HAS_MARKS')),
        paper: paper,
        textScale: 2,
        size: const Size(320, 4000),
      );
      expect(tester.takeException(), isNull);
      expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
    });
  }
}
