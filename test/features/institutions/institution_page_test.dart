import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/widgets/logo_avatar.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/files/domain/file_picking.dart';
import 'package:bravynix_school_erp/features/files/domain/file_purpose.dart';
import 'package:bravynix_school_erp/features/files/domain/files_repository.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institution.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institutions_repository.dart';
import 'package:bravynix_school_erp/features/institutions/presentation/view/institution_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/files.dart';
import '../../helpers/institutions.dart';
import '../../helpers/mocks.dart';
import '../../helpers/network_images.dart';
import '../../helpers/pump_app.dart';

/// The first Institution before it has a logo.
const bareLogo = Institution(
  id: 'i1',
  code: 'SVHS',
  name: 'Sri Vidya High School',
  addressLine1: '12 Lake Road',
);

class _MockSessionBloc extends MockBloc<SessionEvent, SessionState> implements SessionBloc;

void main() {
  late MockInstitutionsRepository repository;
  late MockFilesRepository files;
  late _MockSessionBloc session;

  setUpAll(() => registerFallbackValue(photo));
  setUp(() {
    repository = MockInstitutionsRepository();
    files = MockFilesRepository();
    when(() => repository.institution('i1')).thenAnswer((_) async => institution);
    getIt
      ..registerSingleton<InstitutionsRepository>(repository)
      ..registerSingleton<FilesRepository>(files)
      ..registerSingleton<FilePicking>(FakeFilePicking(result: photo));
    session = _MockSessionBloc();
  });
  tearDown(getIt.reset);

  Future<void> pumpAs(WidgetTester tester, RoleCode? role) async {
    final context = role == null ? null : AuthContext(role: role, societyId: 's1', societyName: 'North Trust');
    when(() => session.state).thenReturn(
      SessionAuthenticated(
        AuthSession(person: testPerson, contexts: [?context], activeContext: context),
      ),
    );
    await tester.pumpAppScaled(
      BlocProvider<SessionBloc>.value(
        value: session,
        child: const InstitutionPage(id: 'i1'),
      ),
      size: const Size(400, 1600),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('offers Edit and Deactivate to an Owner', (tester) async {
    await pumpAs(tester, RoleCode.societyOwner);
    expect(find.byKey(const Key('institution.deactivate')), findsOneWidget);
    expect(find.byKey(const Key('institution.edit')), findsOneWidget);
  });

  for (final role in [RoleCode.institutionAdmin, RoleCode.teacherStaff, RoleCode.superAdmin]) {
    testWidgets('does not offer Edit or Deactivate to a ${role.name}', (tester) async {
      await pumpAs(tester, role);
      expect(find.text('Sri Vidya High School'), findsOneWidget);
      expect(find.byKey(const Key('institution.deactivate')), findsNothing);
      expect(find.byKey(const Key('institution.edit')), findsNothing);
    });
  }

  for (final role in [RoleCode.societyOwner, RoleCode.institutionAdmin]) {
    testWidgets('lets a ${role.name} change and remove the logo', (tester) async {
      await withNetworkImages(() async {
        await pumpAs(tester, role);
        expect(find.text('Change logo'), findsOneWidget);
        expect(find.byKey(const Key('profilePhoto.remove')), findsOneWidget);
      });
    });
  }

  for (final role in [RoleCode.teacherStaff, RoleCode.superAdmin, null]) {
    testWidgets('shows the logo to ${role?.name ?? 'someone with no role'} without a way to change it', (tester) async {
      await withNetworkImages(() async {
        await pumpAs(tester, role);
        expect(find.byType(LogoAvatar), findsOneWidget);
        expect(find.byKey(const Key('profilePhoto.choose')), findsNothing);
        expect(find.byKey(const Key('profilePhoto.remove')), findsNothing);
      });
    });
  }

  testWidgets("an Admin adds a logo: uploaded as this Institution's logo, then set on it", (tester) async {
    when(() => repository.institution('i1')).thenAnswer((_) async => bareLogo);
    when(
      () => files.upload(
        any(),
        purpose: FilePurpose.institutionLogo,
        institutionId: 'i1',
        onProgress: any(named: 'onProgress'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => uploadedPhoto);
    when(() => repository.setLogo('i1', 'f1')).thenAnswer((_) async => institution);
    await withNetworkImages(() async {
      await pumpAs(tester, RoleCode.institutionAdmin);
      expect(find.text('Add logo'), findsOneWidget);
      await tester.tap(find.byKey(const Key('profilePhoto.choose')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('photo.gallery')));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();
      verify(() => repository.setLogo('i1', 'f1')).called(1);
      expect(find.text('Change logo'), findsOneWidget);
    });
  });

  testWidgets('does not offer Edit or Deactivate before a role is chosen', (tester) async {
    await pumpAs(tester, null);
    expect(find.text('Sri Vidya High School'), findsOneWidget);
    expect(find.byKey(const Key('institution.deactivate')), findsNothing);
    expect(find.byKey(const Key('institution.edit')), findsNothing);
  });
}
