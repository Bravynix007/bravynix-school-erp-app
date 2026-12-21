import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/device/screen_protection.dart';
import 'package:bravynix_school_erp/core/model/phone.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/features/files/domain/file_picking.dart';
import 'package:bravynix_school_erp/features/files/domain/files_repository.dart';
import 'package:bravynix_school_erp/features/students/domain/student.dart';
import 'package:bravynix_school_erp/features/students/domain/student_profile.dart';
import 'package:bravynix_school_erp/features/students/domain/students_repository.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/student_profile_bloc.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_move_page.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_profile_page.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_promote_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/app_font.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/files.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/screen_protection.dart';
import '../../helpers/students.dart';

class _MockProfileBloc extends MockBloc<StudentProfileEvent, StudentProfileState> implements StudentProfileBloc;

const _asha = StudentProfile(ashaRecord, placeName: 'Class 1 · Section A');

void main() {
  late _MockProfileBloc bloc;
  late MockStudentsRepository students;
  late MockFilesRepository files;
  setUpAll(() {
    registerFallbackValue(const StudentProfileRequested());
    registerFallbackValue(LeavingReason.left);
  });
  setUp(() {
    bloc = _MockProfileBloc();
    when(() => bloc.id).thenReturn('p1');
    students = MockStudentsRepository();
    files = MockFilesRepository();
    when(() => files.downloadLink(any())).thenThrow(photoLinkRefused);
    getIt
      ..registerSingleton<StudentsRepository>(students)
      ..registerSingleton<FilesRepository>(files)
      ..registerSingleton<FilePicking>(FakeFilePicking())
      ..registerSingleton<ScreenProtection>(RecordingScreenProtection());
  });
  tearDown(getIt.reset);

  /// The profile on a router with the Move and Promote forms' locations, which close with [result].
  Future<({List<StudentMoveArgs> moves, List<StudentPromoteArgs> promotes})> pump(
    WidgetTester tester,
    StudentProfileState state, {
    bool? result,
    double textScale = 1,
    Size size = const Size(400, 3000),
  }) async {
    when(() => bloc.state).thenReturn(state);
    final moves = <StudentMoveArgs>[];
    final promotes = <StudentPromoteArgs>[];
    Widget form(BuildContext context) => Scaffold(
      body: TextButton(onPressed: () => context.pop(result), child: const Text('close form')),
    );
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => BlocProvider<StudentProfileBloc>.value(value: bloc, child: const StudentProfileView()),
        ),
        GoRoute(
          path: AppRoutes.studentMove,
          builder: (context, routeState) {
            moves.add(routeState.extra! as StudentMoveArgs);
            return form(context);
          },
        ),
        GoRoute(
          path: AppRoutes.studentPromote,
          builder: (context, routeState) {
            promotes.add(routeState.extra! as StudentPromoteArgs);
            return form(context);
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      noPhotos(
        MediaQuery(
          data: MediaQueryData(size: size, textScaler: TextScaler.linear(textScale)),
          child: MaterialApp.router(
            theme: AppTheme.light(),
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (moves: moves, promotes: promotes);
  }

  Finder key(String value) => find.byKey(Key(value));

  /// The pressable of the button with [value] as its key (the key sits on the AppButton around it).
  Finder pressable(String value) =>
      find.descendant(of: key(value), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton));

  group('what is offered', () {
    testWidgets('an active student with a placement can be moved, promoted and deactivated', (tester) async {
      await pump(tester, const StudentProfileLoaded(_asha));
      expect(find.text('Manage student'), findsOneWidget);
      expect(key('studentManage.move'), findsOneWidget);
      expect(key('studentManage.promote'), findsOneWidget);
      expect(key('studentManage.deactivate'), findsOneWidget);
    });

    testWidgets('an active student with no placement can only be deactivated', (tester) async {
      final record = StudentRecord(
        id: 'p3',
        institutionId: 'i1',
        firstName: 'Chitra',
        mobile: const Phone(countryCode: '91', number: '9000000000'),
        address: ashaRecord.address,
        guardians: ashaRecord.guardians,
        identity: const StudentIdentity(),
        isBlocked: false,
        isActive: true,
        version: 1,
      );
      await pump(tester, StudentProfileLoaded(StudentProfile(record)));
      expect(key('studentManage.move'), findsNothing);
      expect(key('studentManage.promote'), findsNothing);
      expect(key('studentManage.deactivate'), findsOneWidget);
    });

    testWidgets('a deactivated student has none of it', (tester) async {
      await pump(tester, const StudentProfileLoaded(StudentProfile(balaRecord)));
      expect(find.text('Manage student'), findsNothing);
      expect(key('studentManage.deactivate'), findsNothing);
    });

    test('the list row the forms take is the student as the profile reads them', () {
      final entry = _asha.listEntry!;
      expect(entry.placeName, 'Class 1 · Section A');
      expect(entry.summary.id, 'p1');
      expect(entry.summary.fullName, 'Asha Rao');
      expect(entry.summary.admissionNo, 'A-2026-014');
      expect(entry.summary.placement, ashaRecord.placement);
      expect(entry.summary.version, ashaRecord.version);
      expect(entry.summary.isBlocked, ashaRecord.isBlocked);
      expect(const StudentProfile(balaRecord).listEntry, isNull);
    });
  });

  group('Move and Promote', () {
    testWidgets('Move opens the form for this student, and reads the profile again once it was saved', (tester) async {
      final opened = await pump(tester, const StudentProfileLoaded(_asha), result: true);
      await tester.ensureVisible(key('studentManage.move'));
      await tester.tap(key('studentManage.move'));
      await tester.pumpAndSettle();
      expect(opened.moves.single.entry, _asha.listEntry);
      await tester.tap(find.text('close form'));
      await tester.pumpAndSettle();
      verify(() => bloc.add(const StudentProfileRequested())).called(1);
    });

    testWidgets('Move leaves the profile alone when the form closed without saving, or saved nothing', (tester) async {
      for (final closed in [null, false]) {
        await pump(tester, const StudentProfileLoaded(_asha), result: closed);
        await tester.ensureVisible(key('studentManage.move'));
        await tester.tap(key('studentManage.move'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('close form'));
        await tester.pumpAndSettle();
        verifyNever(() => bloc.add(any()));
      }
    });

    testWidgets('Promote opens the form for this student alone, and reads the profile again once it went through', (
      tester,
    ) async {
      final opened = await pump(tester, const StudentProfileLoaded(_asha), result: true);
      await tester.ensureVisible(key('studentManage.promote'));
      await tester.tap(key('studentManage.promote'));
      await tester.pumpAndSettle();
      expect(opened.promotes.single.entry, _asha.listEntry);
      expect(opened.promotes.single.institutionId, isNull);
      await tester.tap(find.text('close form'));
      await tester.pumpAndSettle();
      verify(() => bloc.add(const StudentProfileRequested())).called(1);
    });

    testWidgets('Promote leaves the profile alone when the form closed without promoting, or promoted no one', (
      tester,
    ) async {
      for (final closed in [null, false]) {
        await pump(tester, const StudentProfileLoaded(_asha), result: closed);
        await tester.ensureVisible(key('studentManage.promote'));
        await tester.tap(key('studentManage.promote'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('close form'));
        await tester.pumpAndSettle();
        verifyNever(() => bloc.add(any()));
      }
    });
  });

  group('Deactivate', () {
    Future<void> open(WidgetTester tester) async {
      await tester.ensureVisible(key('studentManage.deactivate'));
      await tester.tap(key('studentManage.deactivate'));
      await tester.pumpAndSettle();
    }

    testWidgets('is the one red button of the section, Move and Promote being plain', (tester) async {
      await pump(tester, const StudentProfileLoaded(_asha));
      AppButtonVariant variantOf(String id) => tester.widget<AppButton>(find.byKey(Key(id))).variant;
      expect(variantOf('studentManage.deactivate'), AppButtonVariant.danger);
      expect(variantOf('studentManage.move'), isNot(AppButtonVariant.danger));
      expect(variantOf('studentManage.promote'), isNot(AppButtonVariant.danger));
    });

    testWidgets('asks why, offers the three reasons, and cannot go ahead without one', (tester) async {
      await pump(tester, const StudentProfileLoaded(_asha));
      await open(tester);
      expect(find.text('Deactivate Asha Rao?'), findsOneWidget);
      expect(find.text('Left the Institution'), findsOneWidget);
      expect(find.text('Added by mistake'), findsOneWidget);
      expect(find.text('Another reason'), findsOneWidget);
      expect(tester.widget<ButtonStyleButton>(pressable('studentLeaving.confirm')).onPressed, isNull);
    });

    testWidgets('does nothing when cancelled', (tester) async {
      await pump(tester, const StudentProfileLoaded(_asha));
      await open(tester);
      await tester.tap(key('studentLeaving.left'));
      await tester.pump();
      await tester.tap(key('studentLeaving.cancel'));
      await tester.pumpAndSettle();
      verifyNever(() => students.deactivate(any(), any()));
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('deactivates this student with the reason chosen, says so, and reads the profile again', (
      tester,
    ) async {
      when(() => students.deactivate('p1', LeavingReason.mistake)).thenAnswer((_) async {});
      await pump(tester, const StudentProfileLoaded(_asha));
      await open(tester);
      await tester.tap(key('studentLeaving.mistake'));
      await tester.pump();
      await tester.tap(key('studentLeaving.confirm'));
      await tester.pumpAndSettle();
      verify(() => students.deactivate('p1', LeavingReason.mistake)).called(1);
      expect(find.text('Asha Rao deactivated'), findsOneWidget);
      verify(() => bloc.add(const StudentProfileRequested())).called(1);
    });

    testWidgets('waits while it is on its way: no second question, no Move or Promote', (tester) async {
      final answer = Completer<void>();
      when(() => students.deactivate('p1', LeavingReason.left)).thenAnswer((_) => answer.future);
      await pump(tester, const StudentProfileLoaded(_asha));
      await open(tester);
      await tester.tap(key('studentLeaving.left'));
      await tester.pump();
      await tester.tap(key('studentLeaving.confirm'));
      await tester.pump();
      for (final name in ['move', 'promote', 'deactivate']) {
        expect(tester.widget<ButtonStyleButton>(pressable('studentManage.$name')).onPressed, isNull, reason: name);
      }
      answer.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('says why it was refused, and leaves the student as they are', (tester) async {
      when(() => students.deactivate(any(), any())).thenThrow(const ApiFailure.network());
      await pump(tester, const StudentProfileLoaded(_asha));
      await open(tester);
      await tester.tap(key('studentLeaving.left'));
      await tester.pump();
      await tester.tap(key('studentLeaving.confirm'));
      await tester.pumpAndSettle();
      expect(key('studentManage.error'), findsOneWidget);
      expect(find.text("Can't reach the server. Check your connection and try again."), findsOneWidget);
      verifyNever(() => bloc.add(any()));
      expect(tester.widget<ButtonStyleButton>(pressable('studentManage.deactivate')).onPressed, isNotNull);
    });

    testWidgets('a student deactivated meanwhile makes the profile read again, to show them so', (tester) async {
      when(() => students.deactivate(any(), any())).thenThrow(
        const ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x'),
      );
      await pump(tester, const StudentProfileLoaded(_asha));
      await open(tester);
      await tester.tap(key('studentLeaving.left'));
      await tester.pump();
      await tester.tap(key('studentLeaving.confirm'));
      await tester.pumpAndSettle();
      verify(() => bloc.add(const StudentProfileRequested())).called(1);
      expect(find.text('Asha Rao deactivated'), findsNothing, reason: 'no success message for a 404');
    });
  });

  // Keep last: the app font stays loaded for the rest of the file.
  testWidgets('reads whole at 300% text on a small phone', (tester) async {
    await loadAppFont();
    await pump(tester, const StudentProfileLoaded(_asha), textScale: 3, size: const Size(320, 6000));
    await tester.ensureVisible(key('studentManage.deactivate'));
    expect(tester.takeException(), isNull);
    expect(clippedParagraphs(tester, unbreakable: 320 - 6 * 16), isEmpty);
  });
}
