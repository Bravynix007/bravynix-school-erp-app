import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/files/domain/file_picking.dart';
import 'package:bravynix_school_erp/features/imports/domain/bulk_import.dart';
import 'package:bravynix_school_erp/features/imports/presentation/bloc/import_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/academic_years.dart';
import '../../helpers/files.dart';
import '../../helpers/imports.dart';
import '../../helpers/mocks.dart';

const _down = ApiFailure(statusCode: 503, code: 'UNAVAILABLE', message: 'x');
const _running = ApiFailure(statusCode: 409, code: 'IMPORT_ALREADY_RUNNING', message: 'x');
const _keyBusy = ApiFailure(statusCode: 409, code: 'IDEMPOTENCY_IN_PROGRESS', message: 'x');
const _busyLater = ApiFailure(
  statusCode: 409,
  code: 'IMPORT_ALREADY_RUNNING',
  message: 'x',
  retryAfter: Duration(seconds: 5),
);

const _ready = ImportForm(kind: ImportKind.students, years: [currentYear, earlierYear], yearId: 'y1');
const _filled = ImportForm(kind: ImportKind.students, years: [currentYear, earlierYear], yearId: 'y1', fileId: 'f1');
const _checked = ImportFinished(checkDone, ImportAttempt(form: _filled, checkOnly: true));

void main() {
  late MockAcademicYearsRepository years;
  late MockImportsRepository imports;
  late FakeFilePicking picking;
  late List<Duration> pauses;
  late int keys;
  late Future<void> Function(Duration) pause;

  setUpAll(() => registerFallbackValue(ImportKind.students));

  setUp(() {
    years = MockAcademicYearsRepository();
    imports = MockImportsRepository();
    picking = FakeFilePicking();
    pauses = [];
    keys = 0;
    pause = (duration) async => pauses.add(duration);
    when(() => years.years('i1')).thenAnswer((_) async => [currentYear, earlierYear]);
  });

  ImportBloc build([ImportKind kind = ImportKind.students]) => ImportBloc(
    years,
    imports,
    picking,
    kind: kind,
    institutionId: 'i1',
    newKey: () => 'key-${++keys}',
    pause: (duration) => pause(duration),
  );

  Future<String> anyStart() => imports.start(
    kind: any(named: 'kind'),
    institutionId: any(named: 'institutionId'),
    fileId: any(named: 'fileId'),
    academicYearId: any(named: 'academicYearId'),
    checkOnly: any(named: 'checkOnly'),
    idempotencyKey: any(named: 'idempotencyKey'),
  );

  /// The keys and the check flags of the starts that were sent, in order.
  List<(String, bool)> sent() {
    final captured = verify(
      () => imports.start(
        kind: any(named: 'kind'),
        institutionId: any(named: 'institutionId'),
        fileId: any(named: 'fileId'),
        academicYearId: any(named: 'academicYearId'),
        checkOnly: captureAny(named: 'checkOnly'),
        idempotencyKey: captureAny(named: 'idempotencyKey'),
      ),
    ).captured;
    return [for (var i = 0; i < captured.length; i += 2) (captured[i + 1] as String, captured[i] as bool)];
  }

  Future<ImportBloc> filled() async {
    final bloc = build()..add(const ImportOpened());
    await bloc.stream.firstWhere((state) => state is ImportForm);
    bloc.add(const ImportFileChosen('f1'));
    await bloc.stream.firstWhere((state) => state is ImportForm && state.fileId != null);
    return bloc;
  }

  group('opening', () {
    blocTest<ImportBloc, ImportState>(
      'offers the years for students, with the current one chosen',
      build: build,
      act: (bloc) => bloc.add(const ImportOpened()),
      expect: () => [const ImportLoading(), _ready],
    );

    blocTest<ImportBloc, ImportState>(
      'chooses no year when none is current',
      setUp: () => when(() => years.years('i1')).thenAnswer((_) async => [earlierYear]),
      build: build,
      act: (bloc) => bloc.add(const ImportOpened()),
      expect: () => [
        const ImportLoading(),
        const ImportForm(kind: ImportKind.students, years: [earlierYear]),
      ],
    );

    blocTest<ImportBloc, ImportState>(
      'asks for no year for staff, and needs only a file',
      build: () => build(ImportKind.staff),
      act: (bloc) async {
        bloc.add(const ImportOpened());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ImportFileChosen('f1'));
      },
      expect: () => [
        const ImportForm(kind: ImportKind.staff),
        const ImportForm(kind: ImportKind.staff, fileId: 'f1'),
      ],
      verify: (bloc) {
        verifyNever(() => years.years(any()));
        expect((bloc.state as ImportForm).canCheck, isTrue);
      },
    );

    blocTest<ImportBloc, ImportState>(
      'says the years could not be read, and reads them again on a second try',
      setUp: () => when(() => years.years('i1')).thenThrow(_down),
      build: build,
      act: (bloc) async {
        bloc.add(const ImportOpened());
        await Future<void>.delayed(Duration.zero);
        when(() => years.years('i1')).thenAnswer((_) async => [currentYear]);
        bloc.add(const ImportOpened());
      },
      expect: () => [
        const ImportLoading(),
        const ImportUnavailable(_down),
        const ImportLoading(),
        const ImportForm(kind: ImportKind.students, years: [currentYear], yearId: 'y1'),
      ],
    );
  });

  group('the form', () {
    blocTest<ImportBloc, ImportState>(
      'takes the year the person chooses, and forgets a file that was removed',
      build: build,
      act: (bloc) async {
        bloc.add(const ImportOpened());
        await Future<void>.delayed(Duration.zero);
        bloc
          ..add(const ImportFileChosen('f1'))
          ..add(const ImportYearChosen('y0'))
          ..add(const ImportFileChosen(null));
      },
      skip: 2,
      expect: () => [
        _filled,
        _filled.copyWith(yearId: () => 'y0'),
        _ready.copyWith(yearId: () => 'y0'),
      ],
    );

    test('does not check without a file, or without a year', () async {
      when(() => years.years('i1')).thenAnswer((_) async => [earlierYear]);
      final bloc = build()..add(const ImportOpened());
      await bloc.stream.firstWhere((state) => state is ImportForm);
      bloc
        ..add(const ImportCheckRequested())
        ..add(const ImportFileChosen('f1'))
        ..add(const ImportCheckRequested());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state, isA<ImportForm>().having((form) => form.canCheck, 'canCheck', isFalse));
      verifyNever(anyStart);
      await bloc.close();
    });
  });

  group('the sample file', () {
    blocTest<ImportBloc, ImportState>(
      'is read and saved on the phone under a name of its kind',
      setUp: () => when(() => imports.template(ImportKind.staff)).thenAnswer((_) async => 'Name,Email\n'),
      build: () => build(ImportKind.staff),
      seed: () => const ImportForm(kind: ImportKind.staff),
      act: (bloc) => bloc.add(const ImportSampleRequested()),
      expect: () => [
        const ImportForm(kind: ImportKind.staff, sample: SampleStep.saving),
        const ImportForm(kind: ImportKind.staff, sample: SampleStep.saved),
      ],
      verify: (_) => expect(picking.saved, [('staff-sample.csv', 'Name,Email\n')]),
    );

    blocTest<ImportBloc, ImportState>(
      'is not said to be saved when the person backs out',
      setUp: () {
        picking.saves = false;
        when(() => imports.template(ImportKind.students)).thenAnswer((_) async => 'Name\n');
      },
      build: build,
      seed: () => _ready,
      act: (bloc) => bloc.add(const ImportSampleRequested()),
      expect: () => [_ready.copyWith(sample: SampleStep.saving), _ready],
    );

    blocTest<ImportBloc, ImportState>(
      'says when it could not be read, and tries again',
      setUp: () {
        var asked = 0;
        when(() => imports.template(ImportKind.students)).thenAnswer((_) async {
          if (asked++ == 0) throw _down;
          return 'Name\n';
        });
      },
      build: build,
      seed: () => _ready,
      act: (bloc) async {
        bloc.add(const ImportSampleRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ImportSampleRequested());
      },
      expect: () => [
        _ready.copyWith(sample: SampleStep.saving),
        _ready.copyWith(sample: SampleStep.idle, sampleFailure: () => _down),
        _ready.copyWith(sample: SampleStep.saving),
        _ready.copyWith(sample: SampleStep.saved),
      ],
    );

    test('can be asked for again after a check overtook it', () async {
      final sample = Completer<String>();
      when(() => imports.template(ImportKind.students)).thenAnswer((_) => sample.future);
      final started = Completer<String>();
      when(anyStart).thenAnswer((_) => started.future);
      when(() => imports.status('m1')).thenAnswer((_) async => checkDone);
      final bloc = await filled();
      bloc.add(const ImportSampleRequested());
      await bloc.stream.firstWhere((state) => state is ImportForm && state.sample == SampleStep.saving);
      bloc.add(const ImportCheckRequested());
      await bloc.stream.firstWhere((state) => state is ImportForm && state.starting);
      started.complete('m1');
      await bloc.stream.firstWhere((state) => state is ImportFinished);
      // The sample arrives while the form is away.
      sample.complete('Name\n');
      await Future<void>.delayed(Duration.zero);
      bloc.add(const ImportAnotherFileRequested());
      final form = await bloc.stream.firstWhere((state) => state is ImportForm) as ImportForm;
      expect(form.sample, SampleStep.idle);
      await bloc.close();
    });

    test('says when the phone would not save it', () async {
      picking.failure = const FilePickFailure(null);
      when(() => imports.template(ImportKind.students)).thenAnswer((_) async => 'Name\n');
      final bloc = build()..add(const ImportOpened());
      await bloc.stream.firstWhere((state) => state is ImportForm);
      bloc.add(const ImportSampleRequested());
      final form =
          await bloc.stream.firstWhere((state) => state is ImportForm && state.sampleFailure != null) as ImportForm;
      expect([form.sample, form.sampleFailure], [SampleStep.idle, isA<FilePickFailure>()]);
      await bloc.close();
    });
  });

  group('checking', () {
    test('sends the file as a check, with an Idempotency-Key, and follows it until it is settled', () async {
      when(anyStart).thenAnswer((_) async => 'c1');
      final runs = [importRunning(checkOnly: true), importRunning(processed: 4, checkOnly: true), checkDone];
      when(() => imports.status('c1')).thenAnswer((_) async => runs.removeAt(0));
      final bloc = await filled();
      final seen = <ImportState>[];
      final sub = bloc.stream.listen(seen.add);
      bloc.add(const ImportCheckRequested());
      await bloc.stream.firstWhere((state) => state is ImportFinished);
      await sub.cancel();
      const attempt = ImportAttempt(form: _filled, checkOnly: true);
      expect(seen, [
        _filled.copyWith(starting: true),
        const ImportRunning('c1', attempt),
        ImportRunning('c1', attempt, importRunning(checkOnly: true)),
        ImportRunning('c1', attempt, importRunning(processed: 4, checkOnly: true)),
        _checked,
      ]);
      verify(
        () => imports.start(
          kind: ImportKind.students,
          institutionId: 'i1',
          fileId: 'f1',
          academicYearId: 'y1',
          checkOnly: true,
          idempotencyKey: 'key-1',
        ),
      ).called(1);
      // The server asked to be looked at every 2 seconds.
      expect(pauses, [const Duration(seconds: 2), const Duration(seconds: 2)]);
    });

    test('looks every 2 seconds for the first 30, then every 5', () async {
      when(anyStart).thenAnswer((_) async => 'c1');
      var looks = 0;
      when(
        () => imports.status('c1'),
      ).thenAnswer((_) async => ++looks > 17 ? checkDone : importRunning(processed: 1, checkOnly: true));
      final bloc = await filled();
      bloc.add(const ImportCheckRequested());
      await bloc.stream.firstWhere((state) => state is ImportFinished);
      expect(pauses, [
        for (var i = 0; i < 15; i++) const Duration(seconds: 2),
        const Duration(seconds: 5),
        const Duration(seconds: 5),
      ]);
    });

    test('finishes with the reason when the worker read no row, with nothing to add', () async {
      when(anyStart).thenAnswer((_) async => 'm1');
      when(() => imports.status('m1')).thenAnswer((_) async => importRefused);
      final bloc = await filled();
      bloc.add(const ImportCheckRequested());
      final state = await bloc.stream.firstWhere((state) => state is ImportFinished) as ImportFinished;
      expect([state.run, state.canAdd], [importRefused, false]);
    });

    blocTest<ImportBloc, ImportState>(
      'keeps the form, with why, when it is refused, and a second try is a new attempt (a new key)',
      setUp: () => when(anyStart).thenThrow(_running),
      seed: () => _filled,
      build: build,
      act: (bloc) async {
        bloc.add(const ImportCheckRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ImportCheckRequested());
      },
      expect: () => [
        _filled.copyWith(starting: true),
        _filled.copyWith(failure: () => _running),
        _filled.copyWith(starting: true),
        _filled.copyWith(failure: () => _running),
      ],
      verify: (_) => expect(sent(), [('key-1', true), ('key-2', true)]),
    );

    // The server keeps no answer for these (no answer, 5xx, a key still being worked on, a refusal to retry later), so
    // a repeat must carry the same key to find a run that did start.
    for (final (name, failure) in <(String, ApiFailure)>[
      ('a 503', _down),
      ('an IDEMPOTENCY_IN_PROGRESS 409', _keyBusy),
      ('a 409 with a retry time', _busyLater),
    ]) {
      blocTest<ImportBloc, ImportState>(
        'a try after $name is the same attempt, with the same key',
        setUp: () => when(anyStart).thenThrow(failure),
        seed: () => _filled,
        build: build,
        act: (bloc) async {
          bloc.add(const ImportCheckRequested());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const ImportCheckRequested());
        },
        verify: (_) => expect(sent(), [('key-1', true), ('key-1', true)]),
      );
    }

    blocTest<ImportBloc, ImportState>(
      'a changed year is a new attempt, with a new key',
      setUp: () => when(anyStart).thenThrow(_down),
      seed: () => _filled,
      build: build,
      act: (bloc) async {
        bloc.add(const ImportCheckRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ImportYearChosen('y0'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ImportCheckRequested());
      },
      verify: (_) => expect(sent(), [('key-1', true), ('key-2', true)]),
    );

    test('stops following when the screen goes', () async {
      when(anyStart).thenAnswer((_) async => 'c1');
      final first = Completer<BulkImport>();
      var looks = 0;
      when(() => imports.status('c1')).thenAnswer((_) {
        looks++;
        return first.future;
      });
      final bloc = await filled();
      bloc.add(const ImportCheckRequested());
      await bloc.stream.firstWhere((state) => state is ImportRunning);
      await bloc.close();
      first.complete(importRunning(processed: 1));
      await Future<void>.delayed(Duration.zero);
      expect(looks, 1);
      expect(pauses, isEmpty);
    });
  });

  group('after a check', () {
    test('the add is a new attempt, under a key the check did not use', () async {
      var runs = 0;
      when(anyStart).thenAnswer((_) async => 'm${++runs}');
      when(() => imports.status('m1')).thenAnswer((_) async => checkDone);
      when(() => imports.status('m2')).thenAnswer((_) async => importDone);
      final bloc = await filled();
      bloc.add(const ImportCheckRequested());
      await bloc.stream.firstWhere((state) => state is ImportFinished);
      bloc.add(const ImportConfirmed());
      await bloc.stream.firstWhere((state) => state is ImportFinished && !state.attempt.checkOnly);
      expect(sent(), [('key-1', true), ('key-2', false)]);
      await bloc.close();
    });

    blocTest<ImportBloc, ImportState>(
      'adds the correct rows of the same file, under a new key',
      setUp: () {
        when(anyStart).thenAnswer((_) async => 'm1');
        when(() => imports.status('m1')).thenAnswer((_) async => importDone);
      },
      seed: () => _checked,
      build: build,
      act: (bloc) => bloc
        ..add(const ImportConfirmed())
        ..add(const ImportConfirmed()),
      expect: () => [
        ImportFinished(checkDone, _checked.attempt, starting: true),
        const ImportRunning('m1', ImportAttempt(form: _filled, checkOnly: false)),
        const ImportFinished(importDone, ImportAttempt(form: _filled, checkOnly: false)),
      ],
      verify: (_) => expect(sent(), [('key-1', false)]),
    );

    blocTest<ImportBloc, ImportState>(
      'keeps what the check found, with why, when adding is refused, and can be asked again',
      setUp: () => when(anyStart).thenThrow(_down),
      seed: () => _checked,
      build: build,
      act: (bloc) async {
        bloc.add(const ImportConfirmed());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ImportConfirmed());
      },
      expect: () => [
        ImportFinished(checkDone, _checked.attempt, starting: true),
        ImportFinished(checkDone, _checked.attempt, failure: _down),
        ImportFinished(checkDone, _checked.attempt, starting: true),
        ImportFinished(checkDone, _checked.attempt, failure: _down),
      ],
      verify: (_) => expect(sent(), [('key-1', false), ('key-1', false)]),
    );

    blocTest<ImportBloc, ImportState>(
      'adds nothing after an import, which is not a check',
      seed: () => const ImportFinished(importDone, ImportAttempt(form: _filled, checkOnly: false)),
      build: build,
      act: (bloc) => bloc.add(const ImportConfirmed()),
      expect: () => const <ImportState>[],
    );

    blocTest<ImportBloc, ImportState>(
      'goes back to the form without the file, for the corrected one',
      seed: () => _checked,
      build: build,
      act: (bloc) => bloc.add(const ImportAnotherFileRequested()),
      expect: () => [_ready],
    );
  });

  group('when the connection is lost', () {
    test('keeps the last answer, and picks up again on a second look', () async {
      when(anyStart).thenAnswer((_) async => 'c1');
      var looks = 0;
      when(() => imports.status('c1')).thenAnswer((_) async {
        looks++;
        if (looks == 2) throw _down;
        return looks == 1 ? importRunning(processed: 3, checkOnly: true) : checkDone;
      });
      final bloc = await filled();
      bloc.add(const ImportCheckRequested());
      await bloc.stream.firstWhere((state) => state is ImportLost);
      expect(bloc.state, ImportLost('c1', _checked.attempt, _down, importRunning(processed: 3, checkOnly: true)));
      bloc.add(const ImportLookedAgain());
      expect(await bloc.stream.firstWhere((state) => state is ImportFinished), _checked);
    });

    test('a second look does nothing while the run is being followed', () async {
      when(anyStart).thenAnswer((_) async => 'c1');
      // The run never settles and the next look never comes, as when the worker is slow.
      pause = (_) => Completer<void>().future;
      when(() => imports.status('c1')).thenAnswer((_) async => importRunning(processed: 1, checkOnly: true));
      final bloc = await filled();
      bloc.add(const ImportCheckRequested());
      await bloc.stream.firstWhere((state) => state is ImportRunning && state.run != null);
      bloc.add(const ImportLookedAgain());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state, isA<ImportRunning>());
      await bloc.close();
    });
  });
}
