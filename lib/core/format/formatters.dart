import 'package:bravynix_school_erp/core/format/money.dart';

/// Display formats from PRD 11.2 and DESIGN.md 6: dates DD-MM-YYYY, times
/// 24 h in India Standard Time, money in Indian grouping (₹1,24,500.00).
abstract final class Formatters {
  /// Every Institution runs on IST, which has no daylight saving (DDD principle 10).
  static const _ist = Duration(hours: 5, minutes: 30);

  static String _two(int value) => value.toString().padLeft(2, '0');

  static final _schoolDay = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  /// A school day `2026-10-23` as a local date with no time of day, so no time zone shifts it; null when [day] is not
  /// written `YYYY-MM-DD` (the API's day, API design 5.4).
  static DateTime? parseDay(String day) {
    final match = _schoolDay.firstMatch(day);
    return match == null ? null : DateTime(int.parse(match[1]!), int.parse(match[2]!), int.parse(match[3]!));
  }

  /// A school day `2026-10-23` → `23-10-2026`, with no time zone shift.
  static String schoolDate(String day) {
    final match = _schoolDay.firstMatch(day);
    return match == null ? day : '${match[3]}-${match[2]}-${match[1]}';
  }

  /// A day chosen on a calendar → `2026-10-23`, with no time zone shift: the day is the one that was picked.
  static String isoDay(DateTime day) => '${day.year.toString().padLeft(4, '0')}-${_two(day.month)}-${_two(day.day)}';

  /// The month of a day → `2026-10`: what the API takes for a calendar month.
  static String isoMonth(DateTime day) => '${day.year.toString().padLeft(4, '0')}-${_two(day.month)}';

  /// A time of day chosen on a clock → `09:05`, 24 hours: what the API takes and shows for a period's start and end.
  static String clockTime(int hour, int minute) => '${_two(hour)}:${_two(minute)}';

  /// The school day an instant falls on in IST, `2026-10-23`: what a due date is compared with.
  static String schoolDay(DateTime value) {
    final ist = value.toUtc().add(_ist);
    return '${ist.year.toString().padLeft(4, '0')}-${_two(ist.month)}-${_two(ist.day)}';
  }

  /// The hour of the day, 0 to 23, in IST at an instant: what "Good morning" is told from.
  static int schoolHour(DateTime value) => value.toUtc().add(_ist).hour;

  /// The minute of the day, 0 to 1439, in IST at an instant: where a period of the timetable stands.
  static int schoolMinuteOfDay(DateTime value) {
    final ist = value.toUtc().add(_ist);
    return ist.hour * 60 + ist.minute;
  }

  /// An instant → `23-10-2026 10:15` in IST.
  static String instant(DateTime value) {
    final ist = value.toUtc().add(_ist);
    return '${_two(ist.day)}-${_two(ist.month)}-${ist.year} ${_two(ist.hour)}:${_two(ist.minute)}';
  }

  /// A file size → `812 B`, `412 KB`, `1.2 MB`: the sizes the server takes, up to 5 MB (API design 15.4).
  static String fileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
    final tenths = (bytes * 10 / (1024 * 1024)).round();
    return '${tenths ~/ 10}.${tenths % 10} MB';
  }

  /// Money arrives as an exact decimal string ("124500.00", API design 7.3)
  /// and is formatted without passing through a double.
  static String money(String amount) {
    final match = RegExp(r'^(-?)(\d+)(?:\.(\d{1,2}))?$').firstMatch(amount.trim());
    if (match == null) return amount;
    final sign = match[1]!;
    final integer = match[2]!.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final fraction = (match[3] ?? '').padRight(2, '0');
    return '$sign₹${_groupIndian(integer)}.$fraction';
  }

  /// [money] in whole rupees, with the paise left out (not rounded): for a headline figure on a tile, where the Fees
  /// screens show the exact amount.
  static String rupees(String amount) {
    try {
      final exact = formatRupees(amount);
      return exact.substring(0, exact.length - '.00'.length);
    } on FormatException {
      return amount;
    }
  }

  /// A whole number the Indian way, 1,24,500: for a count of students on a tile.
  static String count(int value) => '${value < 0 ? '-' : ''}${_groupIndian(value.abs().toString())}';

  /// 1,24,500: the last three digits, then pairs.
  static String _groupIndian(String digits) {
    if (digits.length <= 3) return digits;
    final head = digits.substring(0, digits.length - 3);
    final tail = digits.substring(digits.length - 3);
    final pairs = <String>[];
    for (var end = head.length; end > 0; end -= 2) {
      pairs.insert(0, head.substring(end - 2 < 0 ? 0 : end - 2, end));
    }
    return '${pairs.join(',')},$tail';
  }
}
