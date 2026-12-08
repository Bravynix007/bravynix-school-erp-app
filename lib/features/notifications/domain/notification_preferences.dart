import 'package:bravynix_school_erp/features/notifications/domain/inbox_item.dart';
import 'package:equatable/equatable.dart';

/// Which categories send a push to the person (ME-05). A category switched off still writes its notice into the inbox;
/// only the push is dropped (slice decision 1).
class NotificationPreferences extends Equatable {
  const new(this._pushEnabled);

  final Map<NotificationCategory, bool> _pushEnabled;

  /// A category the server did not name is on, as a missing row is.
  bool pushEnabled(NotificationCategory category) => _pushEnabled[category] ?? true;

  /// The same settings with [category] set to [enabled].
  NotificationPreferences withCategory(NotificationCategory category, {required bool enabled}) =>
      NotificationPreferences({..._pushEnabled, category: enabled});

  @override
  List<Object?> get props => [_pushEnabled];
}
