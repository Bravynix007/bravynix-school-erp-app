import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/model/phone.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/features/admissions/domain/admissions_repository.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/bloc/enquiry_bloc.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiry_form_page.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiry_page.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/files/domain/file_opening.dart';
import 'package:bravynix_school_erp/features/students/domain/student_prefill.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_form_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/admissions.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

class _MockSessionBloc extends MockBloc<SessionEvent, SessionState> implements SessionBloc;

const _prefill = StudentPrefill(
  fromEnquiryId: 'q2',
  firstName: 'Bala',
  mobile: Phone(countryCode: '91', number: '9000000001'),
  academicYearId: 'y1',
  classId: 'k1',
);

void main() {
  late MockAdmissionsRepository admissions;
  late MockFileOpening opening;

  setUpAll(() => registerFallbackValue(Uri()));
  setUp(() {
    admissions = MockAdmissionsRepository();
    opening = MockFileOpening();
    when(() => opening.open(any())).thenAnswer((_) async => true);
  });

  /// The enquiry on a router that has the screens it opens, and what each was given and closed with.
  Future<Map<String, Object?>> pump(
    WidgetTester tester, {
    bool canManage = true,
    String id = 'q1',
    Object? followUpResult = true,
    Object? formResult = true,
    Object? studentResult = true,
    double textScale = 1,
    Size size = const Size(400, 1400),
  }) async {
    final opened = <String, Object?>{};
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    TextButton closer(BuildContext context, Object? result) =>
        TextButton(onPressed: () => context.pop(result), child: const Text('close'));
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => BlocProvider(
            create: (_) => EnquiryBloc(admissions, id)..add(const EnquiryStarted()),
            child: EnquiryView(canManage: canManage, opening: opening),
          ),
        ),
        GoRoute(
          path: AppRoutes.enquiryFollowUp,
          builder: (context, state) {
            opened['followUp'] = state.extra;
            return closer(context, followUpResult);
          },
        ),
        GoRoute(
          path: AppRoutes.enquiryForm,
          builder: (context, state) {
            opened['form'] = state.extra;
            return closer(context, formResult);
          },
        ),
        GoRoute(
          path: AppRoutes.studentForm,
          builder: (context, state) {
            opened['student'] = state.extra;
            return closer(context, studentResult);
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
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return opened;
  }

  void reads(Enquiry row, {String id = 'q1'}) => when(() => admissions.enquiry(id)).thenAnswer((_) async => row);

  testWidgets('shows the day to follow up while the enquiry is open', (tester) async {
    reads(enquiry());
    await pump(tester);
    expect(find.text('Follow up on 20-12-2026'), findsOneWidget);
    expect(find.text('20-12-2026'), findsOneWidget);
  });

  testWidgets('shows the enquiry: who, where it stands, how to reach them, the parents and the follow-up', (
    tester,
  ) async {
    reads(fullEnquiry, id: 'q2');
    await pump(tester, id: 'q2');
    expect(find.text('Bala Kumar'), findsOneWidget);
    expect(find.text('Class 1 · ENQ/2026-27/0002'), findsOneWidget);
    expect(find.text('Admitted'), findsOneWidget);
    // Admitted: the server keeps the date it had, but there is nothing left to follow up.
    expect(find.textContaining('Follow up on'), findsNothing);
    expect(find.text('22-12-2026'), findsNothing);
    for (final text in [
      '+91 9000000001',
      'bala@example.com',
      '9000000004',
      'Male',
      '09-03-2021',
      '12 Park Road',
      'Little Stars',
      'Kumar S',
      'Lata K',
      'Engineer',
      'Teacher',
      'Reference',
      'Mr Rao',
      'Kavya Nair',
      'Wants the morning bus',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('leaves out what the enquiry does not hold, the parents among it', (tester) async {
    reads(enquiry());
    await pump(tester);
    expect(find.text('Asha Rao'), findsOneWidget);
    expect(find.text('Parents'), findsNothing);
    expect(find.text("Father's name"), findsNothing);
    expect(find.text('Residential address'), findsNothing);
  });

  testWidgets('Call and WhatsApp hand the number to the phone, and say it when the phone cannot open it', (
    tester,
  ) async {
    reads(enquiry());
    await pump(tester);
    await tester.tap(find.byKey(const Key('enquiry.call')));
    await tester.pump();
    verify(() => opening.open(Uri.parse('tel:+919876543210'))).called(1);
    await tester.tap(find.byKey(const Key('enquiry.whatsapp')));
    await tester.pump();
    verify(() => opening.open(Uri.parse('https://wa.me/919876543210'))).called(1);
    when(() => opening.open(any())).thenAnswer((_) async => false);
    await tester.tap(find.byKey(const Key('enquiry.call')));
    await tester.pump();
    await tester.pump();
    expect(find.text('This phone could not open that. The number is +91 9876543210.'), findsOneWidget);
  });

  group('Record follow-up', () {
    testWidgets('opens the follow-up form on this enquiry, and reads it again once one was recorded', (tester) async {
      reads(enquiry());
      final opened = await pump(tester);
      clearInteractions(admissions);
      await tester.tap(find.byKey(const Key('enquiry.followUp')));
      await tester.pumpAndSettle();
      expect(opened['followUp'], enquiry());
      await tester.tap(find.text('close'));
      await tester.pumpAndSettle();
      verify(() => admissions.enquiry('q1')).called(1);
    });

    testWidgets('a form backed out of leaves the enquiry as it is', (tester) async {
      reads(enquiry());
      await pump(tester, followUpResult: null);
      clearInteractions(admissions);
      await tester.tap(find.byKey(const Key('enquiry.followUp')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('close'));
      await tester.pumpAndSettle();
      verifyNever(() => admissions.enquiry(any()));
    });

    testWidgets('a teacher may record one but not change or convert the enquiry', (tester) async {
      reads(enquiry(status: EnquiryStatus.admitted, canConvert: true));
      await pump(tester, canManage: false);
      expect(find.byKey(const Key('enquiry.followUp')), findsOneWidget);
      expect(find.byKey(const Key('enquiry.edit')), findsNothing);
      expect(find.byKey(const Key('enquiry.convert')), findsNothing);
    });
  });

  group('Edit', () {
    testWidgets('opens the enquiry form for its Institution, and reads the enquiry again once saved', (tester) async {
      reads(enquiry());
      final opened = await pump(tester);
      clearInteractions(admissions);
      await tester.tap(find.byKey(const Key('enquiry.edit')));
      await tester.pumpAndSettle();
      final args = opened['form']! as EnquiryFormArgs;
      expect([args.institutionId, args.enquiry], ['i1', enquiry()]);
      await tester.tap(find.text('close'));
      await tester.pumpAndSettle();
      verify(() => admissions.enquiry('q1')).called(1);
    });
  });

  group('Convert to student', () {
    final admitted = enquiry(id: 'q2', status: EnquiryStatus.admitted, canConvert: true);

    testWidgets('is offered to an Owner or Admin once the enquiry is Admitted, and not before', (tester) async {
      reads(enquiry());
      await pump(tester);
      expect(find.byKey(const Key('enquiry.convert')), findsNothing);
    });

    testWidgets('reads the draft, opens the Add Student form with it, and reads the enquiry again once converted', (
      tester,
    ) async {
      reads(admitted, id: 'q2');
      when(() => admissions.studentDraft('q2')).thenAnswer((_) async => _prefill);
      final opened = await pump(tester, id: 'q2');
      clearInteractions(admissions);
      await tester.tap(find.byKey(const Key('enquiry.convert')));
      await tester.pumpAndSettle();
      final args = opened['student']! as StudentFormArgs;
      expect([args.institutionId, args.studentId, args.prefill], ['i1', null, _prefill]);
      await tester.tap(find.text('close'));
      await tester.pumpAndSettle();
      verify(() => admissions.enquiry('q2')).called(1);
    });

    testWidgets('a form backed out of leaves the enquiry as it is', (tester) async {
      reads(admitted, id: 'q2');
      when(() => admissions.studentDraft('q2')).thenAnswer((_) async => _prefill);
      await pump(tester, id: 'q2', studentResult: null);
      clearInteractions(admissions);
      await tester.tap(find.byKey(const Key('enquiry.convert')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('close'));
      await tester.pumpAndSettle();
      verifyNever(() => admissions.enquiry(any()));
    });

    testWidgets('says why the draft was refused, and offers to read the enquiry again', (tester) async {
      reads(admitted, id: 'q2');
      when(
        () => admissions.studentDraft('q2'),
      ).thenThrow(const ApiFailure(statusCode: 409, code: 'ENQUIRY_ALREADY_CONVERTED', message: 'x'));
      final opened = await pump(tester, id: 'q2');
      await tester.tap(find.byKey(const Key('enquiry.convert')));
      await tester.pumpAndSettle();
      expect(opened, isEmpty);
      expect(find.byKey(const Key('enquiry.error')), findsOneWidget);
      expect(find.textContaining('already became a student'), findsOneWidget);
      reads(
        enquiry(id: 'q2', status: EnquiryStatus.admitted, convertedStudentId: 's1'),
        id: 'q2',
      );
      await tester.tap(find.byKey(const Key('enquiry.reload')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('enquiry.converted')), findsOneWidget);
      expect(find.byKey(const Key('enquiry.error')), findsNothing);
    });

    testWidgets('says that only an Admitted enquiry can be converted when the API refuses it', (tester) async {
      reads(admitted, id: 'q2');
      when(
        () => admissions.studentDraft('q2'),
      ).thenThrow(const ApiFailure(statusCode: 422, code: 'ENQUIRY_NOT_ADMITTED', message: 'x'));
      await pump(tester, id: 'q2');
      await tester.tap(find.byKey(const Key('enquiry.convert')));
      await tester.pumpAndSettle();
      expect(find.text('Only an enquiry marked Admitted can be converted to a student.'), findsOneWidget);
    });

    testWidgets('an enquiry that already became a student says so and offers no change', (tester) async {
      reads(enquiry(status: EnquiryStatus.admitted, convertedStudentId: 's1'));
      await pump(tester);
      expect(find.text('This enquiry became a student.'), findsOneWidget);
      for (final key in ['followUp', 'convert', 'edit']) {
        expect(find.byKey(Key('enquiry.$key')), findsNothing, reason: key);
      }
    });
  });

  group('the page works out what a person may do from their role', () {
    tearDown(getIt.reset);

    for (final (role, manages) in [
      (RoleCode.societyOwner, true),
      (RoleCode.institutionAdmin, true),
      (RoleCode.teacherStaff, false),
    ]) {
      testWidgets('${manages ? 'lets' : 'does not let'} ${role.name} change and convert it', (tester) async {
        reads(enquiry(status: EnquiryStatus.admitted, canConvert: true));
        tester.view
          ..physicalSize = const Size(400, 1400)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        getIt
          ..registerSingleton<AdmissionsRepository>(admissions)
          ..registerSingleton<FileOpening>(opening);
        final session = _MockSessionBloc();
        final active = AuthContext(role: role, societyId: 's1', societyName: 'Sunrise Education Trust');
        when(() => session.state).thenReturn(
          SessionAuthenticated(AuthSession(person: testPerson, contexts: [active], activeContext: active)),
        );
        await tester.pumpApp(
          BlocProvider<SessionBloc>.value(
            value: session,
            child: const EnquiryPage(id: 'q1'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('enquiry.followUp')), findsOneWidget);
        expect(find.byKey(const Key('enquiry.edit')), manages ? findsOneWidget : findsNothing);
        expect(find.byKey(const Key('enquiry.convert')), manages ? findsOneWidget : findsNothing);
      });
    }
  });

  group('when it cannot be read', () {
    testWidgets('offers Try again', (tester) async {
      var calls = 0;
      when(() => admissions.enquiry('q1')).thenAnswer((_) async {
        if (calls++ == 0) throw const ApiFailure.network();
        return enquiry();
      });
      await pump(tester);
      expect(find.byKey(const Key('enquiry.failed')), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Asha Rao'), findsOneWidget);
    });

    testWidgets('says that the enquiry is gone, or out of reach', (tester) async {
      when(
        () => admissions.enquiry('q1'),
      ).thenThrow(const ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x'));
      await pump(tester);
      expect(find.byKey(const Key('enquiry.notFound')), findsOneWidget);
      expect(find.byKey(const Key('enquiry.followUp')), findsNothing);
    });

    testWidgets('says plainly when the person may not see it', (tester) async {
      when(
        () => admissions.enquiry('q1'),
      ).thenThrow(const ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x'));
      await pump(tester);
      expect(find.byKey(const Key('enquiry.forbidden')), findsOneWidget);
    });
  });

  testWidgets('keeps every word readable at a large text scale on a small phone', (tester) async {
    reads(fullEnquiry, id: 'q2');
    await pump(tester, id: 'q2', textScale: 2, size: const Size(320, 3000));
    expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
  });

  testWidgets('keeps the words of Call and WhatsApp whole at four times the text size', (tester) async {
    reads(fullEnquiry, id: 'q2');
    await pump(tester, id: 'q2', textScale: 4, size: const Size(320, 6000));
    for (final button in ['call', 'whatsapp']) {
      expect(clippedParagraphs(tester, within: find.byKey(Key('enquiry.$button'))), isEmpty, reason: button);
    }
  });
}
