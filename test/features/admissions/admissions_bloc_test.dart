import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/bloc/paged_list_bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/paging/items_page.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/bloc/enquiries_bloc.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/bloc/enquiry_filters_bloc.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/bloc/enquiry_form_bloc.dart';
import 'package:bravynix_school_erp/features/staff/domain/staff_member.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/academic_years.dart';
import '../../helpers/admissions.dart';
import '../../helpers/classes.dart';
import '../../helpers/mocks.dart';
import '../../helpers/staff.dart';

const _down = ApiFailure(statusCode: 503, code: 'UNAVAILABLE', message: 'x');
const _converted = ApiFailure(statusCode: 409, code: 'ENQUIRY_ALREADY_CONVERTED', message: 'x');

typedef _Loaded = PagedListLoaded<Enquiry>;

void main() {
  late MockAdmissionsRepository admissions;
  late MockAcademicYearsRepository years;
  late MockClassesRepository classes;
  late MockStaffRepository staff;

  setUpAll(() {
    registerFallbackValue(const EnquiryFilter());
    registerFallbackValue(quickDraft);
    registerFallbackValue(enquiry());
  });
  setUp(() {
    admissions = MockAdmissionsRepository();
    years = MockAcademicYearsRepository();
    classes = MockClassesRepository();
    staff = MockStaffRepository();
  });

  group('EnquiriesBloc', () {
    EnquiriesBloc build() => EnquiriesBloc(admissions, 'i1');

    void list(List<Enquiry> rows) => when(
      () => admissions.enquiries(
        'i1',
        page: any(named: 'page'),
        query: any(named: 'query'),
        filter: any(named: 'filter'),
      ),
    ).thenAnswer((_) async => ItemsPage(rows, page: 1, totalPages: 1));

    blocTest<EnquiriesBloc, PagedListState<Enquiry>>(
      'reads the first page of its Institution',
      setUp: () => list([enquiry()]),
      build: build,
      act: (bloc) => bloc.add(const PagedListRequested()),
      expect: () => [
        const PagedListLoading<Enquiry>(),
        _Loaded([enquiry()]),
      ],
    );

    blocTest<EnquiriesBloc, PagedListState<Enquiry>>(
      'reads again with the group chosen, and not at all for the filter it already has',
      setUp: () => list([]),
      build: build,
      act: (bloc) => bloc
        ..add(const EnquiriesFiltered(EnquiryFilter(group: EnquiryGroup.pending)))
        ..add(const EnquiriesFiltered(EnquiryFilter(group: EnquiryGroup.pending))),
      expect: () => [const PagedListLoading<Enquiry>(), const _Loaded([])],
      verify: (_) => verify(
        () => admissions.enquiries(
          'i1',
          query: any(named: 'query'),
          filter: const EnquiryFilter(group: EnquiryGroup.pending),
        ),
      ).called(1),
    );

    blocTest<EnquiriesBloc, PagedListState<Enquiry>>(
      'a filter chosen while a removal is on its way reads nothing, and keeps the outcome of the removal',
      setUp: () => list([enquiry()]),
      build: build,
      seed: () => _Loaded([enquiry()], busyId: 'q1'),
      act: (bloc) => bloc.add(const EnquiriesFiltered(EnquiryFilter(group: EnquiryGroup.pending))),
      expect: () => <PagedListState<Enquiry>>[],
      verify: (_) => verifyNever(
        () => admissions.enquiries(
          any(),
          page: any(named: 'page'),
          query: any(named: 'query'),
          filter: any(named: 'filter'),
        ),
      ),
    );

    blocTest<EnquiriesBloc, PagedListState<Enquiry>>(
      'removes an enquiry and reads the list again, naming the one removed',
      setUp: () {
        list([]);
        when(() => admissions.remove('q1')).thenAnswer((_) async {});
      },
      build: build,
      seed: () => _Loaded([enquiry()]),
      act: (bloc) => bloc.add(EnquiryRemoved(enquiry())),
      expect: () => [
        _Loaded([enquiry()], busyId: 'q1'),
        _Loaded(const [], changed: enquiry()),
      ],
    );

    blocTest<EnquiriesBloc, PagedListState<Enquiry>>(
      'says why a removal was refused, and keeps the list as it reads now',
      setUp: () {
        list([enquiry()]);
        when(() => admissions.remove('q1')).thenThrow(_converted);
      },
      build: build,
      seed: () => _Loaded([enquiry()]),
      act: (bloc) => bloc.add(EnquiryRemoved(enquiry())),
      expect: () => [
        _Loaded([enquiry()], busyId: 'q1'),
        _Loaded([enquiry()], actionFailure: _converted),
      ],
    );
  });

  group('EnquiryFiltersBloc', () {
    blocTest<EnquiryFiltersBloc, EnquiryFiltersState>(
      'reads the years of the Institution and starts with no filter',
      setUp: () => when(() => years.years('i1')).thenAnswer((_) async => [earlierYear, currentYear]),
      build: () => EnquiryFiltersBloc(years, 'i1'),
      act: (bloc) => bloc.add(const EnquiryFiltersStarted()),
      expect: () => [
        const EnquiryFiltersLoading(),
        const EnquiryFiltersReady([earlierYear, currentYear]),
      ],
    );

    blocTest<EnquiryFiltersBloc, EnquiryFiltersState>(
      'chooses a year and a group one at a time, and lets the year go',
      build: () => EnquiryFiltersBloc(years, 'i1'),
      seed: () => const EnquiryFiltersReady([currentYear]),
      act: (bloc) => bloc
        ..add(const EnquiryFiltersYearChosen('y1'))
        ..add(const EnquiryFiltersGroupChosen(EnquiryGroup.joined))
        ..add(const EnquiryFiltersYearChosen(null)),
      expect: () => [
        const EnquiryFiltersReady([currentYear], filter: EnquiryFilter(academicYearId: 'y1')),
        const EnquiryFiltersReady(
          [currentYear],
          filter: EnquiryFilter(academicYearId: 'y1', group: EnquiryGroup.joined),
        ),
        const EnquiryFiltersReady([currentYear], filter: EnquiryFilter(group: EnquiryGroup.joined)),
      ],
    );

    blocTest<EnquiryFiltersBloc, EnquiryFiltersState>(
      'says that the years could not be read',
      setUp: () => when(() => years.years('i1')).thenThrow(_down),
      build: () => EnquiryFiltersBloc(years, 'i1'),
      act: (bloc) => bloc.add(const EnquiryFiltersStarted()),
      expect: () => [const EnquiryFiltersLoading(), const EnquiryFiltersFailed(_down)],
    );

    blocTest<EnquiryFiltersBloc, EnquiryFiltersState>(
      'reads the years again after a failure, and then offers them',
      setUp: () {
        var calls = 0;
        when(() => years.years('i1')).thenAnswer((_) async {
          if (calls++ == 0) throw _down;
          return [currentYear];
        });
      },
      build: () => EnquiryFiltersBloc(years, 'i1'),
      act: (bloc) async {
        bloc.add(const EnquiryFiltersStarted());
        await bloc.stream.firstWhere((state) => state is EnquiryFiltersFailed);
        bloc.add(const EnquiryFiltersStarted());
      },
      expect: () => [
        const EnquiryFiltersLoading(),
        const EnquiryFiltersFailed(_down),
        const EnquiryFiltersLoading(),
        const EnquiryFiltersReady([currentYear]),
      ],
    );
  });

  group('EnquiryFormBloc', () {
    EnquiryFormBloc build({Enquiry? existing}) =>
        EnquiryFormBloc(admissions, classes, staff, institutionId: 'i1', existing: existing);

    const fields = EnquiryFields(
      firstName: '  Asha ',
      classId: 'k1',
      phoneCode: '+91',
      phoneNumber: '98765 43210',
      email: ' parent@example.com ',
    );
    const options = EnquiryOptions(
      classes: [class1],
      staff: [EnquiryStaff(id: 'f1', name: 'Kavya Nair')],
    );

    void options_() {
      when(() => classes.classes('i1')).thenAnswer((_) async => [class1]);
      when(
        () => staff.staff('i1', page: any(named: 'page')),
      ).thenAnswer((_) async => const ItemsPage([kavya, ravi], page: 1, totalPages: 1));
    }

    blocTest<EnquiryFormBloc, EnquiryFormState>(
      'offers the classes and the staff who are not blocked',
      setUp: options_,
      build: build,
      act: (bloc) => bloc.add(const EnquiryFormStarted()),
      expect: () => [const EnquiryFormLoading(), const EnquiryFormEditing(options)],
    );

    blocTest<EnquiryFormBloc, EnquiryFormState>(
      'reads every page of the staff',
      setUp: () {
        when(() => classes.classes('i1')).thenAnswer((_) async => [class1]);
        when(
          () => staff.staff('i1'),
        ).thenAnswer((_) async => const ItemsPage([kavya], page: 1, totalPages: 2));
        when(() => staff.staff('i1', page: 2)).thenAnswer(
          (_) async => ItemsPage([kavya.copyWithId('f3', 'Meena')], page: 2, totalPages: 2),
        );
      },
      build: build,
      act: (bloc) => bloc.add(const EnquiryFormStarted()),
      verify: (bloc) => expect(
        [for (final member in (bloc.state as EnquiryFormEditing).options.staff) member.name],
        ['Kavya Nair', 'Meena Nair'],
      ),
    );

    blocTest<EnquiryFormBloc, EnquiryFormState>(
      'says that what it chooses from could not be read',
      setUp: () => when(() => classes.classes('i1')).thenThrow(_down),
      build: build,
      act: (bloc) => bloc.add(const EnquiryFormStarted()),
      expect: () => [const EnquiryFormLoading(), const EnquiryFormLoadFailed(_down)],
    );

    blocTest<EnquiryFormBloc, EnquiryFormState>(
      'adds an enquiry with the text trimmed and the phone as the API wants it',
      setUp: () => when(() => admissions.create('i1', any())).thenAnswer((_) async => enquiry()),
      build: build,
      seed: () => const EnquiryFormEditing(options),
      act: (bloc) => bloc.add(const EnquiryFormSubmitted(fields)),
      expect: () => [const EnquiryFormEditing(options, saving: true), EnquiryFormSaved(enquiry())],
      verify: (_) => verify(() => admissions.create('i1', quickDraft)).called(1),
    );

    blocTest<EnquiryFormBloc, EnquiryFormState>(
      'changes the enquiry it was given, from the version it holds',
      setUp: () => when(() => admissions.update(any(), any())).thenAnswer((_) async => enquiry()),
      build: () => build(existing: enquiry()),
      seed: () => const EnquiryFormEditing(options),
      act: (bloc) => bloc.add(const EnquiryFormSubmitted(fields)),
      expect: () => [const EnquiryFormEditing(options, saving: true), EnquiryFormSaved(enquiry())],
      verify: (_) {
        verify(() => admissions.update(enquiry(), quickDraft)).called(1);
        verifyNever(() => admissions.create(any(), any()));
      },
    );

    blocTest<EnquiryFormBloc, EnquiryFormState>(
      'names a missing name, class, number and email before anything is sent',
      build: build,
      seed: () => const EnquiryFormEditing(options),
      act: (bloc) => bloc.add(
        const EnquiryFormSubmitted(EnquiryFields(firstName: ' ', phoneCode: '91', phoneNumber: '', email: '')),
      ),
      expect: () => [
        isA<EnquiryFormEditing>().having(
          (state) => [for (final error in state.failure!.fieldErrors) error.field],
          'fields',
          ['studentFirstName', 'classId', 'studentPhone.number', 'email'],
        ),
      ],
      verify: (_) => verifyNever(() => admissions.create(any(), any())),
    );

    blocTest<EnquiryFormBloc, EnquiryFormState>(
      'keeps the form open and says why a save was refused',
      setUp: () => when(() => admissions.create('i1', any())).thenThrow(_converted),
      build: build,
      seed: () => const EnquiryFormEditing(options),
      act: (bloc) => bloc.add(const EnquiryFormSubmitted(fields)),
      expect: () => [
        const EnquiryFormEditing(options, saving: true),
        const EnquiryFormEditing(options, failure: _converted),
      ],
    );

    blocTest<EnquiryFormBloc, EnquiryFormState>(
      'ignores a second tap while one is on its way',
      build: build,
      seed: () => const EnquiryFormEditing(options, saving: true),
      act: (bloc) => bloc.add(const EnquiryFormSubmitted(fields)),
      expect: () => <EnquiryFormState>[],
    );
  });
}

extension on StaffSummary {
  StaffSummary copyWithId(String id, String firstName) => StaffSummary(
    id: id,
    firstName: firstName,
    lastName: lastName,
    classCategoryId: classCategoryId,
    mobile: mobile,
    isBlocked: false,
  );
}
