import 'dart:typed_data';

import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/endpoints.dart';
import 'package:bravynix_school_erp/features/files/data/file_models.dart';
import 'package:bravynix_school_erp/features/files/data/object_store.dart';
import 'package:bravynix_school_erp/features/files/domain/chosen_file.dart';
import 'package:bravynix_school_erp/features/files/domain/file_purpose.dart';
import 'package:bravynix_school_erp/features/files/domain/files_repository.dart';
import 'package:bravynix_school_erp/features/files/domain/uploaded_file.dart';
import 'package:dio/dio.dart' show CancelToken;

class FilesRepositoryImpl implements FilesRepository {
  const new({required this._api, required this._store});

  final ApiClient _api;
  final ObjectStore _store;

  @override
  Future<UploadedFile> upload(
    ChosenFile file, {
    required FilePurpose purpose,
    required String institutionId,
    void Function(double sent)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final grant = (await _api.request(
      APIEndpoint.filesUploads,
      method: HttpMethod.post,
      body: FileModels.requestBody(file, purpose: purpose, institutionId: institutionId),
      cancelToken: cancelToken,
      parse: FileModels.grant,
    )).data;
    await _store.send(grant.ticket, file, onProgress: onProgress, cancelToken: cancelToken);
    return (await _api.request(
      APIEndpoint.fileConfirm(grant.fileId),
      method: HttpMethod.post,
      cancelToken: cancelToken,
      parse: FileModels.uploaded,
    )).data;
  }

  @override
  Future<UploadedFile> importFromUrl({required String institutionId, required String url}) => _api.data(
    APIEndpoint.filesImportFromUrl,
    method: HttpMethod.post,
    body: {'institutionId': institutionId, 'url': url},
    parse: FileModels.uploaded,
  );

  @override
  Future<Uri> downloadLink(String fileId) => _api.data(APIEndpoint.fileDownload(fileId), parse: FileModels.link);

  @override
  Future<Uint8List> fetch(Uri link, {CancelToken? cancelToken}) => _store.fetch(link, cancelToken: cancelToken);
}
