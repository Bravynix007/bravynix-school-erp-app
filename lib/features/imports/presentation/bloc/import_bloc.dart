import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_year.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_years_repository.dart';
import 'package:bravynix_school_erp/features/files/domain/file_picking.dart';
import 'package:bravynix_school_erp/features/imports/domain/bulk_import.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

sealed class ImportEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Opening the screen, and Try again after the years could not be read.
final class ImportOpened extends ImportEvent {
  const new();
}

final class ImportYearChosen extends ImportEvent {
  const new(this.id);

  final String? id;

  @override
  List<Object?> get props => [id];
}

/// The file the upload field has had checked, or null when it was removed or replaced.
final class ImportFileChosen extends ImportEvent {
  const new(this.fileId);

  final String? fileId;

  @override
  List<Object?> get props => [fileId];
}

/// Save the sample file on the phone.
final class ImportSampleRequested extends ImportEvent {
  const new();
}

/// Check the file: what would be added and what is wrong, with nothing saved.
final class ImportCheckRequested extends ImportEvent {
  const new();
}

/// Add the rows the check found ready.
final class ImportConfirmed extends ImportEvent {
  const new();
}

/// Put the file away and choose another, such as the corrected one.
final class ImportAnotherFileRequested extends ImportEvent {
  const new();
}

/// Look again after the connection was lost while the import went on.
final class ImportLookedAgain extends ImportEvent {
  const new();
}

sealed class ImportState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class ImportLoading extends ImportState {
  const new();
}

/// The years could not be read.
class ImportUnavailable extends ImportState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// Where the sample file is.
enum SampleStep { idle, saving, saved }

/// The form: the year to add the students to, and the file that went up.
class ImportForm extends ImportState {
  const new({
    required this.kind,
    this.years = const [],
    this.yearId,
    this.fileId,
    this.sample = SampleStep.idle,
    this.sampleFailure,
    this.starting = false,
    this.failure,
  });

  final ImportKind kind;

  /// Empty for staff, whose file names no year.
  final List<AcademicYear> years;
  final String? yearId;

  /// The ID of the import file the server calls Ready; null while none is.
  final String? fileId;

  final SampleStep sample;

  /// Why the sample could not be read ([ApiFailure]) or saved ([FilePickFailure]).
  final Exception? sampleFailure;
  final bool starting;

  /// The last check that was refused.
  final ApiFailure? failure;

  ImportForm copyWith({
    String? Function()? yearId,
    String? Function()? fileId,
    SampleStep? sample,
    Exception? Function()? sampleFailure,
    bool? starting,
    ApiFailure? Function()? failure,
  }) => ImportForm(
    kind: kind,
    years: years,
    yearId: yearId == null ? this.yearId : yearId(),
    fileId: fileId == null ? this.fileId : fileId(),
    sample: sample ?? this.sample,
    sampleFailure: sampleFailure == null ? this.sampleFailure : sampleFailure(),
    starting: starting ?? this.starting,
    failure: failure == null ? this.failure : failure(),
  );

  /// The form has what a check needs: a file, and for students the year.
  bool get canCheck => !starting && fileId != null && (kind == ImportKind.staff || yearId != null);

  @override
  List<Object?> get props => [kind, years, yearId, fileId, sample, sampleFailure, starting, failure];
}

/// What a check or an import was started with.
class ImportAttempt extends Equatable {
  const new({required this.form, required this.checkOnly});

  final ImportForm form;
  final bool checkOnly;

  @override
  List<Object?> get props => [form, checkOnly];
}

/// Queued or being read: [run] is the last answer, null before the first.
class ImportRunning extends ImportState {
  const new(this.importId, this.attempt, [this.run]);

  final String importId;
  final ImportAttempt attempt;
  final BulkImport? run;

  @override
  List<Object?> get props => [importId, attempt, run];
}

/// The connection was lost while it went on: it carries on at the server, and looking again asks how far it is.
class ImportLost extends ImportState {
  const new(this.importId, this.attempt, this.failure, [this.run]);

  final String importId;
  final ImportAttempt attempt;
  final ApiFailure failure;
  final BulkImport? run;

  @override
  List<Object?> get props => [importId, attempt, failure, run];
}

/// The worker is finished: a check with what it found, an import with what it added, or the reason it read no row.
class ImportFinished extends ImportState {
  const new(this.run, this.attempt, {this.starting = false, this.failure});

  final BulkImport run;
  final ImportAttempt attempt;

  /// The rows a check found ready are being sent to be added.
  final bool starting;

  /// Why adding them was refused.
  final ApiFailure? failure;

  /// A check found rows that can be added.
  bool get canAdd => run.checkOnly && run.status == ImportStatus.done && run.importedRows > 0;

  @override
  List<Object?> get props => [run, attempt, starting, failure];
}

/// Adds students or staff from a CSV file that went up: checks it first (IMP-02 with `checkOnly`), then adds the
/// correct rows when asked. Each run is followed until the worker has settled it (IMP-03): every 2 seconds at first,
/// as the server asks, then every 5. A repeat of the same attempt, after an answer that was lost, carries the same
/// Idempotency-Key, so it finds the first run.
class ImportBloc extends Bloc<ImportEvent, ImportState> {
  new(
    this._years,
    this._imports,
    this._picking, {
    required this.kind,
    required this.institutionId,
    String Function()? newKey,
    Future<void> Function(Duration)? pause,
  }) : _newKey = newKey ?? const Uuid().v4,
       _pause = pause ?? Future<void>.delayed,
       super(const ImportLoading()) {
    on<ImportOpened>(_onOpened);
    on<ImportYearChosen>((event, emit) => _change(emit, (form) => form.copyWith(yearId: () => event.id)));
    on<ImportFileChosen>((event, emit) => _change(emit, (form) => form.copyWith(fileId: () => event.fileId)));
    on<ImportSampleRequested>(_onSampleRequested);
    on<ImportCheckRequested>(_onCheckRequested);
    on<ImportConfirmed>(_onConfirmed);
    on<ImportAnotherFileRequested>(_onAnotherFile);
    on<ImportLookedAgain>(_onLookedAgain);
  }

  final AcademicYearsRepository _years;
  final ImportsRepository _imports;
  final FilePicking _picking;
  final ImportKind kind;
  final String institutionId;
  final String Function() _newKey;
  final Future<void> Function(Duration) _pause;

  static const _fast = Duration(seconds: 2);
  static const _slow = Duration(seconds: 5);

  /// How many looks come at the fast pace: 30 seconds of them.
  static const _fastLooks = 15;

  /// The key of the attempt that is on its way or was refused, kept so a repeat of it is the same attempt; null once
  /// a choice changes or the server has taken the attempt.
  String? _key;

  /// A choice changed by the person: made when nothing is on its way, and the attempt is a new one.
  void _change(Emitter<ImportState> emit, ImportForm Function(ImportForm form) apply) {
    if (state case final ImportForm form when !form.starting) {
      _key = null;
      emit(apply(form).copyWith(failure: () => null));
    }
  }

  Future<void> _onOpened(ImportOpened event, Emitter<ImportState> emit) async {
    if (kind == ImportKind.staff) return emit(const ImportForm(kind: ImportKind.staff));
    emit(const ImportLoading());
    try {
      final years = await _years.years(institutionId);
      emit(ImportForm(kind: kind, years: years, yearId: years.where((year) => year.isCurrent).firstOrNull?.id));
    } on ApiFailure catch (failure) {
      emit(ImportUnavailable(failure));
    }
  }

  Future<void> _onSampleRequested(ImportSampleRequested event, Emitter<ImportState> emit) async {
    if (state case final ImportForm form when form.sample != SampleStep.saving) {
      emit(form.copyWith(sample: SampleStep.saving, sampleFailure: () => null));
      var saved = false;
      Exception? failure;
      try {
        final sample = await _imports.template(kind);
        saved = await _picking.saveCsv('${kind.name}-sample.csv', sample);
      } on ApiFailure catch (refused) {
        failure = refused;
      } on FilePickFailure catch (refused) {
        failure = refused;
      }
      if (state case final ImportForm now) {
        emit(now.copyWith(sample: saved ? SampleStep.saved : SampleStep.idle, sampleFailure: () => failure));
      }
    }
  }

  Future<void> _onCheckRequested(ImportCheckRequested event, Emitter<ImportState> emit) async {
    if (state case final ImportForm form when form.canCheck) {
      emit(form.copyWith(starting: true, failure: () => null));
      // The form to come back to. A sample on its way is not part of it: its answer may arrive while the form is away.
      final attempt = ImportAttempt(
        form: form.copyWith(failure: () => null, sample: SampleStep.idle, sampleFailure: () => null),
        checkOnly: true,
      );
      await _start(
        attempt,
        emit,
        refused: (failure) {
          if (state case final ImportForm now) emit(now.copyWith(starting: false, failure: () => failure));
        },
      );
    }
  }

  Future<void> _onConfirmed(ImportConfirmed event, Emitter<ImportState> emit) async {
    if (state case final ImportFinished checked when checked.canAdd && !checked.starting) {
      emit(ImportFinished(checked.run, checked.attempt, starting: true));
      await _start(
        ImportAttempt(form: checked.attempt.form, checkOnly: false),
        emit,
        refused: (failure) => emit(ImportFinished(checked.run, checked.attempt, failure: failure)),
      );
    }
  }

  /// Starts [attempt] and follows it; [refused] says what to show when the server does not take it.
  Future<void> _start(
    ImportAttempt attempt,
    Emitter<ImportState> emit, {
    required void Function(ApiFailure failure) refused,
  }) async {
    final String importId;
    try {
      importId = await _imports.start(
        kind: kind,
        institutionId: institutionId,
        fileId: attempt.form.fileId!,
        academicYearId: attempt.form.yearId,
        checkOnly: attempt.checkOnly,
        idempotencyKey: _key ??= _newKey(),
      );
    } on ApiFailure catch (failure) {
      // After a refusal the server keeps, the next try is a new attempt: another import may have finished by then.
      if (failure.isStoredRefusal) _key = null;
      refused(failure);
      return;
    }
    _key = null;
    emit(ImportRunning(importId, attempt));
    await _follow(importId, attempt, emit);
  }

  void _onAnotherFile(ImportAnotherFileRequested event, Emitter<ImportState> emit) {
    if (state case final ImportFinished finished when !finished.starting) {
      _key = null;
      emit(finished.attempt.form.copyWith(fileId: () => null));
    }
  }

  Future<void> _onLookedAgain(ImportLookedAgain event, Emitter<ImportState> emit) async {
    if (state case final ImportLost lost) {
      emit(ImportRunning(lost.importId, lost.attempt, lost.run));
      await _follow(lost.importId, lost.attempt, emit, lost.run);
    }
  }

  /// Asks how the run is until it is settled, the screen goes, or the connection fails. `last` is the last answer there
  /// was (null before the first), which a failed look keeps.
  Future<void> _follow(String importId, ImportAttempt attempt, Emitter<ImportState> emit, [BulkImport? last]) async {
    var run = last;
    for (var looks = 0; !emit.isDone; looks++) {
      try {
        run = await _imports.status(importId);
      } on ApiFailure catch (failure) {
        if (!emit.isDone) emit(ImportLost(importId, attempt, failure, run));
        return;
      }
      if (emit.isDone) return;
      if (run.status.isSettled) {
        emit(ImportFinished(run, attempt));
        return;
      }
      emit(ImportRunning(importId, attempt, run));
      await _pause(looks < _fastLooks ? _fast : _slow);
    }
  }
}
