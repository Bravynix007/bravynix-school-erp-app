import 'package:bravynix_school_erp/features/files/domain/chosen_file.dart';

/// Where a photo comes from.
enum PhotoSource { camera, gallery }

/// The phone's camera, gallery and file browser. Each returns null when the person backs out. Tests fake this, so no
/// test touches the phone.
abstract class FilePicking {
  Future<ChosenFile?> photo(PhotoSource source);

  /// A PDF or a picture from the phone's files.
  Future<ChosenFile?> document();

  /// A CSV file from the phone's files, for an import.
  Future<ChosenFile?> csv();
}

/// The phone would not open the camera, the gallery or the files (a permission refused, no camera).
class FilePickFailure implements Exception {
  const new(this.source, {this.refused = false});

  /// Null for the file browser.
  final PhotoSource? source;

  /// The person has not allowed the app to use it: only the camera asks (the pickers for photos and files hand over
  /// just what is picked, so they need no permission).
  final bool refused;
}
