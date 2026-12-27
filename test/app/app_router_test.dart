import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_router.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/features/attendance/presentation/view/attendance_page.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/events/presentation/view/event_form_page.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';
import 'package:bravynix_school_erp/features/files/domain/file_opening.dart';
import 'package:bravynix_school_erp/features/files/domain/files_repository.dart';
import 'package:bravynix_school_erp/features/imports/domain/bulk_import.dart';
import 'package:bravynix_school_erp/features/imports/presentation/view/import_page.dart';
import 'package:bravynix_school_erp/features/platform_dues/domain/platform_dues_repository.dart';
import 'package:bravynix_school_erp/features/sections/domain/section_day.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_promote_page.dart';
import 'package:bravynix_school_erp/features/time_slots/presentation/view/time_slot_form_page.dart';
import 'package:bravynix_school_erp/features/timetable/presentation/view/entry_form_page.dart';
import 'package:bravynix_school_erp/features/timetable/presentation/view/timetable_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/files.dart';
import '../helpers/mocks.dart';
import '../helpers/pump_app.dart';

class _MockSessionBloc extends Mock implements SessionBloc;

class _MockRouterState extends Mock implements GoRouterState;

class _MockContext extends Mock implements BuildContext;

void main() {
  late GoRouter router;

  const person = Person(id: 'p1', email: 'asha.rao@example.com', firstName: 'Asha', preferredLanguage: 'en');
  const role = AuthContext(role: RoleCode.societyOwner, societyId: 's1');

  setUp(() {
    final session = _MockSessionBloc();
    when(() => session.state).thenReturn(
      const SessionAuthenticated(AuthSession(person: person, contexts: [role], activeContext: role)),
    );
    final changes = SessionChanges(const Stream<Object?>.empty());
    addTearDown(changes.dispose);
    router = createRouter(session, changes: changes);
    addTearDown(router.dispose);
  });

  /// The pattern of the route a location is matched to, and the path parameters it reads.
  ({String? pattern, Map<String, String> parameters}) match(String location) {
    final matched = router.configuration.findMatch(Uri.parse(location));
    final route = matched.matches.last.route;
    return (pattern: route is GoRoute ? route.path : null, parameters: matched.pathParameters);
  }

  group('a profile', () {
    test('is reached by the ID in the location, as the ID was written', () {
      for (final (location, pattern, id) in [
        (AppRoutes.staffMember('f1'), AppRoutes.staffMemberPattern, 'f1'),
        (AppRoutes.student('p1'), AppRoutes.studentPattern, 'p1'),
        (AppRoutes.student('a/b'), AppRoutes.studentPattern, 'a/b'),
      ]) {
        final matched = match(location);
        expect(matched.pattern, pattern, reason: location);
        expect(matched.parameters['id'], id, reason: location);
      }
    });

    test('does not take the place of the forms, which have their own locations', () {
      expect(match(AppRoutes.staffForm).pattern, AppRoutes.staffForm);
      expect(match(AppRoutes.studentForm).pattern, AppRoutes.studentForm);
      expect(match(AppRoutes.studentMove).pattern, AppRoutes.studentMove);
    });
  });

  group('the file viewer', () {
    test('opens a stored file by its ID, with its title and type in the query', () {
      final location = AppRoutes.storedFile('fl/2', title: 'Degree & marks', contentType: 'application/pdf');
      final matched = match(location);
      expect(matched.pattern, AppRoutes.storedFilePattern);
      expect(matched.parameters['id'], 'fl/2');
      expect(Uri.parse(location).queryParameters, {'title': 'Degree & marks', 'type': 'application/pdf'});
      expect(Uri.parse(AppRoutes.storedFile('fl2', title: 'Letter')).queryParameters, {'title': 'Letter'});
    });

    test('opens a receipt by its ID, with its number in the query', () {
      final location = AppRoutes.receipt('r/1', number: 'RCP/2026/0001');
      final matched = match(location);
      expect(matched.pattern, AppRoutes.receiptPattern);
      expect(matched.parameters['id'], 'r/1');
      expect(Uri.parse(location).queryParameters, {'number': 'RCP/2026/0001'});
    });

    test('opens a platform due’s receipt and payment proof by the due’s ID', () {
      for (final (location, pattern) in [
        (AppRoutes.platformDueReceipt('d/1'), AppRoutes.platformDueReceiptPattern),
        (AppRoutes.platformDueProof('d/1'), AppRoutes.platformDueProofPattern),
      ]) {
        final matched = match(location);
        expect(matched.pattern, pattern, reason: location);
        expect(matched.parameters['id'], 'd/1', reason: location);
      }
      expect(match(AppRoutes.platformDue('d1')).pattern, AppRoutes.platformDuePattern);
    });

    test('reads a platform due’s receipt as a PDF, and its proof as whatever it is', () async {
      final dues = MockPlatformDuesRepository();
      final receiptLink = Uri.parse('https://store.test/receipt');
      final proofLink = Uri.parse('https://store.test/proof');
      when(() => dues.receiptLink('d1')).thenAnswer((_) async => receiptLink);
      when(() => dues.paymentProofLink('d1')).thenAnswer((_) async => proofLink);
      getIt.registerSingleton<PlatformDuesRepository>(dues);
      addTearDown(getIt.reset);

      final receipt = dueReceiptFileOf('d1', title: 'Receipt');
      expect([receipt.title, receipt.contentType], ['Receipt', 'application/pdf']);
      expect(await receipt.link(), receiptLink);

      final proof = dueProofFileOf('d1', title: 'Payment proof');
      expect([proof.title, proof.contentType], ['Payment proof', null]);
      expect(await proof.link(), proofLink);
    });

    for (final (location, title) in [
      (AppRoutes.platformDueReceipt('d1'), 'Receipt'),
      (AppRoutes.platformDueProof('d1'), 'Payment proof'),
    ]) {
      testWidgets('shows $title of a platform due, from its own link', (tester) async {
        final dues = MockPlatformDuesRepository();
        final files = MockFilesRepository();
        final link = Uri.parse('https://store.test/$title');
        when(() => dues.receiptLink('d1')).thenAnswer((_) async => link);
        when(() => dues.paymentProofLink('d1')).thenAnswer((_) async => link);
        // Bytes the viewer does not draw, so no renderer is needed.
        when(() => files.fetch(link, cancelToken: any(named: 'cancelToken'))).thenAnswer((_) async => csvFile.bytes);
        getIt
          ..registerSingleton<PlatformDuesRepository>(dues)
          ..registerSingleton<FilesRepository>(files)
          ..registerSingleton<FileOpening>(MockFileOpening());
        addTearDown(getIt.reset);

        router.go(location);
        await tester.pumpWidget(
          noPhotos(
            MaterialApp.router(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(title), findsOneWidget);
        final (asked, other) = title == 'Receipt'
            ? (dues.receiptLink, dues.paymentProofLink)
            : (dues.paymentProofLink, dues.receiptLink);
        verify(() => asked('d1')).called(1);
        verifyNever(() => other('d1'));
      });
    }

    test('reads a stored file and a receipt through a new link each time', () async {
      final files = MockFilesRepository();
      final fees = MockFeesRepository();
      final fileLink = Uri.parse('https://store.test/file');
      final receiptLink = Uri.parse('https://store.test/receipt');
      when(() => files.downloadLink('fl2')).thenAnswer((_) async => fileLink);
      when(() => fees.receiptLink('r1')).thenAnswer((_) async => receiptLink);
      getIt
        ..registerSingleton<FilesRepository>(files)
        ..registerSingleton<FeesRepository>(fees);
      addTearDown(getIt.reset);

      final stored = storedFileOf('fl2', {'title': 'Letter', 'type': 'image/png'});
      expect([stored.title, stored.contentType], ['Letter', 'image/png']);
      expect(await stored.link(), fileLink);
      expect(await stored.link(), fileLink);
      verify(() => files.downloadLink('fl2')).called(2);
      expect(storedFileOf('fl2', const {}).title, '');

      final receipt = receiptFileOf('r1', title: 'Receipt 7');
      expect([receipt.title, receipt.contentType], ['Receipt 7', 'application/pdf']);
      expect(await receipt.link(), receiptLink);
    });
  });

  group('the promote screen', () {
    /// Where the route sends a visit that carries [extra], as the router asks it: null when it stays.
    FutureOr<String?> redirectOf(Object? extra) {
      final route = router.configuration.findMatch(Uri.parse(AppRoutes.studentPromote)).matches.last.route as GoRoute;
      final state = _MockRouterState();
      when(() => state.extra).thenReturn(extra);
      return route.redirect!(_MockContext(), state);
    }

    test('is a route of its own', () {
      expect(match(AppRoutes.studentPromote).pattern, AppRoutes.studentPromote);
    });

    test('sends a visit with nothing from the list behind it back to the students', () async {
      expect(await redirectOf(null), AppRoutes.students);
      expect(await redirectOf('i1'), AppRoutes.students);
    });

    test('stays when the list passes what it promotes', () async {
      expect(await redirectOf(const StudentPromoteArgs.group('i1')), isNull);
    });
  });

  group('the event form screen', () {
    FutureOr<String?> redirectOf(Object? extra) {
      final route = router.configuration.findMatch(Uri.parse(AppRoutes.eventForm)).matches.last.route as GoRoute;
      final state = _MockRouterState();
      when(() => state.extra).thenReturn(extra);
      return route.redirect!(_MockContext(), state);
    }

    test('is not read as the id of an event', () {
      expect(match(AppRoutes.eventForm).pattern, AppRoutes.eventForm);
    });

    test('sends a visit with nothing from the events behind it back to the events', () async {
      expect(await redirectOf(null), AppRoutes.events);
      expect(await redirectOf('e1'), AppRoutes.events);
    });

    test('stays when the events pass the event to change, or none to add', () async {
      expect(await redirectOf(const EventFormArgs()), isNull);
    });
  });

  group('the period form screen', () {
    FutureOr<String?> redirectOf(Object? extra) {
      final route = router.configuration.findMatch(Uri.parse(AppRoutes.timeSlotForm)).matches.last.route as GoRoute;
      final state = _MockRouterState();
      when(() => state.extra).thenReturn(extra);
      return route.redirect!(_MockContext(), state);
    }

    test('sends a visit with nothing from the list behind it back to the list', () async {
      expect(await redirectOf(null), AppRoutes.timeSlots);
      expect(await redirectOf('i1'), AppRoutes.timeSlots);
    });

    test('stays when the list passes the Institution', () async {
      expect(await redirectOf(const TimeSlotFormArgs(institutionId: 'i1')), isNull);
    });
  });

  group('the timetable entry form screen', () {
    FutureOr<String?> redirectOf(Object? extra) {
      final route =
          router.configuration.findMatch(Uri.parse(AppRoutes.timetableEntryForm)).matches.last.route as GoRoute;
      final state = _MockRouterState();
      when(() => state.extra).thenReturn(extra);
      return route.redirect!(_MockContext(), state);
    }

    test('sends a visit with nothing from the week behind it home', () async {
      expect(await redirectOf(null), AppRoutes.home);
      expect(await redirectOf('sec1'), AppRoutes.home);
    });

    test('stays when the week passes the section and the Institution', () async {
      expect(await redirectOf(const EntryFormArgs(sectionId: 'sec1', institutionId: 'i1')), isNull);
    });
  });

  group('the section timetable screen', () {
    FutureOr<String?> redirectOf(Object? extra) {
      final route = router.configuration.findMatch(Uri.parse(AppRoutes.sectionTimetable)).matches.last.route as GoRoute;
      final state = _MockRouterState();
      when(() => state.extra).thenReturn(extra);
      return route.redirect!(_MockContext(), state);
    }

    test('sends a visit with no section from the list behind it home', () async {
      expect(await redirectOf(null), AppRoutes.home);
      expect(await redirectOf('sec1'), AppRoutes.home);
    });

    test('stays when the list passes the section', () async {
      expect(
        await redirectOf(const SectionTimetableArgs(sectionId: 'sec1', institutionId: 'i1', title: '7th - A')),
        isNull,
      );
    });
  });

  group('the import screens', () {
    FutureOr<String?> redirectOf(String path, Object? extra) {
      final route = router.configuration.findMatch(Uri.parse(path)).matches.last.route as GoRoute;
      final state = _MockRouterState();
      when(() => state.extra).thenReturn(extra);
      return route.redirect!(_MockContext(), state);
    }

    ImportPage pageFor(String path) {
      final route = router.configuration.findMatch(Uri.parse(path)).matches.last.route as GoRoute;
      final state = _MockRouterState();
      when(() => state.extra).thenReturn('i1');
      return route.builder!(_MockContext(), state) as ImportPage;
    }

    for (final (path, list, kind) in [
      (AppRoutes.studentImport, AppRoutes.students, ImportKind.students),
      (AppRoutes.staffImport, AppRoutes.staff, ImportKind.staff),
    ]) {
      test('$path opens the ${kind.name} upload of the Institution handed over', () {
        expect((pageFor(path).kind, pageFor(path).institutionId), (kind, 'i1'));
      });

      test('$path is a route of its own', () {
        expect(match(path).pattern, path);
      });

      test('$path sends a visit with no Institution from the list behind it back to $list', () async {
        expect(await redirectOf(path, null), list);
        expect(await redirectOf(path, const StudentPromoteArgs.group('i1')), list);
        expect(await redirectOf(path, 'i1'), isNull);
      });
    }
  });

  group('the own staff record screen', () {
    test('is a route of its own, and sends a role with no staff record of their own to the profile', () async {
      final route = router.configuration.findMatch(Uri.parse(AppRoutes.ownStaffRecord)).matches.last.route as GoRoute;
      expect(match(AppRoutes.ownStaffRecord).pattern, AppRoutes.ownStaffRecord);
      // The signed-in role of this router is an Owner, who has none.
      expect(await route.redirect!(_MockContext(), _MockRouterState()), AppRoutes.profile);
    });
  });

  group('the attendance screen', () {
    AttendancePage pageFor(Object? extra) {
      final route = router.configuration.findMatch(Uri.parse(AppRoutes.attendance)).matches.last.route as GoRoute;
      final state = _MockRouterState();
      when(() => state.extra).thenReturn(extra);
      return route.builder!(_MockContext(), state) as AttendancePage;
    }

    test('opens on the register a calendar day hands over', () {
      const focus = SectionDay(sectionId: 'sec1', day: '2026-11-03');
      expect(pageFor(focus).focus, focus);
    });

    test('opens on the picker when nothing, or something else, is handed over', () {
      expect(pageFor(null).focus, isNull);
      expect(pageFor('sec1').focus, isNull);
    });
  });
}
