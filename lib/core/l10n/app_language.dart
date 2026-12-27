import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/foundation.dart';

/// The app's language: one it has all its texts in (PRD 11.3). It starts from the phone's language and then follows
/// the person's choice (ME-02). The API reads it from `Accept-Language`, and the phone registers it for alerts.
class AppLanguage extends ValueNotifier<String> {
  /// [offered] are the languages to choose from, by code, each with the name it gives itself; by default those of the
  /// app's texts. [initial] is the phone's language unless given.
  new({String? initial, Map<String, String>? offered})
    : this._(offered ?? _translated, initial ?? PlatformDispatcher.instance.locale.languageCode);

  new _(this.offered, String code) : super(offered.containsKey(code) ? code : 'en');

  final Map<String, String> offered;

  static Map<String, String> get _translated => {
    for (final locale in AppLocalizations.supportedLocales)
      locale.languageCode: lookupAppLocalizations(locale).languageName,
  };

  /// Takes [code], or English when the app has no texts in it.
  void use(String code) => value = offered.containsKey(code) ? code : 'en';
}
