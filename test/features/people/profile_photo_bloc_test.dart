import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/files/data/cached_photo_links.dart';
import 'package:bravynix_school_erp/features/people/presentation/bloc/profile_photo_bloc.dart';
import 'package:bravynix_school_erp/features/staff/data/staff_models.dart';
import 'package:bravynix_school_erp/features/staff/domain/staff_member.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/files.dart';
import '../../helpers/mocks.dart';
import '../../helpers/staff.dart';

/// A record with a public picture, as an Institution holds its logo.
typedef _Logo = ({String? fileId, String? url});

void main() {
  late MockFilesRepository files;
  late MockStaffRepository staff;
  setUp(() {
    files = MockFilesRepository();
    staff = MockStaffRepository();
  });

  final link = Uri.parse('https://store.test/get/p1');
  final newLink = Uri.parse('https://store.test/get/p9');
  final withPhoto = kavyaWith();
  final withoutPhoto = StaffModels.member({...memberJson(), 'photoFileId': null});
  final withNewPhoto = StaffModels.member({...memberJson(), 'photoFileId': 'p9', 'version': 5});
  const conflict = ApiFailure(statusCode: 409, code: 'VERSION_CONFLICT', message: 'x');
  const invalid = ApiFailure(statusCode: 400, code: 'VALIDATION_FAILED', message: 'x');

  /// The bloc as a staff profile makes it; [save] and [read] are left out for a profile that only looks.
  ProfilePhotoBloc<StaffMember> build(StaffMember member, {bool canChange = true, bool canRead = false}) =>
      ProfilePhotoBloc<StaffMember>(
        CachedPhotoLinks(files),
        member,
        photoOf: (member) => member.photoFileId,
        save: canChange ? (member, fileId) => staff.setPhoto(member.id, fileId) : null,
        read: canRead ? (member) => staff.member(member.id) : null,
      );

  blocTest<ProfilePhotoBloc<StaffMember>, ProfilePhotoState<StaffMember>>(
    'fetches a link to the photo the record holds',
    setUp: () => when(() => files.downloadLink('p1')).thenAnswer((_) async => link),
    build: () => build(withPhoto),
    act: (bloc) => bloc.add(const ProfilePhotoRequested()),
    expect: () => [ProfilePhotoIdle(withPhoto, link)],
  );

  blocTest<ProfilePhotoBloc<StaffMember>, ProfilePhotoState<StaffMember>>(
    'asks for no link when the record has no photo',
    build: () => build(withoutPhoto),
    act: (bloc) => bloc.add(const ProfilePhotoRequested()),
    expect: () => [ProfilePhotoIdle(withoutPhoto, null)],
    verify: (_) => verifyNever(() => files.downloadLink(any())),
  );

  blocTest<ProfilePhotoBloc<StaffMember>, ProfilePhotoState<StaffMember>>(
    'shows no photo when the caller may not open it, so the initials show',
    setUp: () => when(() => files.downloadLink('p1')).thenThrow(photoLinkRefused),
    build: () => build(withPhoto),
    act: (bloc) => bloc.add(const ProfilePhotoRequested()),
    expect: () => [ProfilePhotoIdle(withPhoto, null)],
  );

  blocTest<ProfilePhotoBloc<StaffMember>, ProfilePhotoState<StaffMember>>(
    'sets the uploaded file as the photo and shows the record the API answered, with its photo',
    setUp: () {
      when(() => staff.setPhoto('f1', 'p9')).thenAnswer((_) async => withNewPhoto);
      when(() => files.downloadLink('p9')).thenAnswer((_) async => newLink);
    },
    build: () => build(withoutPhoto),
    act: (bloc) => bloc.add(const ProfilePhotoSaved('p9')),
    expect: () => [ProfilePhotoSaving(withoutPhoto, null), ProfilePhotoIdle(withNewPhoto, newLink)],
  );

  blocTest<ProfilePhotoBloc<StaffMember>, ProfilePhotoState<StaffMember>>(
    'takes the photo off with null',
    setUp: () => when(() => staff.setPhoto('f1', null)).thenAnswer((_) async => withoutPhoto),
    build: () => build(withPhoto),
    seed: () => ProfilePhotoIdle(withPhoto, link),
    act: (bloc) => bloc.add(const ProfilePhotoSaved(null)),
    expect: () => [ProfilePhotoSaving(withPhoto, link), ProfilePhotoIdle(withoutPhoto, null)],
  );

  blocTest<ProfilePhotoBloc<StaffMember>, ProfilePhotoState<StaffMember>>(
    'keeps the record and its photo when the change is refused',
    setUp: () => when(() => staff.setPhoto('f1', 'p9')).thenThrow(invalid),
    build: () => build(withPhoto),
    seed: () => ProfilePhotoIdle(withPhoto, link),
    act: (bloc) => bloc.add(const ProfilePhotoSaved('p9')),
    expect: () => [ProfilePhotoSaving(withPhoto, link), ProfilePhotoRefused(withPhoto, link, invalid)],
    verify: (_) => verifyNever(() => staff.member(any())),
  );

  blocTest<ProfilePhotoBloc<StaffMember>, ProfilePhotoState<StaffMember>>(
    'reads the record afresh after someone else changed it, so the next try sends its version',
    setUp: () {
      when(() => staff.setPhoto('f1', 'p9')).thenThrow(conflict);
      when(() => staff.member('f1')).thenAnswer((_) async => withNewPhoto);
      when(() => files.downloadLink('p9')).thenAnswer((_) async => newLink);
    },
    build: () => build(withPhoto, canRead: true),
    seed: () => ProfilePhotoIdle(withPhoto, link),
    act: (bloc) => bloc.add(const ProfilePhotoSaved('p9')),
    expect: () => [ProfilePhotoSaving(withPhoto, link), ProfilePhotoRefused(withNewPhoto, newLink, conflict)],
  );

  blocTest<ProfilePhotoBloc<StaffMember>, ProfilePhotoState<StaffMember>>(
    'keeps the record as it was when it cannot be read again',
    setUp: () {
      when(() => staff.setPhoto('f1', 'p9')).thenThrow(conflict);
      when(() => staff.member('f1')).thenThrow(photoLinkRefused);
    },
    build: () => build(withPhoto, canRead: true),
    seed: () => ProfilePhotoIdle(withPhoto, link),
    act: (bloc) => bloc.add(const ProfilePhotoSaved('p9')),
    expect: () => [ProfilePhotoSaving(withPhoto, link), ProfilePhotoRefused(withPhoto, link, conflict)],
  );

  blocTest<ProfilePhotoBloc<StaffMember>, ProfilePhotoState<StaffMember>>(
    'changes nothing on a profile that may only look',
    build: () => build(withPhoto, canChange: false),
    act: (bloc) => bloc.add(const ProfilePhotoSaved('p9')),
    expect: () => <ProfilePhotoState<StaffMember>>[],
    verify: (bloc) {
      expect(bloc.canChange, isFalse);
      verifyNever(() => staff.setPhoto(any(), any()));
    },
  );

  blocTest<ProfilePhotoBloc<StaffMember>, ProfilePhotoState<StaffMember>>(
    'ignores another change while one is being saved',
    setUp: () => when(() => staff.setPhoto('f1', any())).thenAnswer((_) async => withNewPhoto),
    build: () => build(withPhoto),
    seed: () => ProfilePhotoSaving(withPhoto, link),
    act: (bloc) => bloc.add(const ProfilePhotoSaved('p9')),
    expect: () => <ProfilePhotoState<StaffMember>>[],
    verify: (_) => verifyNever(() => staff.setPhoto(any(), any())),
  );

  group('a public picture (a logo)', () {
    const logoUrl = 'https://cdn.test/public/s1/i1/2/l1';
    const newUrl = 'https://cdn.test/public/s1/i1/2/l9';
    const withLogo = (fileId: 'l1', url: logoUrl);
    const withNewLogo = (fileId: 'l9', url: newUrl);
    const withoutLogo = (fileId: null, url: null);

    ProfilePhotoBloc<_Logo> build(
      _Logo record, {
      Future<_Logo> Function(String? fileId)? save,
    }) => ProfilePhotoBloc.public(
      record,
      photoOf: (record) => record.fileId,
      urlOf: (record) => record.url,
      save: save == null ? null : (_, fileId) => save(fileId),
    );

    test('shows the address the record carries from the start, and fetches no link', () {
      expect(build(withLogo).state, ProfilePhotoIdle<_Logo>(withLogo, Uri.parse(logoUrl)));
      expect(build(withoutLogo).state, const ProfilePhotoIdle<_Logo>(withoutLogo, null));
      verifyZeroInteractions(files);
    });

    blocTest<ProfilePhotoBloc<_Logo>, ProfilePhotoState<_Logo>>(
      'shows the new logo by the address the saved record carries',
      build: () => build(withLogo, save: (fileId) async => withNewLogo),
      act: (bloc) => bloc.add(const ProfilePhotoSaved('l9')),
      expect: () => [
        ProfilePhotoSaving<_Logo>(withLogo, Uri.parse(logoUrl)),
        ProfilePhotoIdle<_Logo>(withNewLogo, Uri.parse(newUrl)),
      ],
      verify: (_) => verifyZeroInteractions(files),
    );

    blocTest<ProfilePhotoBloc<_Logo>, ProfilePhotoState<_Logo>>(
      'keeps the logo when taking it off was refused',
      build: () => build(withLogo, save: (fileId) async => throw invalid),
      act: (bloc) => bloc.add(const ProfilePhotoSaved(null)),
      expect: () => [
        ProfilePhotoSaving<_Logo>(withLogo, Uri.parse(logoUrl)),
        ProfilePhotoRefused<_Logo>(withLogo, Uri.parse(logoUrl), invalid),
      ],
    );
  });
}
