/// Money as the API sends it: a decimal string with at most two decimals
/// ("1250.00"), never a floating-point number (SDD, Money). It is formatted
/// with Indian digit grouping, `₹1,24,500.00`, by working on the digits, so no
/// rounding or binary fraction can change a paisa.
final RegExp _decimal = RegExp(r'^(-?)(\d+)(?:\.(\d{1,2}))?$');

/// Whether [decimal] is zero, however it is written ("0", "0.00", "-0.0").
bool isZeroAmount(String decimal) => RegExp(r'^-?0+(\.0+)?$').hasMatch(decimal.trim());

/// Formats [decimal] ("124500", "124500.5", "-250.00") as `₹1,24,500.00`.
/// A negative amount is `-₹250.00`. Throws [FormatException] for anything that
/// is not a plain decimal with up to two decimals, rather than showing a wrong
/// amount.
String formatRupees(String decimal, {bool withSymbol = true}) {
  final match = _decimal.firstMatch(decimal.trim());
  if (match == null) throw FormatException('Not a money amount with up to two decimals', decimal);
  final negative = match.group(1) == '-';
  final whole = match.group(2)!.replaceFirst(RegExp(r'^0+(?=\d)'), '');
  final paise = (match.group(3) ?? '').padRight(2, '0');
  final isZero = RegExp(r'^0+$').hasMatch(whole) && paise == '00';
  final sign = negative && !isZero ? '-' : '';
  return '$sign${withSymbol ? '₹' : ''}${groupIndian(whole)}.$paise';
}

/// 1234567 -> 12,34,567: the last three digits, then pairs. Digits only.
String groupIndian(String digits) {
  if (digits.length <= 3) return digits;
  final head = digits.substring(0, digits.length - 3);
  final tail = digits.substring(digits.length - 3);
  final pairs = <String>[];
  for (var end = head.length; end > 0; end -= 2) {
    pairs.insert(0, head.substring(end - 2 < 0 ? 0 : end - 2, end));
  }
  return '${pairs.join(',')},$tail';
}

/// The whole paise in [decimal] ("1250.5" is 125050), so sums and comparisons are made in integers and never in floating
/// point. Null for anything that is not a plain decimal with up to two decimals.
int? paiseOf(String decimal) {
  final match = _decimal.firstMatch(decimal.trim());
  if (match == null) return null;
  final paise = int.parse(match.group(2)!) * 100 + int.parse((match.group(3) ?? '').padRight(2, '0'));
  return match.group(1) == '-' ? -paise : paise;
}

/// [paise] as the API writes money: whole rupees, a point and two decimals (125050 is "1250.50").
String decimalOfPaise(int paise) {
  final sign = paise < 0 ? '-' : '';
  final absolute = paise.abs();
  return '$sign${absolute ~/ 100}.${(absolute % 100).toString().padLeft(2, '0')}';
}

/// How much of the fees is collected as a whole percent to say aloud and show, from the exact [collected] and [pending]
/// amounts: 99.6 is not "100%" while something is pending, nor 0.4 "0%" once something is collected, as a head would
/// read those as all paid or none paid. Null while [percent] (0 to 100) is null, which is while nothing is billed.
int? shownPercentOf({required String collected, required String pending, required double? percent}) {
  final whole = percent?.round();
  if (whole == null) return null;
  final collectedPaise = paiseOf(collected) ?? 0;
  final pendingPaise = paiseOf(pending) ?? 0;
  return collectedPaise > 0 && pendingPaise > 0 ? whole.clamp(1, 99) : whole;
}
