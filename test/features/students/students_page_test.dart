import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/paging/items_page.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/storage/institution_choice_store.dart';
import 'package:bravynix_school_erp/core/widgets/app_fab.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_years_repository.dart';
import 'package:bravynix_school_erp/features/classes/domain/classes_repository.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institutions_repository.dart';
import 'package:bravynix_school_erp/features/sections/domain/sections_repository.dart';
import 'package:bravynix_school_erp/features/students/domain/student.dart';
import 'package:bravynix_school_erp/features/students/domain/students_repository.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/students_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/academic_years.dart';
import '../../helpers/classes.dart';
import '../../helpers/institutions.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sections.dart';
import '../../helpers/students.dart';

/// The page as a phone has it: the bar, the Institution switcher and the list in one screen with one Scaffold.
void main() {
  late MockStudentsRepository students;

  setUpAll(() => registerFallbackValue(const StudentFilter()));
  setUp(() {
    students = MockStudentsRepository();
    final institutions = MockInstitutionsRepository();
    final years = MockAcademicYearsRepository();
    final classes = MockClassesRepository();
    final sections = MockSectionsRepository();
    when(institutions.institutions).thenAnswer((_) async => [summary()]);
    when(() => years.years('i1')).thenAnswer((_) async => [earlierYear, currentYear]);
    when(() => classes.classes('i1')).thenAnswer((_) async => [class1, pucClass]);
    when(() => sections.sections('k1')).thenAnswer((_) async => [sectionA, sectionB]);
    getIt
      ..registerSingleton<StudentsRepository>(students)
      ..registerSingleton<InstitutionsRepository>(institutions)
      ..registerSingleton<AcademicYearsRepository>(years)
      ..registerSingleton<ClassesRepository>(classes)
      ..registerSingleton<SectionsRepository>(sections)
      ..registerSingleton<InstitutionChoiceStore>(InMemoryInstitutionChoiceStore('i1'));
  });
  tearDown(getIt.reset);

  void listOf(List<StudentSummary> rows) => when(
    () => students.students(
      'i1',
      page: any(named: 'page'),
      query: any(named: 'query'),
      filter: any(named: 'filter'),
    ),
  ).thenAnswer((_) async => ItemsPage(rows, page: 1, totalPages: 1));

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpAppScaled(const StudentsPage(), size: const Size(360, 780));
    await tester.pumpAndSettle();
  }

  testWidgets("has one Scaffold, the list's own, so a snackbar is lifted above the floating button", (tester) async {
    listOf([asha]);
    await pump(tester);
    expect(find.byType(Scaffold), findsOneWidget);
  });

  testWidgets('a snackbar, such as the form shows once a student is added, does not cover Add student', (tester) async {
    listOf([asha]);
    await pump(tester);
    ScaffoldMessenger.of(tester.element(find.byType(AppFab))).showSnackBar(const SnackBar(content: Text('Asha added')));
    await tester.pumpAndSettle();
    final snackbar = tester.getRect(find.byType(SnackBar));
    final button = tester.getRect(find.byType(AppFab));
    expect(snackbar.overlaps(button), isFalse, reason: 'snackbar $snackbar, button $button');
    expect(snackbar.bottom, lessThanOrEqualTo(780));
  });

  testWidgets('offers Add student and the menu once the list is read, and not before', (tester) async {
    final answer = Completer<ItemsPage<StudentSummary>>();
    when(
      () => students.students(
        'i1',
        page: any(named: 'page'),
        query: any(named: 'query'),
        filter: any(named: 'filter'),
      ),
    ).thenAnswer((_) => answer.future);
    await tester.pumpAppScaled(const StudentsPage(), size: const Size(360, 780));
    await tester.pump();
    await tester.pump();
    expect(find.byType(AppFab), findsNothing);
    expect(find.byTooltip('More actions'), findsNothing);
    answer.complete(const ItemsPage([asha], page: 1, totalPages: 1));
    await tester.pumpAndSettle();
    expect(find.byType(AppFab), findsOneWidget);
    expect(find.byTooltip('More actions'), findsOneWidget);
  });

  for (final (status, code) in const [(403, 'FORBIDDEN'), (500, 'INTERNAL')]) {
    testWidgets('a failed Institution scope ($status) shows its message in the body style, not the fallback', (
      tester,
    ) async {
      when(
        () => getIt<InstitutionsRepository>().institutions(),
      ).thenAnswer((_) async => throw ApiFailure(statusCode: status, code: code, message: 'x'));
      await tester.pumpAppScaled(const StudentsPage(), size: const Size(360, 780));
      await tester.pumpAndSettle();
      final panel = find.byType(StatePanel);
      expect(panel, findsOneWidget);
      final message = find.descendant(of: panel, matching: find.byType(Text)).last;
      final style = DefaultTextStyle.of(tester.element(message)).style;
      expect(style.decoration, isNot(TextDecoration.underline));
      expect(tester.widget<Text>(message).style?.fontSize ?? style.fontSize, lessThan(30));
      expect(find.byType(Scaffold), findsNothing);
    });
  }
}
