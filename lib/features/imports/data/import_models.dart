import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/features/imports/domain/bulk_import.dart';

/// Reads the answers of IMP-02 and IMP-03.
abstract final class ImportModels {
  /// IMP-02: the ID of the import that was queued.
  static String importId(Object? raw) => jsonObject(raw)['importId'] as String;

  /// IMP-03: the operation resource (API design 16.2) of an import.
  static BulkImport run(Object? raw) {
    final json = jsonObject(raw);
    final result = jsonObject(json['result']);
    final error = json['error'];
    return BulkImport(
      id: json['id'] as String,
      status: ImportStatus.fromCode(json['runStatus']) ?? (throw const FormatException('Unknown runStatus')),
      checkOnly: json['checkOnly'] as bool,
      totalRows: (result['totalRows'] as num?)?.toInt(),
      processedRows: (result['processedRows'] as num).toInt(),
      importedRows: (result['importedRows'] as num).toInt(),
      skippedRows: (result['skippedRows'] as num).toInt(),
      overCapacity: result['overCapacity'] as bool,
      rowErrors: [for (final item in jsonList(result['rowErrors'])) _rowError(jsonObject(item))],
      errorCode: error == null ? null : jsonObject(error)['code'] as String,
    );
  }

  static ImportRowError _rowError(Map<String, dynamic> json) => ImportRowError(
    row: (json['row'] as num).toInt(),
    column: json['column'] as String?,
    value: json['value'] as String?,
    message: json['message'] as String,
    fix: json['fix'] as String?,
  );
}
