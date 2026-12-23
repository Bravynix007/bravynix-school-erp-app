import 'package:equatable/equatable.dart';

/// Build-time configuration, read from `--dart-define-from-file=config/prod.json`.
/// Nothing secret belongs here: the values are compiled into the app.
class AppConfig extends Equatable {
  const new({required this.apiBaseUrl});

  factory fromEnvironment() => AppConfig.resolve(const String.fromEnvironment('API_BASE_URL'));

  /// Checks the compiled-in value. Every build, debug or release, must come
  /// with its config file, so the app never starts without an API to talk to.
  factory resolve(String apiBaseUrl) {
    if (apiBaseUrl.isEmpty) throw StateError('Build with --dart-define-from-file=config/prod.json');
    return AppConfig(apiBaseUrl: apiBaseUrl)..validate();
  }

  /// The API's `/v1` base (API design 5.1).
  final String apiBaseUrl;

  /// An absolute HTTPS URL ending in `/v1` (API design 5.1).
  void validate() {
    final uri = Uri.tryParse(apiBaseUrl);
    if (uri == null || !uri.hasScheme || !uri.path.endsWith('/v1')) {
      throw StateError('API_BASE_URL must be an absolute URL ending in /v1, got "$apiBaseUrl"');
    }
    if (uri.scheme != 'https') throw StateError('API_BASE_URL must use HTTPS');
  }

  @override
  List<Object?> get props => [apiBaseUrl];
}
