import 'package:bravynix_school_erp/features/imports/domain/bulk_import.dart';

/// An import the worker has not finished: [processed] of 10 rows done.
BulkImport importRunning({int processed = 0, bool checkOnly = false}) => BulkImport(
  id: 'm1',
  status: processed == 0 ? ImportStatus.queued : ImportStatus.running,
  checkOnly: checkOnly,
  totalRows: processed == 0 ? null : 10,
  processedRows: processed,
  importedRows: processed,
  skippedRows: 0,
  overCapacity: false,
);

const refusedRows = [
  ImportRowError(
    row: 4,
    column: 'RollNumber',
    value: '2',
    message: 'RollNumber is already used in this section',
    fix: 'Give each student in a section their own roll number.',
  ),
  ImportRowError(row: 9, message: 'Expected 7 columns but found 4'),
];

/// An import that is settled: 8 students and 2 refused rows.
const importDone = BulkImport(
  id: 'm1',
  status: ImportStatus.done,
  totalRows: 10,
  processedRows: 10,
  importedRows: 8,
  skippedRows: 2,
  overCapacity: true,
  rowErrors: refusedRows,
);

/// The check of the same file: 8 rows ready and 2 with mistakes.
const checkDone = BulkImport(
  id: 'c1',
  status: ImportStatus.done,
  checkOnly: true,
  totalRows: 10,
  processedRows: 10,
  importedRows: 8,
  skippedRows: 2,
  overCapacity: false,
  rowErrors: refusedRows,
);

/// An import that read no row.
const importRefused = BulkImport(
  id: 'm1',
  status: ImportStatus.failed,
  processedRows: 0,
  importedRows: 0,
  skippedRows: 0,
  overCapacity: false,
  errorCode: 'CSV_HEADER_INVALID',
);
