import 'dart:async';
import 'dart:collection';

import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/photos/photo_links.dart';
import 'package:bravynix_school_erp/features/files/domain/files_repository.dart';

/// [PhotoLinks] on FIL-03 with three rules, so a screen full of faces is cheap and calm:
///
/// - an address is kept for [linkLife], a little under the five minutes it works for, and a refusal for [missLife], so
///   a photo the person may not open is not asked for again with every redraw;
/// - while an address is being fetched, everyone who asks for it gets the same answer;
/// - at most [parallel] addresses are fetched at a time, so a long list does not queue fifty calls ahead of the one the
///   person tapped.
class CachedPhotoLinks implements PhotoLinks {
  new(this._files, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  static const linkLife = Duration(minutes: 4);
  static const missLife = Duration(seconds: 30);
  static const parallel = 4;

  final FilesRepository _files;
  final DateTime Function() _now;
  final Map<String, _Kept> _kept = {};
  final Map<String, Future<Uri?>> _asked = {};
  final Queue<Completer<void>> _waiting = Queue();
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
    return _asked[fileId] ??= _fetch(fileId);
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
    await _takeTurn();
    try {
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

  Future<void> _takeTurn() {
    if (_running < parallel) {
      _running++;
      return Future.value();
    }
    final turn = Completer<void>();
    _waiting.add(turn);
    return turn.future;
  }

  void _giveTurn() {
    if (_waiting.isEmpty) {
      _running--;
    } else {
      // The place goes straight to the next in line.
      _waiting.removeFirst().complete();
    }
  }
}

class _Kept {
  const new(this.link, this.until);

  final Uri? link;
  final DateTime until;
}
