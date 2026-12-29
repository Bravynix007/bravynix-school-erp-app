import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/device/screen_protection.dart';
import 'package:bravynix_school_erp/core/model/phone.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_text_styles.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/features/announcements/presentation/bloc/send_notification_bloc.dart'
    show NotifyTarget;
import 'package:bravynix_school_erp/features/fees/presentation/view/student_fees_tile.dart';
import 'package:bravynix_school_erp/features/files/domain/file_picking.dart';
import 'package:bravynix_school_erp/features/files/domain/files_repository.dart';
import 'package:bravynix_school_erp/features/people/domain/place_names.dart';
import 'package:bravynix_school_erp/features/students/data/student_models.dart';
import 'package:bravynix_school_erp/features/students/domain/student_profile.dart';
import 'package:bravynix_school_erp/features/students/domain/students_repository.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/student_profile_bloc.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/guardian_form_page.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_form_page.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_profile_page.dart';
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
import '../../helpers/send_route.dart';
import '../../helpers/students.dart';

class _MockProfileBloc extends MockBloc<StudentProfileEvent, StudentProfileState> implements StudentProfileBloc;

const _ashaProfile = StudentProfile(
  ashaRecord,
  placeName: 'Class 1 · Section A',
  places: PlaceNames(country: 'India', state: 'Karnataka', city: 'Bengaluru'),
);

ApiFailure _failure(int status, String code) => ApiFailure(statusCode: status, code: code, message: 'server words');

void main() {
  late _MockProfileBloc bloc;
  late MockStudentsRepository students;
  late MockFilesRepository files;
  setUpAll(() => registerFallbackValue(const StudentProfileRequested()));
  setUp(() {
    bloc = _MockProfileBloc();
    when(() => bloc.id).thenReturn('p1');
    // The parent access card and the identity numbers make their own blocs from the repository.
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

  Future<void> pump(
    WidgetTester tester,
    StudentProfileState state, {
    double textScale = 1,
    Size size = const Size(400, 3000),
  }) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpAppScaled(
      BlocProvider<StudentProfileBloc>.value(value: bloc, child: const StudentProfileView()),
      textScale: textScale,
      size: size,
    );
  }

  testWidgets('a person can reach and read every control: tap targets, labels and text contrast', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, const StudentProfileLoaded(_ashaProfile));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('shows everything a full profile has', (tester) async {
    await pump(tester, const StudentProfileLoaded(_ashaProfile));
    // The attendance calendar is one tap away.
    expect(find.byKey(const Key('student.attendance')), findsOneWidget);
    expect(find.byKey(const Key('student.results')), findsOneWidget);
    expect(find.byKey(const Key('student.fees')), findsOneWidget);
    // The Fees tab uploads the proof of a payment for the Institution of the student.
    expect(
      tester.widget<StudentFeesTile>(find.byType(StudentFeesTile)).institutionId,
      _ashaProfile.record.institutionId,
    );
    for (final text in [
      'Asha Rao',
      'ID A-2026-014',
      '01-06-2026',
      'Class 1 · Section A · Roll 14',
      'Female',
      '17-04-2018',
      'O+',
      'Indian',
      'asha.rao@example.com',
      '+91 9876543210',
      '9876500000',
      '12 Lake Road\nNear the park\nBengaluru, Karnataka, India\n560066',
      'Anil Rao',
      'Father',
      '+91 9876511111',
      '9876522222',
      'anil.rao@example.com',
      'Engineer',
      'Mini',
      '+91 9876533333',
      'XXXX XXXX 1234',
      'BC-2018-77',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('Primary guardian'), findsOneWidget);
    expect(find.text('Emergency contact'), findsOneWidget);
    expect(find.text('Blocked'), findsNothing);
    expect(find.text('Deactivated'), findsNothing);
  });

  testWidgets('heads the card with the name, the ID and the class, then the facts', (tester) async {
    await pump(tester, const StudentProfileLoaded(_ashaProfile));
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('Asha Rao'), lessThan(top('ID A-2026-014')));
    expect(top('ID A-2026-014'), lessThan(top('Class 1 · Section A · Roll 14')));
    expect(top('Class 1 · Section A · Roll 14'), lessThan(top('Admission date')));
    // The ID is in the head, not a row of the facts.
    expect(find.text('Admission ID'), findsNothing);
    expect(find.text('Class and section'), findsNothing);
    for (final text in ['Asha Rao', 'Class 1 · Section A · Roll 14']) {
      expect(tester.widget<Text>(find.text(text)).textAlign, TextAlign.center, reason: text);
    }
    expect(tester.widget<Text>(find.text('ID A-2026-014')).textAlign, TextAlign.center);
    // Never shrunk below the size the person chose.
    expect(find.ancestor(of: find.text('ID A-2026-014'), matching: find.byType(FittedBox)), findsNothing);
  });

  testWidgets('centres the status chips under the head', (tester) async {
    await pump(tester, const StudentProfileLoaded(StudentProfile(balaRecord)));
    final chips = tester.widget<Wrap>(find.ancestor(of: find.text('Blocked'), matching: find.byType(Wrap)).first);
    expect(chips.alignment, WrapAlignment.center);
  });

  testWidgets('sets the ID in the code style', (tester) async {
    await pump(tester, const StudentProfileLoaded(_ashaProfile));
    final style = tester.widget<Text>(find.text('ID A-2026-014')).style;
    expect(style?.fontSize, AppTextStyles.code.fontSize);
    expect(style?.fontFeatures, AppTextStyles.code.fontFeatures);
  });

  testWidgets('offers to add a photo to an active student', (tester) async {
    await pump(tester, const StudentProfileLoaded(_ashaProfile));
    expect(find.text('Add photo'), findsOneWidget);
  });

  testWidgets('offers no photo change for a deactivated student, and shows the initials', (tester) async {
    await pump(tester, const StudentProfileLoaded(StudentProfile(balaRecord)));
    expect(find.byKey(const Key('profilePhoto.choose')), findsNothing);
    expect(find.text('B'), findsOneWidget);
  });

  testWidgets('shows only what a minimal record has, says it is deactivated and blocked, and what is not set', (
    tester,
  ) async {
    await pump(tester, const StudentProfileLoaded(StudentProfile(balaRecord)));
    expect(find.text('Bala'), findsOneWidget);
    expect(find.text('Deactivated'), findsOneWidget);
    expect(find.text('Blocked'), findsOneWidget);
    expect(find.text('Devi'), findsOneWidget);
    expect(find.text('Not set'), findsNWidgets(2));
    expect(find.textContaining('No contact details are recorded'), findsOneWidget);
    for (final label in ['Admission ID', 'Admission date', 'Class and section', 'Gender', 'Date of birth']) {
      expect(find.text(label), findsNothing, reason: label);
    }
    // The guardian has no relation known, so no line for it.
    expect(find.text('Father'), findsNothing);
  });

  testWidgets('shows the roll number alone when the section and class are not named', (tester) async {
    await pump(tester, const StudentProfileLoaded(StudentProfile(ashaRecord)));
    expect(find.text('Roll 14'), findsOneWidget);
  });

  testWidgets('shows the contact of a student who has an email and no mobile', (tester) async {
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
    expect(find.text('+91 9000000000'), findsOneWidget);
    expect(find.textContaining('No contact details are recorded'), findsNothing);
  });

  group('before the profile is ready', () {
    testWidgets('shows a placeholder while it loads', (tester) async {
      await pump(tester, const StudentProfileLoading());
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    });

    testWidgets('says why it could not be read, and starts again on Try again', (tester) async {
      await pump(tester, const StudentProfileFailed(ApiFailure.network()));
      expect(find.byKey(const Key('studentProfile.failed')), findsOneWidget);
      expect(find.text("Can't reach the server. Check your connection and try again."), findsOneWidget);
      await tester.tap(find.text('Try again'));
      verify(() => bloc.add(const StudentProfileRequested())).called(1);
    });

    testWidgets('says the student could not be found, with no retry', (tester) async {
      await pump(tester, StudentProfileFailed(_failure(404, 'NOT_FOUND')));
      expect(find.byKey(const Key('studentProfile.notFound')), findsOneWidget);
      expect(find.text('This student could not be found.'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('says there is no access, with no retry', (tester) async {
      await pump(tester, StudentProfileFailed(_failure(403, 'FORBIDDEN')));
      expect(find.byKey(const Key('studentProfile.forbidden')), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });
  });

  testWidgets('reads whole at a large text scale on a small phone', (tester) async {
    await pump(tester, const StudentProfileLoaded(_ashaProfile), textScale: 2, size: const Size(320, 640));
    expect(tester.takeException(), isNull);
    // The ID (a token wider than the card in the test font) wraps at a character, as no box could hold it whole.
    expect(clippedParagraphs(tester, unbreakable: 256), isEmpty);
  });

  group('Parent access through the card', () {
    /// Opens the card of the profile and confirms [action].
    Future<void> pumpAndOpen(WidgetTester tester, StudentProfile profile, String action) async {
      await pump(tester, StudentProfileLoaded(profile));
      await tester.tap(find.byKey(const Key('studentAccess.toggle')));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text(action)));
      await tester.pumpAndSettle();
    }

    testWidgets('blocks this student through the repository, and tells the profile of the record it answered', (
      tester,
    ) async {
      when(() => students.block('p1')).thenAnswer((_) async => chitraBlockedRecord);
      await pumpAndOpen(tester, _ashaProfile, 'Block parent access');
      verify(() => students.block('p1')).called(1);
      verifyNever(() => students.unblock(any()));
      verify(() => bloc.add(const StudentProfileRecordChanged(chitraBlockedRecord))).called(1);
    });

    testWidgets('lifts the block of this student through the repository', (tester) async {
      when(() => students.unblock('p3')).thenAnswer((_) async => chitraRecord);
      await pumpAndOpen(tester, const StudentProfile(chitraBlockedRecord), 'Restore parent access');
      verify(() => students.unblock('p3')).called(1);
      verifyNever(() => students.block(any()));
      verify(() => bloc.add(const StudentProfileRecordChanged(chitraRecord))).called(1);
    });

    testWidgets('reads the student again from the API when the access was already as asked, and tells the profile', (
      tester,
    ) async {
      when(
        () => students.block('p1'),
      ).thenThrow(const ApiFailure(statusCode: 409, code: 'INVALID_STATE', message: 'x'));
      when(() => students.student('p1')).thenAnswer((_) async => chitraBlockedRecord);
      await pumpAndOpen(tester, _ashaProfile, 'Block parent access');
      verify(() => students.student('p1')).called(1);
      verify(() => bloc.add(const StudentProfileRecordChanged(chitraBlockedRecord))).called(1);
    });
  });

  group('Parent access', () {
    testWidgets('is on the profile of an active student, with what the access is now', (tester) async {
      await pump(tester, const StudentProfileLoaded(_ashaProfile));
      expect(find.text('Parent access'), findsOneWidget);
      expect(find.text('Parents and guardians can see this child.'), findsOneWidget);
      expect(find.byKey(const Key('studentAccess.toggle')), findsOneWidget);
    });

    testWidgets('is not on the profile of a deactivated student', (tester) async {
      await pump(tester, const StudentProfileLoaded(StudentProfile(balaRecord)));
      expect(find.text('Parent access'), findsNothing);
      expect(find.byKey(const Key('studentAccess.toggle')), findsNothing);
    });
  });

  group('Edit', () {
    /// The profile on a router that has the edit form's location, which closes with [result] (null: backed out).
    Future<List<StudentFormArgs>> pumpWithForm(WidgetTester tester, StudentProfileState state, {bool? result}) async {
      when(() => bloc.state).thenReturn(state);
      final opened = <StudentFormArgs>[];
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => BlocProvider<StudentProfileBloc>.value(value: bloc, child: const StudentProfileView()),
          ),
          GoRoute(
            path: AppRoutes.studentForm,
            builder: (context, routeState) {
              opened.add(routeState.extra! as StudentFormArgs);
              return Scaffold(
                body: TextButton(onPressed: () => context.pop(result), child: const Text('close form')),
              );
            },
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        noPhotos(
          MaterialApp.router(
            theme: AppTheme.light(),
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      return opened;
    }

    testWidgets('opens the edit form of this student, and reads the profile again once it saved', (tester) async {
      final opened = await pumpWithForm(tester, const StudentProfileLoaded(_ashaProfile), result: true);
      await tester.tap(find.byKey(const Key('studentProfile.edit')));
      await tester.pumpAndSettle();
      expect(opened.single.studentId, 'p1');
      expect(opened.single.institutionId, isNull);
      await tester.tap(find.text('close form'));
      await tester.pumpAndSettle();
      verify(() => bloc.add(const StudentProfileRequested())).called(1);
    });

    testWidgets('leaves the profile as it is when the form is backed out of', (tester) async {
      await pumpWithForm(tester, const StudentProfileLoaded(_ashaProfile));
      await tester.tap(find.byKey(const Key('studentProfile.edit')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('close form'));
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('is not offered while the profile loads, once it failed, or for a deactivated student', (
      tester,
    ) async {
      for (final state in <StudentProfileState>[
        const StudentProfileLoading(),
        StudentProfileFailed(_failure(500, 'INTERNAL')),
        const StudentProfileLoaded(StudentProfile(balaRecord)),
      ]) {
        await pumpWithForm(tester, state);
        expect(find.byKey(const Key('studentProfile.edit')), findsNothing, reason: '$state');
      }
    });
  });

  group('Guardians', () {
    const edit = Key('studentProfile.guardian.g1.edit');
    const add = Key('studentProfile.addGuardian');
    Finder card(String id) => find.byKey(ValueKey('studentProfile.guardian.$id'));
    Finder inCard(String id, Finder matching) => find.descendant(of: card(id), matching: matching);
    const removeMini = Key('studentProfile.guardian.g2.remove');

    /// Asha's profile with [count] guardians: the first is her primary.
    StudentProfileState withGuardians(int count) => StudentProfileLoaded(
      StudentProfile(
        StudentModels.record({
          ...studentJson(),
          'guardians': [
            for (var i = 0; i < count; i++)
              {
                'id': 'g$i',
                'firstName': 'Guardian $i',
                'phone': {'countryCode': '91', 'number': '987650000$i'},
                'email': 'guardian$i@example.com',
                'isPrimary': i == 0,
                'isEmergencyContact': false,
                'version': 1,
              },
          ],
        }),
      ),
    );

    testWidgets('each can be edited, and only one who is not the primary can be removed', (tester) async {
      await pump(tester, const StudentProfileLoaded(_ashaProfile));
      expect(find.byKey(edit), findsOneWidget);
      expect(find.byKey(const Key('studentProfile.guardian.g2.edit')), findsOneWidget);
      expect(find.byKey(const Key('studentProfile.guardian.g1.remove')), findsNothing);
      expect(find.byKey(removeMini), findsOneWidget);
      expect(find.byKey(add), findsOneWidget);
    });

    testWidgets('says who cannot sign in yet, and how the primary is changed', (tester) async {
      await pump(tester, const StudentProfileLoaded(_ashaProfile));
      const noLogin = 'No email yet, so they cannot sign in to the app.';
      const keep = 'To remove the primary guardian, first make another guardian the primary.';
      expect(inCard('g2', find.text(noLogin)), findsOneWidget);
      expect(inCard('g1', find.text(noLogin)), findsNothing);
      expect(inCard('g1', find.text(keep)), findsOneWidget);
      expect(inCard('g2', find.text(keep)), findsNothing);
    });

    testWidgets('says nothing about another primary to the only guardian', (tester) async {
      await pump(tester, withGuardians(1));
      expect(find.textContaining('first make another guardian'), findsNothing);
    });

    testWidgets('are only shown for a deactivated student', (tester) async {
      await pump(tester, const StudentProfileLoaded(StudentProfile(balaRecord)));
      expect(card('g3'), findsOneWidget);
      expect(find.byKey(const Key('studentProfile.guardian.g3.edit')), findsNothing);
      expect(find.byKey(add), findsNothing);
      expect(find.textContaining('cannot sign in'), findsNothing);
    });

    testWidgets('a sixth cannot be added, and the profile says why', (tester) async {
      await pump(tester, withGuardians(4), size: const Size(400, 6000));
      expect(tester.widget<AppButton>(find.byKey(add)).onPressed, isNotNull);
      await tester.pumpWidget(const SizedBox());
      await pump(tester, withGuardians(5), size: const Size(400, 6000));
      expect(tester.widget<AppButton>(find.byKey(add)).onPressed, isNull);
      expect(find.text('A student can have at most five guardians.'), findsOneWidget);
    });

    Future<void> remove(WidgetTester tester, {bool confirm = true}) async {
      await tester.tap(find.byKey(removeMini));
      await tester.pumpAndSettle();
      expect(find.text('Remove Mini?'), findsOneWidget);
      await tester.tap(
        find.descendant(of: find.byType(Dialog), matching: find.text(confirm ? 'Remove' : 'Cancel')),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a removal is asked first, then made, said, and the profile read again', (tester) async {
      when(() => students.removeGuardian('g2')).thenAnswer((_) async {});
      await pump(tester, const StudentProfileLoaded(_ashaProfile));
      await remove(tester, confirm: false);
      verifyNever(() => students.removeGuardian(any()));

      await remove(tester);
      verify(() => students.removeGuardian('g2')).called(1);
      expect(find.text('Mini removed'), findsOneWidget);
      verify(() => bloc.add(const StudentProfileRequested())).called(1);
    });

    for (final (status, code, words) in [
      (422, 'PRIMARY_GUARDIAN_REQUIRED', 'This is the primary guardian. Make another guardian the primary first.'),
      (404, 'NOT_FOUND', 'This guardian or student is no longer available.'),
      (403, 'FORBIDDEN', "You don't have access to this."),
      // A removal that got no answer, or failed in the server, can have gone through.
      (500, 'INTERNAL_ERROR', 'server words'),
      (0, ApiFailure.networkError, "Can't reach the server. Check your connection and try again."),
    ]) {
      testWidgets('a removal refused with $code says so, and the profile is read again', (tester) async {
        when(() => students.removeGuardian('g2')).thenThrow(_failure(status, code));
        await pump(tester, const StudentProfileLoaded(_ashaProfile));
        await remove(tester);
        expect(find.text(words), findsOneWidget);
        verify(() => bloc.add(const StudentProfileRequested())).called(1);
      });
    }

    testWidgets('while a removal is out, nothing else is offered, and its own card shows it', (tester) async {
      final answer = Completer<void>();
      when(() => students.removeGuardian('g1')).thenAnswer((_) => answer.future);
      await pump(tester, withGuardians(3), size: const Size(400, 6000));
      AppButton button(String key) => tester.widget<AppButton>(find.byKey(Key(key)));
      await tester.tap(find.byKey(const Key('studentProfile.guardian.g1.remove')));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Remove')));
      // The spinner never settles.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      for (final key in [
        'studentProfile.guardian.g0.edit',
        'studentProfile.guardian.g1.edit',
        'studentProfile.guardian.g1.remove',
        'studentProfile.guardian.g2.remove',
        'studentProfile.addGuardian',
      ]) {
        expect(button(key).onPressed, isNull, reason: key);
      }
      expect(button('studentProfile.guardian.g1.remove').loading, isTrue);
      expect(button('studentProfile.guardian.g2.remove').loading, isFalse);
      answer.complete();
      await tester.pumpAndSettle();
      expect(button('studentProfile.guardian.g2.remove').onPressed, isNotNull);
    });

    /// The profile on a router that has the guardian form's location, which closes with [result] (null: backed out).
    Future<List<GuardianFormArgs>> pumpWithForm(WidgetTester tester, {bool? result}) async {
      tester.view
        ..physicalSize = const Size(400, 3000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      when(() => bloc.state).thenReturn(const StudentProfileLoaded(_ashaProfile));
      final opened = <GuardianFormArgs>[];
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => BlocProvider<StudentProfileBloc>.value(value: bloc, child: const StudentProfileView()),
          ),
          GoRoute(
            path: AppRoutes.studentGuardian,
            builder: (context, routeState) {
              opened.add(routeState.extra! as GuardianFormArgs);
              return Scaffold(
                body: TextButton(onPressed: () => context.pop(result), child: const Text('close form')),
              );
            },
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        noPhotos(
          MaterialApp.router(
            theme: AppTheme.light(),
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      return opened;
    }

    testWidgets('Edit and Add open the form for this student, and a save reads the profile again', (tester) async {
      final opened = await pumpWithForm(tester, result: true);
      for (final button in [edit, add]) {
        await tester.tap(find.byKey(button));
        await tester.pumpAndSettle();
        await tester.tap(find.text('close form'));
        await tester.pumpAndSettle();
      }
      expect(opened.map((args) => [args.studentId, args.guardianId]), [
        ['p1', 'g1'],
        ['p1', null],
      ]);
      verify(() => bloc.add(const StudentProfileRequested())).called(2);
    });

    testWidgets('leaves the profile as it is when the form is backed out of', (tester) async {
      await pumpWithForm(tester);
      await tester.tap(find.byKey(edit));
      await tester.pumpAndSettle();
      await tester.tap(find.text('close form'));
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(any()));
    });
  });

  group('Notify', () {
    testWidgets('writes to this student once the profile is read', (tester) async {
      when(() => bloc.state).thenReturn(const StudentProfileLoaded(_ashaProfile));
      final opened = await pumpWithSendRoute(
        tester,
        home: BlocProvider<StudentProfileBloc>.value(value: bloc, child: const StudentProfileView()),
      );
      await tester.tap(find.byKey(const Key('studentProfile.notify')));
      await tester.pumpAndSettle();
      expect(opened.single, const NotifyTarget.student(id: 'p1', name: 'Asha Rao'));
    });

    testWidgets('is not offered while the profile loads', (tester) async {
      when(() => bloc.state).thenReturn(const StudentProfileLoading());
      await pumpWithSendRoute(
        tester,
        home: BlocProvider<StudentProfileBloc>.value(value: bloc, child: const StudentProfileView()),
      );
      expect(find.byKey(const Key('studentProfile.notify')), findsNothing);
    });
  });

  // Last in the file: loadAppFont keeps the real font for every test after it.
  testWidgets('a 50-character ID wraps, centred, at 300% text on a 320 px phone, at the size chosen', (tester) async {
    await loadAppFont();
    final id = 'ADM-2026-27-${'0' * 36}';
    expect(id, hasLength(48));
    await pump(
      tester,
      StudentProfileLoaded(
        StudentProfile(
          StudentModels.record({...studentJson(), 'admissionNo': id}),
        ),
      ),
      textScale: 3,
      size: const Size(320, 3000),
    );
    expect(tester.takeException(), isNull);
    final line = find.text('ID $id');
    expect(find.ancestor(of: line, matching: find.byType(FittedBox)), findsNothing);
    expect(tester.getSize(line).width, lessThanOrEqualTo(320 - 32 - 32), reason: 'wrapped inside the card');
    // At 3x a 13 px line is 39 px: more than one line of it is taller than a shrunk one.
    expect(tester.getSize(line).height, greaterThan(2 * 39));
    expect(clippedParagraphs(tester, unbreakable: 100), isEmpty);
  });

  testWidgets('the guardian cards and their buttons fit at 200% text on a 320 px phone', (tester) async {
    await loadAppFont();
    await pump(tester, const StudentProfileLoaded(_ashaProfile), textScale: 2, size: const Size(320, 8000));
    expect(tester.takeException(), isNull);
    for (final id in ['g1', 'g2']) {
      expect(
        clippedParagraphs(tester, within: find.byKey(ValueKey('studentProfile.guardian.$id')), unbreakable: 320 - 64),
        isEmpty,
      );
    }
  });
}
