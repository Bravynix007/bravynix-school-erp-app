import 'package:equatable/equatable.dart';

/// One field-level validation error from the envelope's `errors` (API design 8.1).
class FieldError extends Equatable {
  const new({required this.field, required this.code, required this.message});

  /// Reads each field defensively: a malformed entry must not throw (re-review R-A4).
  factory fromJson(Map<String, dynamic> json) => FieldError(
    field: _string(json['field']),
    code: _string(json['code']),
    message: _string(json['message']),
  );

  /// [field] is empty and may not be; the screen words it in its own language.
  const new required(String field) : this(field: field, code: requiredCode, message: '');

  static const requiredCode = 'REQUIRED';

  static String _string(Object? value) => value is String ? value : '';

  final String field;
  final String code;
  final String message;

  @override
  List<Object?> get props => [field, code, message];
}

/// Every failed API call becomes an [ApiFailure] carrying the envelope's
/// stable `code`. UI code branches on [code], never on [message]
/// (API design 7.1, 8.2).
class ApiFailure extends Equatable implements Exception {
  const new({
    required this.statusCode,
    required this.code,
    required this.message,
    this.requestId,
    this.fieldErrors = const [],
    this.details = const {},
    this.retryAfter,
  });

  /// No answer at all: offline, DNS, TLS, or the 15-second timeout.
  const new network({String message = "Can't reach the server. Check your connection and try again."})
    : this(statusCode: 0, code: networkError, message: message);

  /// No answer, and the phone has no network at all (see `OfflineInterceptor`).
  const new offline()
    : this(statusCode: 0, code: offlineError, message: 'No internet. Turn on Wi-Fi or mobile data and try again.');

  /// A form refused before it was sent: [fieldErrors] name what is to be fixed, each shown under its own field.
  const new invalid(List<FieldError> fieldErrors)
    : this(statusCode: 400, code: validationFailed, message: 'Check the fields', fieldErrors: fieldErrors);

  const new timeout()
    : this(statusCode: 0, code: timeoutError, message: 'The server took too long to answer. Try again.');

  /// The phone's Keychain or Keystore failed to read or save the sign-in.
  const new storage()
    : this(statusCode: 0, code: storageError, message: "Couldn't use this phone's secure storage. Try again.");

  /// An answer that is not the envelope (a proxy page, a 502 from the load balancer).
  const new unexpected(int statusCode, {String? requestId})
    : this(
        statusCode: statusCode,
        code: statusCode >= 500 ? 'INTERNAL_ERROR' : 'UNEXPECTED_RESPONSE',
        message: 'Something went wrong',
        requestId: requestId,
      );

  static const networkError = 'NETWORK_ERROR';
  static const timeoutError = 'TIMEOUT';
  static const offlineError = 'NO_CONNECTION';
  static const storageError = 'DEVICE_STORAGE_ERROR';
  static const validationFailed = 'VALIDATION_FAILED';

  final int statusCode;
  final String code;
  final String message;
  final String? requestId;
  final List<FieldError> fieldErrors;

  /// The error's `data`, such as `attemptsLeft`, `reason` or `storeUrl` (API design 8).
  final Map<String, dynamic> details;
  final Duration? retryAfter;

  /// The call got no answer: no network, the server out of reach, or too slow. Trying again later may work.
  bool get isNetwork => code == networkError || code == timeoutError || code == offlineError;

  /// 401 other than TOKEN_EXPIRED: sign out locally (API design 8.2).
  bool get isSessionEnded => statusCode == 401 && code != 'TOKEN_EXPIRED';

  /// 429 and 503 (502 and 504 count as 503) may be retried after [retryAfter].
  bool get isRetryable => statusCode == 429 || statusCode == 503 || statusCode == 502 || statusCode == 504;

  /// A 409 or 422 the server keeps under the request's Idempotency-Key for a day and sends again for a repeat of that
  /// key (API design 14.2, rules 4 and 7). A screen that retries after one starts a new attempt with a new key: what
  /// the refusal rests on may have changed elsewhere. A failure the server keeps nothing for (no answer, 5xx, a key
  /// still being worked on or used for another request, a try later) is not one, so its repeat keeps the key and finds
  /// a request that did go through.
  bool get isStoredRefusal =>
      (statusCode == 409 || statusCode == 422) && !code.startsWith('IDEMPOTENCY_') && retryAfter == null;

  /// The email is locked out of signing in: a new code cannot be requested
  /// until [retryAfter] has passed (API design 6.2). The fifth wrong code
  /// answers OTP_ATTEMPTS_EXCEEDED with the lock's length; without one the
  /// code is only dead.
  bool get isLockedOut => code == 'AUTH_LOCKED' || (code == 'OTP_ATTEMPTS_EXCEEDED' && retryAfter != null);

  /// 426: the app is below the minimum supported version (API design 5.2).
  bool get isUpdateRequired => statusCode == 426 || code == 'APP_UPDATE_REQUIRED';

  /// True when the refusal names at least one field and every one is among [fields], the fields a form shows. Each
  /// then shows under its own field; a refusal that names a field the form does not show (`classesOffered[1]`, an ID
  /// the app sent) would show nowhere, so the screen says it above the form instead.
  bool namesOnly(Set<String> fields) =>
      fieldErrors.isNotEmpty && fieldErrors.every((error) => fields.contains(error.field));

  /// Refused because the app holds an old copy of the record: changed meanwhile (409 VERSION_CONFLICT, API design 8.2)
  /// or gone (404). A screen that opened a form from a list reads the list again.
  bool get outdatesCopy => code == 'VERSION_CONFLICT' || code == 'NOT_FOUND';

  /// Refused to the caller (403: FORBIDDEN, NOT_ASSIGNED, CHILD_ACCESS_BLOCKED and the like). Asking again gives the same
  /// answer, so a screen says so and offers no Retry.
  bool get refused => statusCode == 403;

  FieldError? fieldError(String field) {
    for (final error in fieldErrors) {
      if (error.field == field) return error;
    }
    return null;
  }

  @override
  List<Object?> get props => [statusCode, code, message, requestId, fieldErrors, details, retryAfter];

  @override
  String toString() => 'ApiFailure($statusCode $code: $message, requestId: $requestId)';
}
