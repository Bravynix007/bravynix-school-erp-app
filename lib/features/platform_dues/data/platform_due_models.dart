import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/features/platform_dues/domain/platform_due.dart';

/// JSON → domain for BIL-01 to BIL-05. Unknown fields are ignored, as /v1 only ever adds fields (API design 5.2).
abstract final class PlatformDueModels {
  static DueStatus _status(Map<String, dynamic> json) =>
      DueStatus.fromCode(json['dueStatus']) ?? (throw FormatException('Unknown due status ${json['dueStatus']}'));

  static PlatformDueLine line(Object? raw) {
    final json = jsonObject(raw);
    return PlatformDueLine(
      id: json['id'] as String,
      invoiceNo: json['invoiceNo'] as String,
      institutionName: jsonObject(json['institution'])['name'] as String,
      periodStartDate: json['periodStartDate'] as String,
      periodEndDate: json['periodEndDate'] as String,
      totalAmount: json['totalAmount'] as String,
      status: _status(json),
      dueDate: json['dueDate'] as String?,
      paidDate: json['paidDate'] as String?,
      paymentMode: PaymentMode.fromCode(json['paymentMode']),
      paymentReference: json['paymentReference'] as String?,
    );
  }

  static PlatformDue due(Object? raw) {
    final json = jsonObject(raw);
    final base = line(json);
    return PlatformDue(
      id: base.id,
      invoiceNo: base.invoiceNo,
      institutionName: base.institutionName,
      periodStartDate: base.periodStartDate,
      periodEndDate: base.periodEndDate,
      totalAmount: base.totalAmount,
      status: base.status,
      dueDate: base.dueDate,
      paidDate: base.paidDate,
      paymentMode: base.paymentMode,
      paymentReference: base.paymentReference,
      studentCount: (json['studentCount'] as num).toInt(),
      ratePerStudentAmount: json['ratePerStudentAmount'] as String,
      baseAmount: json['baseAmount'] as String,
      adjustmentAmount: json['adjustmentAmount'] as String,
      adjustmentNote: json['adjustmentNote'] as String?,
      // A server from before the receipt sends neither: there is nothing to open.
      receiptAvailable: json['receiptAvailable'] as bool? ?? false,
      paymentProofAvailable: json['paymentProofAvailable'] as bool? ?? false,
    );
  }

  /// The link that saves a due's receipt or payment proof (BIL-04, BIL-05); the viewer reads the file through it too.
  static Uri fileLink(Object? raw) => Uri.parse(jsonObject(raw)['downloadUrl'] as String);

  static PlatformDues dues(Object? raw) {
    final json = jsonObject(raw);
    final banner = jsonObject(json['banner']);
    return PlatformDues(
      totalDueAmount: banner['totalDueAmount'] as String,
      hasOpenDues: banner['hasOpenDues'] as bool,
      dues: [for (final item in jsonList(json['dues'])) line(item)],
    );
  }

  static PlatformPriceRate _rate(Object? raw) {
    final json = jsonObject(raw);
    return PlatformPriceRate(
      ratePerStudentAmount: json['ratePerStudentAmount'] as String,
      effectiveFromDate: json['effectiveFromDate'] as String,
    );
  }

  static InstitutionPriceRates _institutionRates(Object? raw) {
    final json = jsonObject(raw);
    final institution = jsonObject(json['institution']);
    final inForce = json['rateInForce'];
    return InstitutionPriceRates(
      institutionId: institution['id'] as String,
      institutionName: institution['name'] as String,
      rateInForce: inForce == null ? null : _rate(inForce),
      upcomingRates: [for (final rate in jsonList(json['upcomingRates'])) _rate(rate)],
    );
  }

  static List<InstitutionPriceRates> priceRates(Object? raw) => [
    for (final item in jsonList(raw)) _institutionRates(item),
  ];
}
