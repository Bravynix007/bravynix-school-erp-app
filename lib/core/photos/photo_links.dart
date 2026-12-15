/// Where the picture of a person or a school can be fetched from. A photo is a private file: its address comes from
/// FIL-03 and works for five minutes (API design 15.3), so every screen that shows a face asks here, and a list of
/// fifty students does not ask fifty times for the same ones, or all at once.
abstract interface class PhotoLinks {
  /// The address of the file [fileId], or null when it has none to show: the caller may not open it, it is gone, or the
  /// call failed. Never throws, because a picture that cannot be had is shown as the initial of the person's name.
  Future<Uri?> linkOf(String fileId);

  /// The address of [fileId] when it is already known and still good, so a tile that scrolls back into view does not
  /// flicker; null when it is not known (which says nothing about whether the file exists).
  Uri? knownLink(String fileId);

  /// Forgets every address, when the person signs out: the next person on the phone starts with none.
  void clear();
}
