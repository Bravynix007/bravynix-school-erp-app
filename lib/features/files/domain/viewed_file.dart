/// A file the in-app viewer shows: a staff document (FIL-03) or a fee receipt (FEE-15). [link] asks the API for a new
/// five-minute link each time it is called, so Try again and Download never use one that ran out. [contentType] is
/// the type the record gives, or null when it gives none; the viewer trusts the file's own first bytes over it.
class ViewedFile {
  const new({required this.title, required this.link, this.contentType});

  final String title;
  final Future<Uri> Function() link;
  final String? contentType;
}
