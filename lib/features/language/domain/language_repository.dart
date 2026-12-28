/// The language of the signed-in person's account (ME-02). Methods throw `ApiFailure`.
abstract class LanguageRepository {
  /// Saves it, so the person's alerts are written in it.
  Future<void> save(String language);
}
