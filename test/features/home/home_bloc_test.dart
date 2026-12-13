import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/home/domain/home_overview.dart';
import 'package:bravynix_school_erp/features/home/presentation/bloc/home_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/home.dart';
import '../../helpers/mocks.dart';

void main() {
  const scope = InstitutionHome('i1');
  const offline = ApiFailure.network();
  late MockHomeRepository home;

  setUpAll(() => registerFallbackValue(scope));
  setUp(() => home = MockHomeRepository());

  HomeBloc build() => HomeBloc(home, scope);

  group('HomeBloc', () {
    blocTest<HomeBloc, HomeState>(
      'reads the cards of its scope',
      build: () {
        when(() => home.overview(scope)).thenAnswer((_) async => adminHome);
        return build();
      },
      act: (bloc) => bloc.add(const HomeStarted()),
      expect: () => [const HomeLoading(), HomeReady(adminHome)],
    );

    blocTest<HomeBloc, HomeState>(
      'says why the cards could not be read, and reads them again on Try again',
      build: () {
        var calls = 0;
        when(() => home.overview(scope)).thenAnswer((_) async => ++calls == 1 ? throw offline : adminHome);
        return build();
      },
      act: (bloc) => bloc
        ..add(const HomeStarted())
        ..add(const HomeStarted()),
      expect: () => [const HomeLoading(), const HomeFailed(offline), const HomeLoading(), HomeReady(adminHome)],
    );

    blocTest<HomeBloc, HomeState>(
      'a refresh keeps the cards on show until the new ones are in',
      build: () {
        when(() => home.overview(scope)).thenAnswer((_) async => teacherHome);
        return build();
      },
      seed: () => HomeReady(adminHome),
      act: (bloc) => bloc.add(const HomeRefreshed()),
      expect: () => [HomeReady(adminHome, refreshing: true), HomeReady(teacherHome)],
    );

    blocTest<HomeBloc, HomeState>(
      'a refresh that fails keeps the old cards and says so',
      build: () {
        when(() => home.overview(scope)).thenThrow(offline);
        return build();
      },
      seed: () => HomeReady(adminHome),
      act: (bloc) => bloc.add(const HomeRefreshed()),
      expect: () => [HomeReady(adminHome, refreshing: true), HomeReady(adminHome, refreshFailure: offline)],
    );

    blocTest<HomeBloc, HomeState>(
      'a second refresh while one is on its way reads nothing more',
      build: () {
        when(() => home.overview(scope)).thenAnswer((_) async => adminHome);
        return build();
      },
      seed: () => HomeReady(adminHome, refreshing: true),
      act: (bloc) => bloc.add(const HomeRefreshed()),
      expect: () => <HomeState>[],
      verify: (_) => verifyNever(() => home.overview(any())),
    );

    blocTest<HomeBloc, HomeState>(
      'a refresh while the first read is on its way reads nothing more',
      build: build,
      act: (bloc) => bloc.add(const HomeRefreshed()),
      expect: () => <HomeState>[],
      verify: (_) => verifyNever(() => home.overview(any())),
    );

    blocTest<HomeBloc, HomeState>(
      'a refresh after the cards could not be read starts the read again',
      build: () {
        when(() => home.overview(scope)).thenAnswer((_) async => adminHome);
        return build();
      },
      seed: () => const HomeFailed(offline),
      act: (bloc) => bloc.add(const HomeRefreshed()),
      expect: () => [const HomeLoading(), HomeReady(adminHome)],
    );
  });
}
