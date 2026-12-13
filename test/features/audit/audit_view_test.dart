import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/storage/institution_choice_store.dart';
import 'package:bravynix_school_erp/features/audit/domain/audit_entry.dart';
import 'package:bravynix_school_erp/features/audit/domain/audit_repository.dart';
import 'package:bravynix_school_erp/features/audit/presentation/view/audit_page.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institutions_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/audit.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/institutions.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

final _someDay = DateTime.utc(2026, 12, 10, 4, 45);

void main() {
  late MockAuditRepository audit;
  late MockInstitutionsRepository institutions;

  setUpAll(() => registerFallbackValue(const AuditFilter()));

  setUp(() {
    audit = MockAuditRepository();
    institutions = MockInstitutionsRepository();
    when(institutions.institutions).thenAnswer(
      (_) async => [summary(), summary(id: 'i2', code: 'LVS', name: 'Lake View School')],
    );
    getIt
      ..registerSingleton<AuditRepository>(audit)
      ..registerSingleton<InstitutionsRepository>(institutions)
      ..registerSingleton<InstitutionChoiceStore>(InMemoryInstitutionChoiceStore());
  });
  tearDown(getIt.reset);

  void answers(List<AuditEntry> entries, {String? nextCursor}) =>
      when(() => audit.entries(any(), cursor: any(named: 'cursor'))).thenAnswer(
        (_) async => AuditEntriesPage(entries, nextCursor: nextCursor),
      );

  Future<void> pump(WidgetTester tester, {double textScale = 1}) async {
    await tester.pumpAppScaled(const AuditPage(), textScale: textScale, size: const Size(320, 1400));
    await tester.pumpAndSettle();
  }

  testWidgets('lists the entries: what, who and their role, when in India time, and how it ended', (tester) async {
    answers([
      auditEntry(),
      auditEntry(id: 'a2', action: 'owner.add', outcome: AuditOutcome.denied, roleCode: 1, viaSupportAccess: true),
    ]);
    await pump(tester);
    expect(find.text('Student update'), findsOneWidget);
    expect(find.text('Meera Iyer · Institution Admin'), findsOneWidget);
    expect(find.text('10-12-2026 10:15'), findsNWidgets(2));
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Owner add'), findsOneWidget);
    expect(find.text('Denied'), findsOneWidget);
    expect(find.text('Support access'), findsOneWidget);
    verify(() => audit.entries(const AuditFilter())).called(1);
  });

  testWidgets('says so when nothing is logged', (tester) async {
    answers([]);
    await pump(tester);
    expect(find.text('Nothing logged'), findsOneWidget);
  });

  testWidgets('says why the log could not be read, and reads it again on Try again', (tester) async {
    when(() => audit.entries(any(), cursor: any(named: 'cursor'))).thenThrow(const ApiFailure.network());
    await pump(tester);
    expect(find.byKey(const Key('audit.failed')), findsOneWidget);
    answers([auditEntry()]);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Student update'), findsOneWidget);
  });

  testWidgets('says the log is not for this role on a 403', (tester) async {
    when(() => audit.entries(any(), cursor: any(named: 'cursor'))).thenThrow(
      const ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x'),
    );
    await pump(tester);
    expect(find.byKey(const Key('audit.forbidden')), findsOneWidget);
  });

  testWidgets('Load more adds the next page with its cursor, and goes when there is no more', (tester) async {
    when(() => audit.entries(any())).thenAnswer((_) async => AuditEntriesPage([auditEntry()], nextCursor: 'c2'));
    when(() => audit.entries(any(), cursor: 'c2')).thenAnswer(
      (_) async => AuditEntriesPage([auditEntry(id: 'a2', action: 'fee.cancel')]),
    );
    await pump(tester);
    await tester.tap(find.byKey(const Key('audit.more')));
    await tester.pumpAndSettle();
    expect(find.text('Student update'), findsOneWidget);
    expect(find.text('Fee cancel'), findsOneWidget);
    expect(find.byKey(const Key('audit.more')), findsNothing);
  });

  testWidgets('a Load more that fails says why and offers Try again, keeping the entries', (tester) async {
    when(() => audit.entries(any())).thenAnswer((_) async => AuditEntriesPage([auditEntry()], nextCursor: 'c2'));
    when(() => audit.entries(any(), cursor: 'c2')).thenThrow(const ApiFailure.network());
    await pump(tester);
    await tester.tap(find.byKey(const Key('audit.more')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('audit.moreFailed')), findsOneWidget);
    expect(find.text('Student update'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  group('the filters', () {
    testWidgets('an Institution chosen narrows the log, and Clear filters takes it away', (tester) async {
      answers([auditEntry()]);
      await pump(tester);
      await tester.tap(find.text('Institution'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('audit.institution.option.i2')));
      await tester.pumpAndSettle();
      verify(() => audit.entries(const AuditFilter(institutionId: 'i2'))).called(1);
      await tester.tap(find.text('Clear filters'));
      await tester.pumpAndSettle();
      verify(() => audit.entries(const AuditFilter())).called(2);
    });

    testWidgets('Try again after a failed read keeps the filter chosen', (tester) async {
      answers([auditEntry()]);
      await pump(tester);
      when(() => audit.entries(const AuditFilter(institutionId: 'i2'))).thenThrow(const ApiFailure.network());
      await tester.tap(find.text('Institution'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('audit.institution.option.i2')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('audit.failed')), findsOneWidget);
      when(() => audit.entries(const AuditFilter(institutionId: 'i2')))
          .thenAnswer((_) async => AuditEntriesPage([auditEntry(id: 'a7', action: 'fee.cancel')]));
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Fee cancel'), findsOneWidget);
      verify(() => audit.entries(const AuditFilter(institutionId: 'i2'))).called(2);
    });

    testWidgets('the first-day calendar stops at the last day chosen', (tester) async {
      answers([auditEntry()]);
      await pump(tester);
      await tester.tap(find.text('To'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('From'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('16'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      final filters = verify(() => audit.entries(captureAny(), cursor: any(named: 'cursor'))).captured;
      expect((filters.last as AuditFilter).from, isNot(endsWith('-16')));
    });

    testWidgets('with one Institution there is no Institution filter', (tester) async {
      when(institutions.institutions).thenAnswer((_) async => [summary()]);
      answers([auditEntry()]);
      await pump(tester);
      expect(find.text('Institution'), findsNothing);
      expect(find.text('From'), findsOneWidget);
    });

    testWidgets('a first day chosen narrows the log from that day', (tester) async {
      answers([auditEntry()]);
      await pump(tester);
      await tester.tap(find.text('From'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      final filter =
          verify(() => audit.entries(captureAny(), cursor: any(named: 'cursor'))).captured.last as AuditFilter;
      expect(filter.from, endsWith('-15'));
      expect(filter.to, isNull);
    });

    testWidgets('a last day chosen narrows the log up to that day', (tester) async {
      answers([auditEntry()]);
      await pump(tester);
      await tester.tap(find.text('To'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      final filter =
          verify(() => audit.entries(captureAny(), cursor: any(named: 'cursor'))).captured.last as AuditFilter;
      expect(filter.to, endsWith('-15'));
      expect(filter.from, isNull);
    });
  });

  group('one entry', () {
    testWidgets('opens in full: the action, who, when, the record, and each field before and after', (tester) async {
      answers([auditEntry(outcome: AuditOutcome.failed)]);
      await pump(tester);
      await tester.tap(find.byKey(const ValueKey('audit.entry.a1')));
      await tester.pumpAndSettle();
      expect(find.text('Audit entry'), findsOneWidget);
      expect(find.text('Student update (student.update)'), findsOneWidget);
      expect(find.text('Not allowed'), findsOneWidget);
      expect(find.text('req-9'), findsOneWidget);
      expect(find.text('student st1'), findsOneWidget);
      expect(find.text('Before: Asha'), findsOneWidget);
      expect(find.text('After: Asha K'), findsOneWidget);
      // A number, a list and a field that was not there before.
      expect(find.text('Before: 4'), findsOneWidget);
      expect(find.text('After: ["a"]'), findsOneWidget);
      expect(find.text('After: empty'), findsOneWidget);
      expect(find.text('Before: empty'), findsNothing);
    });

    testWidgets('names the support access of a Super Admin who acted in the Society', (tester) async {
      answers([auditEntry(roleCode: 1, viaSupportAccess: true)]);
      await pump(tester);
      await tester.tap(find.byKey(const ValueKey('audit.entry.a1')));
      await tester.pumpAndSettle();
      expect(find.text('Meera Iyer · Super Admin, with support access'), findsOneWidget);
    });

    testWidgets('opens an entry no person made, with no record and no request ID', (tester) async {
      answers([
        AuditEntry(
          id: 'a4',
          createdAt: _someDay,
          actor: const AuditActor(),
          action: 'import.finished',
          outcome: AuditOutcome.success,
        ),
      ]);
      await pump(tester);
      expect(find.text('System'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('audit.entry.a4')));
      await tester.pumpAndSettle();
      expect(find.text('Import finished (import.finished)'), findsOneWidget);
      expect(find.text('Record'), findsNothing);
      expect(find.text('Request'), findsNothing);
      expect(find.text('No values were recorded for this entry.'), findsOneWidget);
    });

    testWidgets('names a person with no kept name Unnamed, not System', (tester) async {
      answers([
        AuditEntry(
          id: 'a5',
          createdAt: _someDay,
          actor: const AuditActor(userId: 'u9', roleCode: 2),
          action: 'auth.login',
          outcome: AuditOutcome.success,
        ),
      ]);
      await pump(tester);
      expect(find.text('Unnamed · Society Owner'), findsOneWidget);
      expect(find.textContaining('System'), findsNothing);
    });

    testWidgets('says so when an entry holds no values', (tester) async {
      answers([
        AuditEntry(
          id: 'a3',
          createdAt: _someDay,
          actor: const AuditActor(displayName: 'Meera Iyer'),
          action: 'auth.login',
          entityType: 'session',
          outcome: AuditOutcome.success,
          requestId: 'req-1',
        ),
      ]);
      await pump(tester);
      await tester.tap(find.byKey(const ValueKey('audit.entry.a3')));
      await tester.pumpAndSettle();
      expect(find.text('No values were recorded for this entry.'), findsOneWidget);
    });
  });

  testWidgets('keeps every word readable at a large text scale', (tester) async {
    answers([
      auditEntry(),
      auditEntry(id: 'a2', outcome: AuditOutcome.denied, roleCode: 1, viaSupportAccess: true),
    ], nextCursor: 'c2');
    await pump(tester, textScale: 2);
    expect(tester.takeException(), isNull);
    expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
    await tester.tap(find.byKey(const ValueKey('audit.entry.a1')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
  });
}
