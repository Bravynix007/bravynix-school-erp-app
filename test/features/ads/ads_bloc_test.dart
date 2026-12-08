import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/ads/domain/ad_banner.dart';
import 'package:bravynix_school_erp/features/ads/presentation/bloc/ad_form_bloc.dart';
import 'package:bravynix_school_erp/features/ads/presentation/bloc/ads_bloc.dart';
import 'package:bravynix_school_erp/features/ads/presentation/bloc/image_import_bloc.dart';
import 'package:bravynix_school_erp/features/events/domain/event.dart';
import 'package:bravynix_school_erp/features/files/domain/uploaded_file.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/ads.dart';
import '../../helpers/institutions.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockAdsRepository ads;
  late MockInstitutionsRepository institutions;
  late MockFilesRepository files;
  final first = banner();
  final second = banner(id: 'b2', title: 'Sports day');
  const gone = ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x');

  setUpAll(() {
    registerFallbackValue(EventScope.society);
    registerFallbackValue(
      AdBannerInput(
        title: 'T',
        imageFileId: 'f',
        startDate: DateTime(2026),
        endDate: DateTime(2026),
        audience: AdAudience.everyone,
        displayOrder: 0,
      ),
    );
  });

  setUp(() {
    ads = MockAdsRepository();
    institutions = MockInstitutionsRepository();
    files = MockFilesRepository();
  });

  group('AdsBloc', () {
    blocTest<AdsBloc, AdsState>(
      'reads the banners',
      build: () {
        when(() => ads.banners()).thenAnswer((_) async => [first]);
        return AdsBloc(ads);
      },
      act: (bloc) => bloc.add(const AdsRequested()),
      expect: () => [
        const AdsLoading(),
        AdsLoaded([first]),
      ],
    );

    blocTest<AdsBloc, AdsState>(
      'says why they could not be read',
      build: () {
        when(() => ads.banners()).thenThrow(const ApiFailure.network());
        return AdsBloc(ads);
      },
      act: (bloc) => bloc.add(const AdsRequested()),
      expect: () => [const AdsLoading(), const AdsFailed(ApiFailure.network())],
    );

    blocTest<AdsBloc, AdsState>(
      'keeps the banners shown while they are read again, and drops the answer of an older read',
      build: () {
        final answers = [
          Future<List<AdBanner>>.delayed(const Duration(milliseconds: 30), () => [first]),
          Future<List<AdBanner>>.value([first, second]),
        ];
        when(() => ads.banners()).thenAnswer((_) => answers.removeAt(0));
        return AdsBloc(ads);
      },
      seed: () => AdsLoaded([first]),
      act: (bloc) => bloc
        ..add(const AdsRequested())
        ..add(const AdsRequested()),
      wait: const Duration(milliseconds: 80),
      expect: () => [
        AdsLoaded([first, second]),
      ],
    );

    blocTest<AdsBloc, AdsState>(
      'removes a banner and drops it from the list',
      build: () {
        when(() => ads.remove('b1')).thenAnswer((_) async {});
        return AdsBloc(ads);
      },
      seed: () => AdsLoaded([first, second]),
      act: (bloc) => bloc.add(const AdRemoveConfirmed('b1')),
      expect: () => [
        AdsLoaded([first, second], busy: true),
        AdsLoaded([second]),
      ],
    );

    blocTest<AdsBloc, AdsState>(
      'sends nothing for a second removal while one is on its way',
      build: () => AdsBloc(ads),
      seed: () => AdsLoaded([first, second], busy: true),
      act: (bloc) => bloc.add(const AdRemoveConfirmed('b2')),
      expect: () => <AdsState>[],
      verify: (_) => verifyNever(() => ads.remove(any())),
    );

    blocTest<AdsBloc, AdsState>(
      'counts a banner that is already gone as removed',
      build: () {
        when(() => ads.remove('b1')).thenThrow(gone);
        return AdsBloc(ads);
      },
      seed: () => AdsLoaded([first, second]),
      act: (bloc) => bloc.add(const AdRemoveConfirmed('b1')),
      expect: () => [
        AdsLoaded([first, second], busy: true),
        AdsLoaded([second]),
      ],
    );

    blocTest<AdsBloc, AdsState>(
      'keeps the banner and says why a removal was refused',
      build: () {
        when(() => ads.remove('b1'))
            .thenThrow(const ApiFailure(statusCode: 403, code: 'SCOPE_NOT_ALLOWED', message: 'x'));
        return AdsBloc(ads);
      },
      seed: () => AdsLoaded([first]),
      act: (bloc) => bloc.add(const AdRemoveConfirmed('b1')),
      expect: () => [
        AdsLoaded([first], busy: true),
        AdsLoaded([first], failure: const ApiFailure(statusCode: 403, code: 'SCOPE_NOT_ALLOWED', message: 'x')),
      ],
    );
  });

  group('AdFormBloc', () {
    final input = AdBannerInput(
      title: 'Admissions open',
      imageFileId: 'f2',
      startDate: DateTime(2026, 12, 5),
      endDate: DateTime(2026, 12, 31),
      audience: AdAudience.everyone,
      displayOrder: 0,
    );
    final i1 = summary();

    AdFormBloc build({AdBanner? existing}) => AdFormBloc(ads, institutions, existing: existing);

    blocTest<AdFormBloc, AdFormState>(
      'a new banner reads the Institutions it can be for',
      build: () {
        when(() => institutions.institutions()).thenAnswer((_) async => [i1]);
        return build();
      },
      act: (bloc) => bloc.add(const AdFormStarted()),
      expect: () => [
        const AdFormLoading(),
        AdFormEditing([i1]),
      ],
    );

    blocTest<AdFormBloc, AdFormState>(
      'a banner of an Institution reads none: it names its own',
      build: () => build(existing: first),
      act: (bloc) => bloc.add(const AdFormStarted()),
      expect: () => [const AdFormLoading(), const AdFormEditing([])],
      verify: (_) => verifyNever(() => institutions.institutions()),
    );

    blocTest<AdFormBloc, AdFormState>(
      'a banner of the whole Society reads them, to store a picture for one',
      build: () {
        when(() => institutions.institutions()).thenAnswer((_) async => [i1]);
        return build(existing: banner(scope: EventScope.society));
      },
      act: (bloc) => bloc.add(const AdFormStarted()),
      expect: () => [
        const AdFormLoading(),
        AdFormEditing([i1]),
      ],
    );

    blocTest<AdFormBloc, AdFormState>(
      'says why the Institutions could not be read',
      build: () {
        when(() => institutions.institutions()).thenThrow(const ApiFailure.network());
        return build();
      },
      act: (bloc) => bloc.add(const AdFormStarted()),
      expect: () => [const AdFormLoading(), const AdFormLoadFailed(ApiFailure.network())],
    );

    blocTest<AdFormBloc, AdFormState>(
      'adds a banner for the Institution chosen',
      build: () {
        when(
          () => ads.create(
            any(),
            scope: any(named: 'scope'),
            institutionId: any(named: 'institutionId'),
          ),
        ).thenAnswer((_) async => first);
        return build();
      },
      seed: () => AdFormEditing([i1]),
      act: (bloc) => bloc.add(AdFormSubmitted(AdFields(input: input, institutionId: 'i1'))),
      expect: () => [
        AdFormEditing([i1], saving: true),
        AdFormSaved(first),
      ],
      verify: (_) => verify(() => ads.create(input, scope: EventScope.institution, institutionId: 'i1')).called(1),
    );

    blocTest<AdFormBloc, AdFormState>(
      'a banner for the whole Society names no Institution, whatever was chosen before',
      build: () {
        when(
          () => ads.create(
            any(),
            scope: any(named: 'scope'),
            institutionId: any(named: 'institutionId'),
          ),
        ).thenAnswer((_) async => first);
        return build();
      },
      seed: () => AdFormEditing([i1]),
      act: (bloc) => bloc.add(AdFormSubmitted(AdFields(input: input, scope: EventScope.society, institutionId: 'i1'))),
      verify: (_) => verify(() => ads.create(input, scope: EventScope.society)).called(1),
    );

    blocTest<AdFormBloc, AdFormState>(
      'changes the banner it was given',
      build: () {
        when(() => ads.change(first, input)).thenAnswer((_) async => first);
        return build(existing: first);
      },
      seed: () => const AdFormEditing([]),
      act: (bloc) => bloc.add(AdFormSubmitted(AdFields(input: input))),
      expect: () => [const AdFormEditing([], saving: true), AdFormSaved(first)],
    );

    blocTest<AdFormBloc, AdFormState>(
      'names a missing title, picture and Institution before sending anything',
      build: build,
      seed: () => AdFormEditing([i1]),
      act: (bloc) => bloc.add(
        AdFormSubmitted(
          AdFields(
            input: AdBannerInput(
              title: ' ',
              imageFileId: '',
              startDate: DateTime(2026, 12, 5),
              endDate: DateTime(2026, 12, 31),
              audience: AdAudience.everyone,
              displayOrder: 0,
            ),
          ),
        ),
      ),
      verify: (bloc) {
        final failure = (bloc.state as AdFormEditing).failure!;
        expect(failure.fieldError('title')?.code, FieldError.requiredCode);
        expect(failure.fieldError('imageFileId')?.code, FieldError.requiredCode);
        expect(failure.fieldError('institutionId')?.code, FieldError.requiredCode);
        verifyNever(() => ads.create(any(), scope: any(named: 'scope')));
      },
    );

    blocTest<AdFormBloc, AdFormState>(
      'names an end before the start and a link that is not https',
      build: build,
      seed: () => AdFormEditing([i1]),
      act: (bloc) => bloc.add(
        AdFormSubmitted(
          AdFields(
            institutionId: 'i1',
            input: AdBannerInput(
              title: 'T',
              imageFileId: 'f2',
              linkUrl: 'http://school.test',
              startDate: DateTime(2026, 12, 31),
              endDate: DateTime(2026, 12, 5),
              audience: AdAudience.everyone,
              displayOrder: 0,
            ),
          ),
        ),
      ),
      verify: (bloc) {
        final failure = (bloc.state as AdFormEditing).failure!;
        expect(failure.fieldError('endDate')?.code, 'OUT_OF_RANGE');
        expect(failure.fieldError('linkUrl')?.code, 'INVALID_URL');
      },
    );

    blocTest<AdFormBloc, AdFormState>(
      'says why a save was refused and lets the person try again',
      build: () {
        when(
          () => ads.create(
            any(),
            scope: any(named: 'scope'),
            institutionId: any(named: 'institutionId'),
          ),
        ).thenThrow(const ApiFailure.network());
        return build();
      },
      seed: () => AdFormEditing([i1]),
      act: (bloc) => bloc.add(AdFormSubmitted(AdFields(input: input, institutionId: 'i1'))),
      expect: () => [
        AdFormEditing([i1], saving: true),
        AdFormEditing([i1], failure: const ApiFailure.network()),
      ],
    );
  });

  group('ImageImportBloc', () {
    const file = UploadedFile(id: 'f9', contentType: 'image/png', sizeBytes: 10);
    ImageImportBloc build() => ImageImportBloc(files, institutionId: 'i1');

    blocTest<ImageImportBloc, ImageImportState>(
      'copies the picture from the address, trimmed',
      build: () {
        when(
          () => files.importFromUrl(institutionId: 'i1', url: 'https://cdn.test/a.png'),
        ).thenAnswer((_) async => file);
        return build();
      },
      act: (bloc) => bloc.add(const ImageImportRequested(' https://cdn.test/a.png ')),
      expect: () => [const ImageImportWorking(), const ImageImportDone(file, 'https://cdn.test/a.png')],
    );

    blocTest<ImageImportBloc, ImageImportState>(
      'refuses an address that is not https before sending anything',
      build: build,
      act: (bloc) => bloc.add(const ImageImportRequested('http://cdn.test/a.png')),
      verify: (bloc) {
        expect((bloc.state as ImageImportFailed).failure.fieldError('url')?.code, 'INVALID_URL');
        verifyNever(
          () => files.importFromUrl(
            institutionId: any(named: 'institutionId'),
            url: any(named: 'url'),
          ),
        );
      },
    );

    blocTest<ImageImportBloc, ImageImportState>(
      'sends nothing for a second address while one is being copied',
      build: build,
      seed: () => const ImageImportWorking(),
      act: (bloc) => bloc.add(const ImageImportRequested('https://cdn.test/b.png')),
      expect: () => <ImageImportState>[],
      verify: (_) => verifyNever(
        () => files.importFromUrl(
          institutionId: any(named: 'institutionId'),
          url: any(named: 'url'),
        ),
      ),
    );

    blocTest<ImageImportBloc, ImageImportState>(
      'says why the server would not copy it',
      build: () {
        when(
          () => files.importFromUrl(
            institutionId: any(named: 'institutionId'),
            url: any(named: 'url'),
          ),
        ).thenThrow(const ApiFailure(statusCode: 422, code: 'URL_FETCH_FAILED', message: 'x'));
        return build();
      },
      act: (bloc) => bloc.add(const ImageImportRequested('https://cdn.test/a.png')),
      expect: () => [
        const ImageImportWorking(),
        const ImageImportFailed(ApiFailure(statusCode: 422, code: 'URL_FETCH_FAILED', message: 'x')),
      ],
    );

    blocTest<ImageImportBloc, ImageImportState>(
      'forgets the picture when cleared',
      build: build,
      seed: () => const ImageImportDone(file, 'https://cdn.test/a.png'),
      act: (bloc) => bloc.add(const ImageImportCleared()),
      expect: () => [const ImageImportIdle()],
    );
  });
}
