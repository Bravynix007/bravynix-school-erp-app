import 'package:bravynix_school_erp/core/format/money.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_account.dart';

/// What is wrong with an amount typed in one of the Modify Fees sheets.
enum FeeAdjustProblem {
  /// Not an amount (empty, a letter, more than two decimals, a minus sign).
  invalidAmount,

  /// A discount that takes more than there is to pay: "Discount cannot exceed total fee".
  exceedsTotal,
}

/// The most the additional discount can be: what the categories leave to pay after their own discounts (FEE-08).
int maxConcessionPaise(FeeAccount account) =>
    (paiseOf(account.breakdown.baseAmount) ?? 0) - (paiseOf(account.breakdown.categoryDiscountAmount) ?? 0);

/// The Total Payable the sheet shows while the person types: what the categories leave to pay less [typed] discount; null
/// while [typed] is not an amount.
int? newTotalPaise(FeeAccount account, String typed) {
  final amount = _amountPaise(typed);
  return amount == null ? null : maxConcessionPaise(account) - amount;
}

/// Checks the additional discount typed in the Modify Fees sheet; null when it can be sent.
FeeAdjustProblem? checkConcession(FeeAccount account, String typed) {
  final amount = _amountPaise(typed);
  if (amount == null) return FeeAdjustProblem.invalidAmount;
  return amount > maxConcessionPaise(account) ? FeeAdjustProblem.exceedsTotal : null;
}

/// The most a student can be given off [line]: what it costs after the structure's own discount (FEE-10). The server
/// also takes the other discounts into account.
int maxLineDiscountPaise(FeeBreakdownLine line) =>
    (paiseOf(line.baseAmount) ?? 0) - (paiseOf(line.structureDiscountAmount) ?? 0);

/// Checks the discount typed for one category; null when it can be sent.
FeeAdjustProblem? checkLineDiscount(FeeBreakdownLine line, String typed) {
  final amount = _amountPaise(typed);
  if (amount == null) return FeeAdjustProblem.invalidAmount;
  return amount > maxLineDiscountPaise(line) ? FeeAdjustProblem.exceedsTotal : null;
}

/// Where the instalment amounts typed stand against the total payable.
class FeeInstalmentCheck {
  const new({required this.invalid, required this.sumPaise, required this.totalPaise});

  /// The positions of the fields that are not amounts. `0.00` is an amount and is accepted: that instalment then reads
  /// as paid.
  final Set<int> invalid;
  final int sumPaise;
  final int totalPaise;

  /// What is still to be shared out: positive when the amounts fall short, negative when they are too much.
  int get differencePaise => totalPaise - sumPaise;

  bool get addsUp => invalid.isEmpty && differencePaise == 0;
}

/// Adds up the instalments typed and checks each is an amount (FEE-11).
FeeInstalmentCheck checkInstalments(FeeAccount account, List<String> typed) {
  final invalid = <int>{};
  var sum = 0;
  for (final (index, text) in typed.indexed) {
    final amount = _amountPaise(text);
    if (amount == null) {
      invalid.add(index);
    } else {
      sum += amount;
    }
  }
  return FeeInstalmentCheck(
    invalid: invalid,
    sumPaise: sum,
    totalPaise: paiseOf(account.summary.totalPayableAmount) ?? 0,
  );
}

/// [typed] as the API writes money ("2000" is "2000.00"); only for an amount [checkConcession] and the like accepted.
String apiAmount(String typed) => decimalOfPaise(_amountPaise(typed)!);

/// Whole paise of [typed], or null for anything that is not an amount of zero or more.
int? _amountPaise(String typed) {
  final paise = paiseOf(typed);
  return paise == null || paise < 0 ? null : paise;
}
