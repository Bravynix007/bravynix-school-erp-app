import 'package:bravynix_school_erp/core/model/phone.dart';

/// The links that call a parent and open a WhatsApp chat with them, as the phone opens them.
abstract final class EnquiryLinks {
  /// `tel:+<country code><number>`.
  static Uri call(Phone phone) => Uri(scheme: 'tel', path: '+${phone.countryCode}${phone.number}');

  /// `https://wa.me/<country code><number>`, with [text] ready to send when given.
  static Uri whatsApp(Phone phone, {String? text}) =>
      Uri.https('wa.me', '/${phone.countryCode}${phone.number}', text == null ? null : {'text': text});
}
