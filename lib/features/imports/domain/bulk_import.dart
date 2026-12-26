import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:equatable/equatable.dart';

/// What a file adds (`importType` of IMP-02).
enum ImportKind {
  students(1),
  staff(2);

  new(this.code);

  final int code;

  /// Null for a number the app does not know.
  static ImportKind? fromCode(Object? code) => values.where((kind) => kind.code == code).firstOrNull;
}

/// Where an import is (API design 16.2 `runStatus`): waiting for the worker, being read, or settled.
enum ImportStatus {
  queued,
  running,
  done,
  failed;

  /// Null for a number the app does not know.
  static ImportStatus? fromCode(Object? code) => switch (code) {
    1 => queued,
    2 => running,
    3 => done,
    4 => failed,
    _ => null,
  };

  /// The worker is finished with it: nothing more will change.
  bool get isSettled => this == done || this == failed;
}

/// A row of the file that was refused. [row] counts the header as row 1; the texts are the server's words.
class ImportRowError extends Equatable {
  const new({required this.row, required this.message, this.column, this.value, this.fix});

  final int row;

  /// Null when the row as a whole is wrong, such as one with a comma too many.
  final String? column;

  /// What the file holds in [column]; null when the cell is empty.
  final String? value;

  /// What is wrong.
  final String message;

  /// What to write instead.
  final String? fix;

  @override
  List<Object?> get props => [row, column, value, message, fix];
}

/// An import, or a check of a file, as IMP-03 tells it (API design 10.8, 16.2).
class BulkImport extends Equatable {
  const new({
    required this.id,
    required this.status,
    required this.processedRows,
    required this.importedRows,
    required this.skippedRows,
    required this.overCapacity,
    this.checkOnly = false,
    this.totalRows,
    this.rowErrors = const [],
    this.errorCode,
  });

  final String id;
  final ImportStatus status;

  /// It only checks the file: nothing of it is saved.
  final bool checkOnly;

  /// The data rows of the file; null until the worker has read it.
  final int? totalRows;
  final int processedRows;

  /// The rows added; for a check, the rows that are ready to add.
  final int importedRows;
  final int skippedRows;

  /// A section now holds more students than its capacity. A check does not say.
  final bool overCapacity;

  /// Up to 1,000 mistakes, one for each wrong column of a refused row; more rows can be refused than are listed.
  final List<ImportRowError> rowErrors;

  /// How many of the [skippedRows] have their mistakes in [rowErrors].
  int get listedRows => {for (final mistake in rowErrors) mistake.row}.length;

  /// Why a failed import read no row (`CSV_HEADER_INVALID`, `CSV_TOO_LARGE`, `CSV_UNREADABLE`, `IMPORT_FAILED`).
  final String? errorCode;

  /// The worker gave up part-way through an import: the rows it added are kept, so only the rest is to be imported
  /// again. Read for a run that adds, never for a check, which saves nothing.
  bool get stoppedPartWay => errorCode == stoppedCode;

  /// The `errorCode` of an import the worker gave up on after it had read the file.
  static const stoppedCode = 'IMPORT_FAILED';

  /// How far the worker has got, from 0 to 1; null while the rows are not counted yet.
  double? get progress {
    final total = totalRows;
    if (total == null) return null;
    return total == 0 ? 1 : processedRows / total;
  }

  @override
  List<Object?> get props => [
    id,
    status,
    checkOnly,
    totalRows,
    processedRows,
    importedRows,
    skippedRows,
    overCapacity,
    rowErrors,
    errorCode,
  ];
}

/// Imports of students and of staff from a CSV file (IMP-01 to IMP-03, IMP-05). Methods throw [ApiFailure].
abstract class ImportsRepository {
  /// IMP-01 and IMP-05: the sample file of [kind], as text.
  Future<String> template(ImportKind kind);

  /// IMP-02: starts the import of the uploaded file [fileId] into the Institution, or with [checkOnly] only a check of
  /// it, and answers with the ID to follow. Students go into the academic year [academicYearId]; staff name none.
  /// [idempotencyKey] makes a repeat of the same attempt, after a lost answer, find the first one. 404 for a file or
  /// year that is not found; 400 `INVALID_VALUE` on `fileId` for a file that is not an import file of this
  /// Institution; 422 `FILE_NOT_READY` and `YEAR_NOT_ACTIVE`; 409 `IMPORT_ALREADY_RUNNING` while another import of
  /// the Institution is on.
  Future<String> start({
    required ImportKind kind,
    required String institutionId,
    required String fileId,
    required bool checkOnly,
    required String idempotencyKey,
    String? academicYearId,
  });

  /// IMP-03: where the import is now. 404 for one that is not the caller's, or has been kept past its 7 days.
  Future<BulkImport> status(String importId);
}
