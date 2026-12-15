import 'dart:async';

import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/photos/photo_links.dart';
import 'package:bravynix_school_erp/features/files/domain/files_repository.dart';

/// [PhotoLinks] on FIL-03 with three rules, so a screen full of faces is cheap and calm:
///
/// - an address is kept for [linkLife], a little under the five minutes it works for, and a refusal for [missLife], so
///   a photo the person may not open is not asked for again with every redraw;
/// - while an address is being fetched, everyone who asks for it gets the same answer;
/// - at most [parallel] addresses are fetched at a time, and the one asked for last goes first, so the faces on the
///   screen now are not kept waiting behind those of a list that was scrolled past, nor behind a different person's.
class CachedPhotoLinks implements PhotoLinks {
  new(this._files, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  static const linkLife = Duration(minutes: 4);
  static const missLife = Duration(seconds: 30);
  static const parallel = 4;

  final FilesRepository _files;
  final DateTime Function() _now;
  final Map<String, _Kept> _kept = {};
  final Map<String, Future<Uri?>> _asked = {};

  /// Those waiting for a turn, the one asked for last at the end.
  final List<_Waiting> _waiting = [];
  var _running = 0;

  /// Incremented by [clear], so an answer that was on its way when the person signed out is not kept for the next one.
  var _generation = 0;

  @override
  Uri? knownLink(String fileId) {
    return _keptFor(fileId)?.link;
  }

  @override
  Future<Uri?> linkOf(String fileId) {
    final kept = _keptFor(fileId);
    if (kept != null) return Future.value(kept.link);
    final asked = _asked[fileId];
    if (asked == null) return _asked[fileId] = _fetch(fileId);
    // Asked again, so it is on the screen again: it goes ahead of those that were asked for before.
    final index = _waiting.indexWhere((waiting) => waiting.fileId == fileId);
    if (index >= 0) _waiting.add(_waiting.removeAt(index));
    return asked;
  }

  @override
  void clear() {
    _generation++;
    _kept.clear();
    _asked.clear();
  }

  _Kept? _keptFor(String fileId) {
    final kept = _kept[fileId];
    if (kept == null) return null;
    if (kept.until.isAfter(_now())) return kept;
    _kept.remove(fileId);
    return null;
  }

  Future<Uri?> _fetch(String fileId) async {
    final generation = _generation;
    await _takeTurn(fileId);
    try {
      // The person signed out, or changed role, while this waited: nobody is asking for it any more.
      if (generation != _generation) return null;
      final link = await _files.downloadLink(fileId);
      _keep(generation, fileId, link, linkLife);
      return link;
    } on ApiFailure {
      _keep(generation, fileId, null, missLife);
      return null;
    } finally {
      if (generation == _generation) _asked.removeWhere((asked, _) => asked == fileId);
      _giveTurn();
    }
  }

  void _keep(int generation, String fileId, Uri? link, Duration life) {
    if (generation != _generation) return;
    _kept[fileId] = _Kept(link, _now().add(life));
  }

  Future<void> _takeTurn(String fileId) {
    if (_running < parallel) {
      _running++;
      return Future.value();
    }
    final turn = _Waiting(fileId);
    _waiting.add(turn);
    return turn.turn.future;
  }

  void _giveTurn() {
    if (_waiting.isEmpty) {
      _running--;
    } else {
      // The place goes straight to the newest of those waiting.
      _waiting.removeLast().turn.complete();
    }
  }
}

class _Kept {
  const new(this.link, this.until);

  final Uri? link;
  final DateTime until;
}

class _Waiting {
  new(this.fileId);

  final String fileId;
  final Completer<void> turn = Completer();
}
