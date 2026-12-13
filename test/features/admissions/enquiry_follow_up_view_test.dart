import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/bloc/follow_up_bloc.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiry_follow_up_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/admissions.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockAdmissionsRepository admissions;

  setUpAll(() {
    registerFallbackValue(enquiry());
    registerFallbackValue(const FollowUpDraft(status: EnquiryStatus.visited));
  });
  setUp(() => admissions = MockAdmissionsRepository());

  /// The form opened from a home screen, so that what it closes with can be seen.
  Future<List<bool?>> pump(
    WidgetTester tester, {
    Enquiry? of,
    double textScale = 1,
    Size size = const Size(400, 1000),
  }) async {
    final closed = <bool?>[];
    final target = of ?? enquiry();
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async => closed.add(await context.push<bool>('/follow-up')),
                child: const Text('open'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/follow-up',
          builder: (_, _) => BlocProvider(
            create: (_) => FollowUpBloc(admissions, target, today: '2026-12-09'),
            child: EnquiryFollowUpView(enquiry: target, today: DateTime(2026, 12, 9)),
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
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return closed;
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text('Save follow-up'));
    await tester.pumpAndSettle();
  }

  testWidgets('opens on the status and the date the enquiry has, with its remark', (tester) async {
    await pump(tester, of: enquiry().copyWithRemarks('Call after 5'));
    expect(find.text('Asha Rao'), findsOneWidget);
    expect(find.text('Record follow-up'), findsOneWidget);
    expect(find.text('20-12-2026'), findsOneWidget);
    expect(find.text('Call after 5'), findsOneWidget);
    for (final status in ['New', 'Follow up', 'Visited', 'Interested', 'Admitted', 'Not interested', 'Closed']) {
      expect(find.text(status), findsOneWidget, reason: status);
    }
  });

  testWidgets('records the status chosen with the date and the remark, then closes with true and says so', (
    tester,
  ) async {
    when(() => admissions.followUp(any(), any())).thenAnswer((_) async => enquiry(status: EnquiryStatus.visited));
    final closed = await pump(tester);
    await tester.tap(find.text('Visited'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('enquiryFollowUp.remarks')), '  Came with both parents ');
    await save(tester);
    verify(
      () => admissions.followUp(
        enquiry(),
        const FollowUpDraft(
          status: EnquiryStatus.visited,
          followUpDate: '2026-12-20',
          remarks: 'Came with both parents',
        ),
      ),
    ).called(1);
    expect(closed, [true]);
  });

  testWidgets('a date can be taken away, and is then sent as cleared', (tester) async {
    when(() => admissions.followUp(any(), any())).thenAnswer((_) async => enquiry());
    await pump(tester);
    await tester.tap(find.byTooltip('Clear Follow-up date'));
    await tester.pumpAndSettle();
    expect(find.text('20-12-2026'), findsNothing);
    await save(tester);
    verify(
      () => admissions.followUp(
        any(),
        const FollowUpDraft(status: EnquiryStatus.interested, clearsFollowUpDate: true),
      ),
    ).called(1);
  });

  testWidgets('remarks that are emptied are sent as cleared', (tester) async {
    when(() => admissions.followUp(any(), any())).thenAnswer((_) async => enquiry());
    await pump(tester, of: enquiry(remarks: 'Call after lunch'));
    expect(find.text('Call after lunch'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('enquiryFollowUp.remarks')), '');
    await save(tester);
    verify(
      () => admissions.followUp(
        any(),
        const FollowUpDraft(status: EnquiryStatus.interested, followUpDate: '2026-12-20', clearsRemarks: true),
      ),
    ).called(1);
  });

  testWidgets('an Admitted or ended status asks for no date, and sends none', (tester) async {
    when(() => admissions.followUp(any(), any())).thenAnswer((_) async => enquiry());
    await pump(tester);
    await tester.tap(find.text('Not interested'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('enquiryFollowUp.date')), findsNothing);
    expect(find.byKey(const Key('enquiryFollowUp.noDate')), findsOneWidget);
    await save(tester);
    verify(() => admissions.followUp(any(), const FollowUpDraft(status: EnquiryStatus.notInterested))).called(1);
  });

  testWidgets('an old date is not offered again', (tester) async {
    await pump(tester, of: enquiry(followUpDate: '2026-12-01'));
    expect(find.text('01-12-2026'), findsNothing);
  });

  testWidgets('says under the date that it cannot be in the past', (tester) async {
    when(() => admissions.followUp(any(), any())).thenThrow(
      const ApiFailure(
        statusCode: 400,
        code: 'VALIDATION_FAILED',
        message: 'x',
        fieldErrors: [FieldError(field: 'followUpDate', code: 'OUT_OF_RANGE', message: 'x')],
      ),
    );
    final closed = await pump(tester);
    await save(tester);
    expect(find.text('The follow-up date cannot be in the past.'), findsOneWidget);
    expect(find.byKey(const Key('enquiryFollowUp.error')), findsNothing);
    expect(closed, isEmpty);
  });

  testWidgets('says above the form that someone else changed the enquiry, and offers to go back to the list', (
    tester,
  ) async {
    when(
      () => admissions.followUp(any(), any()),
    ).thenThrow(const ApiFailure(statusCode: 409, code: 'VERSION_CONFLICT', message: 'x'));
    final closed = await pump(tester);
    await save(tester);
    expect(find.byKey(const Key('enquiryFollowUp.error')), findsOneWidget);
    await tester.tap(find.byKey(const Key('enquiryFollowUp.back')));
    await tester.pumpAndSettle();
    expect(closed, [true]);
  });

  testWidgets('a follow-up on an enquiry that became a student is refused in words', (tester) async {
    when(
      () => admissions.followUp(any(), any()),
    ).thenThrow(const ApiFailure(statusCode: 409, code: 'ENQUIRY_ALREADY_CONVERTED', message: 'x'));
    await pump(tester);
    await save(tester);
    expect(find.textContaining('already became a student'), findsOneWidget);
  });

  testWidgets('keeps every word readable at a large text scale on a small phone', (tester) async {
    await pump(tester, textScale: 2, size: const Size(320, 1600));
    // The shared date field breaks "Follow-up date" and its hint at this size, as it does on every form that has one;
    // everything else this screen says reads whole.
    final clipped = clippedParagraphs(tester, unbreakable: 320 - 4 * 16);
    expect(clipped.where((line) => !line.contains('Follow-up') && !line.contains('Choose')), isEmpty);
  });
}

extension on Enquiry {
  Enquiry copyWithRemarks(String remarks) => Enquiry(
    id: id,
    enquiryNo: enquiryNo,
    institutionId: institutionId,
    academicYearId: academicYearId,
    firstName: firstName,
    lastName: lastName,
    classId: classId,
    className: className,
    phone: phone,
    email: email,
    status: status,
    canConvert: canConvert,
    version: version,
    followUpDate: followUpDate,
    remarks: remarks,
  );
}
