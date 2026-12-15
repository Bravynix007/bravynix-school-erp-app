import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';

/// JSON → domain for the auth answers (API design 10.1, 10.2). Unknown fields
/// are ignored, as /v1 only ever adds fields (API design 5.2).
abstract final class AuthModels {
  static OtpRequested otpRequested(Object? json) {
    final map = jsonObject(json);
    return OtpRequested(
      resendAfter: Duration(seconds: (map['resendAfterSeconds'] as num?)?.toInt() ?? 60),
      expiresIn: Duration(seconds: (map['expiresInSeconds'] as num?)?.toInt() ?? 600),
    );
  }

  static AuthTokens tokens(Object? json) {
    final map = jsonObject(json);
    return AuthTokens(accessToken: map['accessToken'] as String, refreshToken: map['refreshToken'] as String);
  }

  static Person person(Object? json) {
    final map = jsonObject(json);
    return Person(
      id: map['id'] as String,
      email: map['email'] as String,
      firstName: map['firstName'] as String?,
      lastName: map['lastName'] as String?,
      preferredLanguage: map['preferredLanguage'] as String? ?? 'en',
    );
  }

  static AuthContext? context(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final role = RoleCode.fromCode((json['roleCode'] as num?)?.toInt());
    if (role == null) return null;
    return AuthContext(
      role: role,
      societyId: json['societyId'] as String?,
      societyName: json['societyName'] as String?,
      staffMemberId: json['staffMemberId'] as String?,
      homeInstitutionId: json['homeInstitutionId'] as String?,
      isBlocked: json['isBlocked'] as bool? ?? false,
      children: [
        for (final child in (json['children'] as List<dynamic>? ?? const []))
          if (child is Map<String, dynamic>)
            LinkedChild(
              studentId: child['studentId'] as String,
              firstName: child['firstName'] as String,
              lastName: child['lastName'] as String?,
              photoFileId: child['photoFileId'] as String?,
              institutionName: child['institutionName'] as String? ?? '',
              className: child['className'] as String?,
              sectionName: child['sectionName'] as String?,
              isBlocked: child['isBlocked'] as bool? ?? false,
              feesOnly: child['feesOnly'] as bool? ?? false,
            ),
      ],
    );
  }

  /// The verify answer and `GET /v1/me` share person and contexts.
  static AuthSession session(Object? json) {
    final map = jsonObject(json);
    final contexts = [
      for (final item in (map['contexts'] as List<dynamic>? ?? const [])) ?context(item),
    ];
    final session = map['session'];
    final active = session is Map<String, dynamic> ? context(session['activeContext']) : null;
    // The session's active context names only the role and Society: use the
    // listed context it points to, which has the Society's name and block state.
    final listed = active == null
        ? null
        : contexts.where((c) => c.role == active.role && c.societyId == active.societyId).firstOrNull;
    return AuthSession(
      person: person(map['person']),
      contexts: contexts,
      activeContext: listed ?? active ?? (contexts.length == 1 ? contexts.single : null),
    );
  }
}
