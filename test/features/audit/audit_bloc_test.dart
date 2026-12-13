import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/audit/domain/audit_entry.dart';
import 'package:bravynix_school_erp/features/audit/presentation/bloc/audit_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/audit.dart';
import '../../helpers/mocks.dart';

void main() {
  const offline = ApiFailure.network();
  const filter = AuditFilter(institutionId: 'i1', from: '2026-12-01');
  late MockAuditRepository audit;

  setUpAll(() => registerFallbackValue(const AuditFilter()));
  setUp(() => audit = MockAuditRepository());

  group('AuditBloc', () {
    blocTest<AuditBloc, AuditState>(
      'reads the first page for the filter',
      build: () {
        when(() => audit.entries(filter)).thenAnswer((_) async => AuditEntriesPage([auditEntry()], nextCursor: 'c2'));
        return AuditBloc(audit);
      },
      act: (bloc) => bloc.add(const AuditRequested(filter)),
      expect: () => [
        const AuditLoading(filter),
        AuditLoaded(filter, [auditEntry()], nextCursor: 'c2'),
      ],
    );

    blocTest<AuditBloc, AuditState>(
      'says why the first page could not be read',
      build: () {
        when(() => audit.entries(any())).thenThrow(offline);
        return AuditBloc(audit);
      },
      act: (bloc) => bloc.add(const AuditRequested(filter)),
      expect: () => [const AuditLoading(filter), const AuditFailed(filter, offline)],
    );

    blocTest<AuditBloc, AuditState>(
      'loads more with the cursor and the same filter, and adds the entries after those shown',
      build: () {
        when(() => audit.entries(filter, cursor: 'c2'))
            .thenAnswer((_) async => AuditEntriesPage([auditEntry(id: 'a2')]));
        return AuditBloc(audit);
      },
      seed: () => AuditLoaded(filter, [auditEntry()], nextCursor: 'c2'),
      act: (bloc) => bloc.add(const AuditMoreRequested()),
      expect: () => [
        AuditLoaded(filter, [auditEntry()], nextCursor: 'c2', loadingMore: true),
        AuditLoaded(filter, [auditEntry(), auditEntry(id: 'a2')]),
      ],
    );

    test('a late answer to an earlier filter is dropped even when it arrives last', () async {
      final slow = Completer<AuditEntriesPage>();
      const other = AuditFilter(institutionId: 'i2');
      when(() => audit.entries(filter)).thenAnswer((_) => slow.future);
      when(() => audit.entries(other)).thenAnswer((_) async => AuditEntriesPage([auditEntry(id: 'a2')]));
      final bloc = AuditBloc(audit)
        ..add(const AuditRequested(filter))
        ..add(const AuditRequested(other));
      await bloc.stream.firstWhere((state) => state is AuditLoaded);
      slow.complete(AuditEntriesPage([auditEntry()]));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state, AuditLoaded(other, [auditEntry(id: 'a2')]));
      await bloc.close();
    });

    test('a second Load more while one is on its way asks for nothing more', () async {
      final slow = Completer<AuditEntriesPage>();
      when(() => audit.entries(filter, cursor: 'c2')).thenAnswer((_) => slow.future);
      final bloc = AuditBloc(audit)
        ..emit(AuditLoaded(filter, [auditEntry()], nextCursor: 'c2'))
        ..add(const AuditMoreRequested())
        ..add(const AuditMoreRequested());
      await Future<void>.delayed(Duration.zero);
      slow.complete(AuditEntriesPage([auditEntry(id: 'a2')]));
      await Future<void>.delayed(Duration.zero);
      verify(() => audit.entries(filter, cursor: 'c2')).called(1);
      expect(bloc.state, AuditLoaded(filter, [auditEntry(), auditEntry(id: 'a2')]));
      await bloc.close();
    });

    blocTest<AuditBloc, AuditState>(
      'keeps the entries and says why when loading more fails, and tries again from the same cursor',
      build: () {
        var calls = 0;
        when(() => audit.entries(filter, cursor: 'c2')).thenAnswer(
          (_) async => ++calls == 1 ? throw offline : AuditEntriesPage([auditEntry(id: 'a2')]),
        );
        return AuditBloc(audit);
      },
      seed: () => AuditLoaded(filter, [auditEntry()], nextCursor: 'c2'),
      act: (bloc) async {
        bloc.add(const AuditMoreRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const AuditMoreRequested());
      },
      expect: () => [
        AuditLoaded(filter, [auditEntry()], nextCursor: 'c2', loadingMore: true),
        AuditLoaded(filter, [auditEntry()], nextCursor: 'c2', moreFailure: offline),
        AuditLoaded(filter, [auditEntry()], nextCursor: 'c2', loadingMore: true),
        AuditLoaded(filter, [auditEntry(), auditEntry(id: 'a2')]),
      ],
    );

    blocTest<AuditBloc, AuditState>(
      'loads nothing more on the last page or while a page is on its way',
      build: () => AuditBloc(audit),
      seed: () => AuditLoaded(filter, [auditEntry()]),
      act: (bloc) => bloc
        ..add(const AuditMoreRequested())
        ..add(const AuditMoreRequested()),
      expect: () => <AuditState>[],
      verify: (_) => verifyNever(() => audit.entries(any(), cursor: any(named: 'cursor'))),
    );

    blocTest<AuditBloc, AuditState>(
      'a page that arrives after the filter was changed is not shown',
      build: () {
        when(() => audit.entries(filter, cursor: 'c2')).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return AuditEntriesPage([auditEntry(id: 'old')]);
        });
        when(() => audit.entries(const AuditFilter()))
            .thenAnswer((_) async => AuditEntriesPage([auditEntry(id: 'new')]));
        return AuditBloc(audit);
      },
      seed: () => AuditLoaded(filter, [auditEntry()], nextCursor: 'c2'),
      act: (bloc) async {
        bloc.add(const AuditMoreRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const AuditRequested(AuditFilter()));
        await Future<void>.delayed(const Duration(milliseconds: 60));
      },
      verify: (bloc) => expect(bloc.state, AuditLoaded(const AuditFilter(), [auditEntry(id: 'new')])),
    );
  });
}
