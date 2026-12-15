import 'dart:async';

import 'package:bravynix_school_erp/core/photos/photo_links.dart';
import 'package:bravynix_school_erp/core/widgets/user_avatar.dart';
import 'package:flutter_test/flutter_test.dart';

/// A phone with no photos: every file is one the caller may not open, so every avatar shows its initial.
class NoPhotoLinks implements PhotoLinks {
  const new();

  @override
  Future<Uri?> linkOf(String fileId) async => null;

  @override
  Uri? knownLink(String fileId) => null;

  @override
  void clear() {}
}

/// Photos by file ID, and a record of which were asked for. A file that is in [pending] is not answered until the test
/// completes it, so the placeholder can be seen; one in [known] is already known, as after an earlier visit.
class FakePhotoLinks implements PhotoLinks {
  new([Map<String, Uri>? links]) : links = links ?? {};

  final Map<String, Uri> links;
  final Set<String> known = {};
  final Map<String, Completer<Uri?>> pending = {};
  final List<String> asked = [];
  int cleared = 0;

  @override
  Future<Uri?> linkOf(String fileId) {
    asked.add(fileId);
    return pending[fileId]?.future ?? Future.value(links[fileId]);
  }

  @override
  Uri? knownLink(String fileId) => known.contains(fileId) ? links[fileId] : null;

  @override
  void clear() => cleared++;
}

/// The avatar a screen draws for [name], with the file [photoFileId] (none when null), so a test can tell that a record's
/// photo reached the picture and not only that some picture is there.
Finder avatarOf(String name, {String? photoFileId}) => find.byWidgetPredicate(
  (widget) => widget is UserAvatar && widget.name == name && widget.photoFileId == photoFileId,
);
