import 'dart:typed_data';

import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/files/domain/chosen_file.dart';
import 'package:bravynix_school_erp/features/files/domain/file_opening.dart';
import 'package:bravynix_school_erp/features/files/domain/files_repository.dart';
import 'package:bravynix_school_erp/features/files/domain/viewed_file.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:equatable/equatable.dart';

sealed class FileViewerEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Opening the viewer, and Try again after a failure: a new link, then the file.
final class FileViewerRequested extends FileViewerEvent {
  const new();
}

/// Download: a new link handed to the phone, which saves or opens the file as it does any download (FIL-03).
final class FileViewerDownloadRequested extends FileViewerEvent {
  const new();
}

/// What the viewer can draw: a PDF page by page, or a picture.
enum ShownKind { pdf, image }

/// The kind the viewer draws for a content type, or null for one it cannot draw (a CSV, say).
ShownKind? shownKindOf(String contentType) => switch (contentType) {
  'application/pdf' => ShownKind.pdf,
  'image/jpeg' || 'image/png' || 'image/webp' => ShownKind.image,
  _ => null,
};

sealed class FileViewerContent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

final class FileViewerLoading extends FileViewerContent {
  const new();
}

/// The link or the file could not be had.
final class FileViewerFailed extends FileViewerContent {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// The file, read whole (at most 5 MB, API design 15.4), to be drawn as [kind].
final class FileViewerShown extends FileViewerContent {
  const new(this.kind, this.bytes);

  final ShownKind kind;
  final Uint8List bytes;

  @override
  List<Object?> get props => [kind, bytes];
}

/// A file of a kind the app does not draw: Download still saves it to the phone.
final class FileViewerNotShowable extends FileViewerContent {
  const new();
}

/// The viewer: what is shown ([content]) and, beside it, the Download that may be on its way ([downloading]), why the
/// last one failed ([downloadFailure]), or that the phone had nothing to open it with ([phoneRefused]).
class FileViewerState extends Equatable {
  const new({
    this.content = const FileViewerLoading(),
    this.downloading = false,
    this.downloadFailure,
    this.phoneRefused = false,
  });

  final FileViewerContent content;
  final bool downloading;
  final ApiFailure? downloadFailure;
  final bool phoneRefused;

  FileViewerState copyWith({
    FileViewerContent? content,
    bool? downloading,
    ApiFailure? Function()? downloadFailure,
    bool? phoneRefused,
  }) => FileViewerState(
    content: content ?? this.content,
    downloading: downloading ?? this.downloading,
    downloadFailure: downloadFailure == null ? this.downloadFailure : downloadFailure(),
    phoneRefused: phoneRefused ?? this.phoneRefused,
  );

  @override
  List<Object?> get props => [content, downloading, downloadFailure, phoneRefused];
}

/// Shows a stored file inside the app: a PDF or a picture is read through its link and drawn; any other kind, or a file
/// the record says is of another kind, is not read at all and offers Download only. Download reuses the phone's own
/// opening of the link ([FileOpening]), as the screens did before there was a viewer.
class FileViewerBloc extends Bloc<FileViewerEvent, FileViewerState> {
  new(this._files, this._opening, this.file) : super(const FileViewerState()) {
    on<FileViewerRequested>(_onRequested);
    on<FileViewerDownloadRequested>(_onDownloadRequested);
  }

  final FilesRepository _files;
  final FileOpening _opening;
  final ViewedFile file;

  /// Stops the read when the viewer closes.
  final _cancel = CancelToken();

  Future<void> _onRequested(FileViewerRequested event, Emitter<FileViewerState> emit) async {
    if (file.contentType case final declared? when shownKindOf(declared) == null) {
      emit(state.copyWith(content: const FileViewerNotShowable()));
      return;
    }
    emit(state.copyWith(content: const FileViewerLoading()));
    try {
      final bytes = await _files.fetch(await file.link(), cancelToken: _cancel);
      // The first bytes say what the file is, as they do on upload (API design 15.4).
      final sniffed = contentTypeOfBytes(bytes);
      final kind = sniffed == null ? null : shownKindOf(sniffed);
      emit(state.copyWith(content: kind == null ? const FileViewerNotShowable() : FileViewerShown(kind, bytes)));
    } on ApiFailure catch (failure) {
      if (!isClosed) emit(state.copyWith(content: FileViewerFailed(failure)));
    }
  }

  Future<void> _onDownloadRequested(FileViewerDownloadRequested event, Emitter<FileViewerState> emit) async {
    if (state.downloading) return;
    emit(state.copyWith(downloading: true, downloadFailure: () => null, phoneRefused: false));
    try {
      final opened = await _opening.open(await file.link());
      emit(state.copyWith(downloading: false, phoneRefused: !opened));
    } on ApiFailure catch (failure) {
      emit(state.copyWith(downloading: false, downloadFailure: () => failure));
    }
  }

  @override
  Future<void> close() {
    _cancel.cancel();
    return super.close();
  }
}
