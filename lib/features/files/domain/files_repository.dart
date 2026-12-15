import 'dart:typed_data';

import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/files/domain/chosen_file.dart';
import 'package:bravynix_school_erp/features/files/domain/file_purpose.dart';
import 'package:bravynix_school_erp/features/files/domain/uploaded_file.dart';
import 'package:dio/dio.dart' show CancelToken;

/// The upload flow of API design 15.1. Methods throw [ApiFailure].
abstract class FilesRepository {
  /// The code of [fetch] when the store will not give the file: R2 answers in XML, so it never has a code of its own.
  static const linkRefused = 'LINK_REFUSED';

  /// Asks for a ticket (FIL-01), sends the file to the store, and has the server check it (FIL-02). [onProgress] is
  /// told how much of the file has been sent, from 0 to 1. Failures the screen can say: 403 `FORBIDDEN`, 404 for an
  /// Institution the caller does not reach, 413 `FILE_TOO_LARGE`, 415 `FILE_TYPE_NOT_ALLOWED`, 422 `FILE_CHECK_FAILED`
  /// (the file is not what it said; it is discarded), 422 `UPLOAD_NOT_FOUND`, and `UPLOAD_REFUSED` when the store
  /// refuses the file. A retry starts again with a new ticket. [cancelToken] stops the call when the screen goes; it is the
  /// one Dio type that crosses, so a screen can stop what it started.
  Future<UploadedFile> upload(
    ChosenFile file, {
    required FilePurpose purpose,
    required String institutionId,
    void Function(double sent)? onProgress,
    CancelToken? cancelToken,
  });

  /// FIL-04: has the server copy a picture from [url] (https) into storage as a banner picture of [institutionId], and
  /// answers the Ready file. 422 `URL_NOT_ALLOWED` for an address that is not allowed (not https, or inside a private
  /// network), 422 `URL_FETCH_FAILED` when it could not be read as a picture, 429 `RATE_LIMITED` after five tries in a
  /// minute, 404 for an Institution the caller does not reach, and 403 for a role that has no banners.
  Future<UploadedFile> importFromUrl({required String institutionId, required String url});

  /// FIL-03: a link to a private file that works for 5 minutes and makes a browser download it. 404 for a file the caller
  /// may not read, or that is not there.
  Future<Uri> downloadLink(String fileId);

  /// Reads the file behind [link], a link of FIL-03 or FEE-15, so the app can show it. Throws [linkRefused] when the
  /// store will not give it (the link ran out: ask for a new one), and the network failures. [cancelToken] stops the
  /// read when the screen goes.
  Future<Uint8List> fetch(Uri link, {CancelToken? cancelToken});
}
