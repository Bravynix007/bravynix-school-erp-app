import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/device/phone_settings.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/widgets/app_avatar.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/logo_avatar.dart';
import 'package:bravynix_school_erp/core/widgets/photo_viewer.dart';
import 'package:bravynix_school_erp/core/widgets/ring_ink_well.dart';
import 'package:bravynix_school_erp/features/files/data/cached_photo_links.dart';
import 'package:bravynix_school_erp/features/files/domain/file_picking.dart';
import 'package:bravynix_school_erp/features/files/domain/file_purpose.dart';
import 'package:bravynix_school_erp/features/files/presentation/bloc/file_upload_bloc.dart';
import 'package:bravynix_school_erp/features/people/presentation/bloc/profile_photo_bloc.dart';
import 'package:bravynix_school_erp/features/people/presentation/view/profile_photo_section.dart';
import 'package:bravynix_school_erp/features/staff/data/staff_models.dart';
import 'package:bravynix_school_erp/features/staff/domain/staff_member.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/files.dart';
import '../../helpers/mocks.dart';
import '../../helpers/network_images.dart';
import '../../helpers/phone_settings.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/staff.dart';

void main() {
  late MockFilesRepository files;
  late MockStaffRepository staff;
  late FakeFilePicking picking;
  late List<StaffMember> changed;

  final link = Uri.parse('https://store.test/get/p1');
  final withPhoto = kavyaWith();
  final withoutPhoto = StaffModels.member({...memberJson(), 'photoFileId': null});
  final withNewPhoto = StaffModels.member({...memberJson(), 'photoFileId': 'f1', 'version': 5});

  setUpAll(() => registerFallbackValue(photo));
  setUp(() {
    files = MockFilesRepository();
    staff = MockStaffRepository();
    picking = FakeFilePicking(result: photo);
    changed = [];
    when(() => files.downloadLink('p1')).thenAnswer((_) async => link);
    when(() => files.downloadLink('f1')).thenAnswer((_) async => link);
  });

  /// The section as a profile places it: [canChange] gives it the upload and the words for a change.
  Future<void> pump(
    WidgetTester tester,
    StaffMember member, {
    bool canChange = true,
    double textScale = 1,
    ProfilePicture picture = ProfilePicture.photo,
  }) async {
    final photos = ProfilePhotoBloc<StaffMember>(
      CachedPhotoLinks(files),
      member,
      photoOf: (member) => member.photoFileId,
      save: canChange ? (member, fileId) => staff.setPhoto(member.id, fileId) : null,
    )..add(const ProfilePhotoRequested());
    final section = ProfilePhotoSection<StaffMember>(
      name: 'Kavya Nair',
      picture: picture,
      editing: canChange
          ? ProfilePhotoEditing(
              picking: picking,
              errorText: (failure) => 'refused: ${failure.code}',
              onChanged: (_, member) => changed.add(member),
            )
          : null,
    );
    await tester.pumpAppScaled(
      Scaffold(
        body: SingleChildScrollView(
          child: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: photos),
              if (canChange)
                BlocProvider(
                  create: (_) => FileUploadBloc(files, purpose: FilePurpose.staffPhoto, institutionId: 'i1'),
                ),
            ],
            child: section,
          ),
        ),
      ),
      textScale: textScale,
    );
    await tester.pump();
  }

  /// Lets the picture be read, which happens outside the test's own clock.
  Future<void> settlePicture(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the initials and nothing to change on a profile that only looks, without a photo', (
    tester,
  ) async {
    await pump(tester, withoutPhoto, canChange: false);
    expect(find.text('K'), findsOneWidget);
    expect(find.byKey(const Key('profilePhoto.choose')), findsNothing);
    expect(find.byKey(const Key('profilePhoto.avatar')), findsNothing);
    verifyNever(() => files.downloadLink(any()));
  });

  testWidgets('opens the photo full screen to zoom, and closes it again', (tester) async {
    await withNetworkImages(() async {
      await pump(tester, withPhoto, canChange: false);
      await settlePicture(tester);
      expect(find.bySemanticsLabel('Photo of Kavya Nair'), findsWidgets);
      await tester.tap(find.byKey(const Key('profilePhoto.avatar')));
      await settlePicture(tester);
      expect(find.byType(PhotoViewer), findsOneWidget);
      expect(
        tester.widget<InteractiveViewer>(find.byKey(const Key('photoViewer.zoom'))).maxScale,
        PhotoViewer.maxScale,
      );
      await tester.tap(find.byKey(const Key('photoViewer.close')));
      await tester.pumpAndSettle();
      expect(find.byType(PhotoViewer), findsNothing);
    });
  });

  testWidgets('adds a photo: chosen from the gallery, uploaded as a staff photo, then set on the record', (
    tester,
  ) async {
    when(
      () => files.upload(
        any(),
        purpose: FilePurpose.staffPhoto,
        institutionId: 'i1',
        onProgress: any(named: 'onProgress'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => uploadedPhoto);
    when(() => staff.setPhoto('f1', 'f1')).thenAnswer((_) async => withNewPhoto);
    await withNetworkImages(() async {
      await pump(tester, withoutPhoto);
      expect(find.text('Add photo'), findsOneWidget);
      expect(find.byKey(const Key('profilePhoto.remove')), findsNothing);

      await tester.tap(find.byKey(const Key('profilePhoto.choose')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('photo.gallery')));
      await settlePicture(tester);

      verify(() => staff.setPhoto('f1', 'f1')).called(1);
      expect(changed, [withNewPhoto]);
      expect(find.text('Change photo'), findsOneWidget);
      expect(find.byKey(const Key('profilePhoto.remove')), findsOneWidget);
    });
  });

  testWidgets('takes the photo off', (tester) async {
    when(() => staff.setPhoto('f1', null)).thenAnswer((_) async => withoutPhoto);
    await withNetworkImages(() async {
      await pump(tester, withPhoto);
      await settlePicture(tester);
      await tester.tap(find.byKey(const Key('profilePhoto.remove')));
      await settlePicture(tester);
      verify(() => staff.setPhoto('f1', null)).called(1);
      expect(changed, [withoutPhoto]);
      expect(find.text('K'), findsOneWidget);
      expect(find.text('Add photo'), findsOneWidget);
    });
  });

  testWidgets('says why a change was refused: a photo the record cannot take, and the profile own words', (
    tester,
  ) async {
    var answer = const ApiFailure(statusCode: 400, code: 'VALIDATION_FAILED', message: 'x');
    when(() => staff.setPhoto('f1', null)).thenAnswer((_) async => throw answer);
    await withNetworkImages(() async {
      await pump(tester, withPhoto);
      await settlePicture(tester);
      await tester.tap(find.byKey(const Key('profilePhoto.remove')));
      await settlePicture(tester);
      expect(find.text('This photo could not be used. Choose another one.'), findsOneWidget);

      answer = const ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x');
      await tester.tap(find.byKey(const Key('profilePhoto.remove')));
      await settlePicture(tester);
      expect(find.widgetWithText(InlineMessage, 'refused: NOT_FOUND'), findsOneWidget);
    });
  });

  AppAvatar avatarShown(WidgetTester tester) => tester.widget<AppAvatar>(find.byType(AppAvatar));

  bool enabled(WidgetTester tester, String key) => tester.widget<TextButton>(find.byKey(Key(key))).onPressed != null;

  testWidgets('shows the record photo, not the bytes that were chosen, once the change was refused', (tester) async {
    when(
      () => files.upload(
        any(),
        purpose: FilePurpose.staffPhoto,
        institutionId: 'i1',
        onProgress: any(named: 'onProgress'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => uploadedPhoto);
    when(
      () => staff.setPhoto('f1', 'f1'),
    ).thenAnswer((_) async => throw const ApiFailure(statusCode: 400, code: 'VALIDATION_FAILED', message: 'x'));
    await withNetworkImages(() async {
      await pump(tester, withoutPhoto);
      await tester.tap(find.byKey(const Key('profilePhoto.choose')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('photo.gallery')));
      await settlePicture(tester);

      expect(find.text('This photo could not be used. Choose another one.'), findsOneWidget);
      // The record has no photo, so the avatar is back to the initials: the refused picture is not left shown.
      expect(avatarShown(tester).image, isNull);
      expect(find.text('K'), findsOneWidget);
      expect(find.text('Add photo'), findsOneWidget);
    });
  });

  testWidgets('cannot change or take the photo off while it is being saved', (tester) async {
    final saving = Completer<StaffMember>();
    when(() => staff.setPhoto('f1', null)).thenAnswer((_) => saving.future);
    await withNetworkImages(() async {
      await pump(tester, withPhoto);
      await settlePicture(tester);
      expect(enabled(tester, 'profilePhoto.choose'), isTrue);
      expect(enabled(tester, 'profilePhoto.remove'), isTrue);

      await tester.tap(find.byKey(const Key('profilePhoto.remove')));
      await tester.pump();
      expect(enabled(tester, 'profilePhoto.choose'), isFalse);
      expect(enabled(tester, 'profilePhoto.remove'), isFalse);
      // The picture does not take a tap that would start another upload either.
      await tester.tap(find.byKey(const Key('profilePhoto.avatar')), warnIfMissed: false);
      await tester.pump();
      expect(find.byKey(const Key('photo.gallery')), findsNothing);

      saving.complete(withoutPhoto);
      await settlePicture(tester);
      expect(enabled(tester, 'profilePhoto.choose'), isTrue);
    });
  });

  testWidgets('still offers Change photo and Remove when the link to the photo could not be had', (tester) async {
    when(() => files.downloadLink('p1')).thenAnswer(
      (_) async => throw const ApiFailure(statusCode: 0, code: 'NETWORK_ERROR', message: 'x'),
    );
    await pump(tester, withPhoto);
    await settlePicture(tester);
    expect(find.text('Change photo'), findsOneWidget);
    expect(find.byKey(const Key('profilePhoto.remove')), findsOneWidget);
    expect(avatarShown(tester).image, isNull);
  });

  testWidgets('says the phone would not give a photo, with the way to allow the camera', (tester) async {
    final settings = FakePhoneSettings();
    getIt.registerSingleton<PhoneSettings>(settings);
    addTearDown(getIt.reset);
    picking.failure = const FilePickFailure(PhotoSource.camera, refused: true);
    await pump(tester, withoutPhoto);
    await tester.tap(find.byKey(const Key('profilePhoto.avatar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('photo.camera')));
    await tester.pumpAndSettle();
    expect(find.byType(InlineMessage), findsOneWidget);
    verifyNever(() => staff.setPhoto(any(), any()));
    await tester.ensureVisible(find.text('Open settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open settings'));
    expect(settings.opened, 1);
  });

  testWidgets('reads whole at a large text scale on a small phone', (tester) async {
    await pump(tester, withoutPhoto, textScale: 2);
    expect(clippedParagraphs(tester), isEmpty);
    expect(tester.takeException(), isNull);
  });

  group('a logo', () {
    testWidgets('draws the logo whole and speaks of a logo, not a photo', (tester) async {
      await pump(tester, withoutPhoto, picture: ProfilePicture.logo);
      expect(find.byType(LogoAvatar), findsOneWidget);
      expect(find.text('Add logo'), findsOneWidget);
      expect(find.bySemanticsLabel('Logo of Kavya Nair'), findsWidgets);

      await withNetworkImages(() async {
        await pump(tester, withPhoto, picture: ProfilePicture.logo);
        await settlePicture(tester);
        expect(find.text('Change logo'), findsOneWidget);
        expect(find.text('Remove logo'), findsOneWidget);
      });
    });

    testWidgets('rings the rounded square it draws when pressed or focused, not a circle', (tester) async {
      await pump(tester, withoutPhoto, picture: ProfilePicture.logo);
      final ring = tester.widget<RingInkWell>(find.byKey(const Key('profilePhoto.avatar')));
      expect(ring.borderRadius, LogoAvatar.cornersOf(AvatarSize.profile));
    });

    testWidgets('says a refused picture could not be used as the logo', (tester) async {
      when(
        () => staff.setPhoto('f1', null),
      ).thenAnswer((_) async => throw const ApiFailure(statusCode: 400, code: 'VALIDATION_FAILED', message: 'x'));
      await withNetworkImages(() async {
        await pump(tester, withPhoto, picture: ProfilePicture.logo);
        await settlePicture(tester);
        await tester.tap(find.byKey(const Key('profilePhoto.remove')));
        await settlePicture(tester);
        expect(find.text('This picture could not be used as the logo. Choose another one.'), findsOneWidget);
      });
    });

    testWidgets('reads whole at a large text scale on a small phone', (tester) async {
      await pump(tester, withoutPhoto, textScale: 2, picture: ProfilePicture.logo);
      expect(clippedParagraphs(tester), isEmpty);
      expect(tester.takeException(), isNull);
    });
  });
}
