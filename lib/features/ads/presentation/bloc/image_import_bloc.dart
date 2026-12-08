import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/validation/field_problems.dart';
import 'package:bravynix_school_erp/features/ads/domain/ad_banner.dart';
import 'package:bravynix_school_erp/features/files/domain/files_repository.dart';
import 'package:bravynix_school_erp/features/files/domain/uploaded_file.dart';
import 'package:equatable/equatable.dart';

sealed class ImageImportEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// The person asked for the picture at [url] to be used.
final class ImageImportRequested extends ImageImportEvent {
  const new(this.url);

  final String url;

  @override
  List<Object?> get props => [url];
}

/// Forget the picture, so the field is empty again.
final class ImageImportCleared extends ImageImportEvent {
  const new();
}

sealed class ImageImportState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class ImageImportIdle extends ImageImportState {
  const new();
}

class ImageImportWorking extends ImageImportState {
  const new();
}

/// The server copied the picture: [file] is Ready, and [url] is where it came from.
class ImageImportDone extends ImageImportState {
  const new(this.file, this.url);

  final UploadedFile file;
  final String url;

  @override
  List<Object?> get props => [file, url];
}

class ImageImportFailed extends ImageImportState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// Copies a banner picture from an address (FIL-04) into storage for [institutionId]. An address that is not https is
/// refused before anything is sent.
class ImageImportBloc extends Bloc<ImageImportEvent, ImageImportState> {
  new(this._files, {required this.institutionId}) : super(const ImageImportIdle()) {
    on<ImageImportRequested>(_onRequested);
    on<ImageImportCleared>((event, emit) => emit(const ImageImportIdle()));
  }

  final FilesRepository _files;
  final String institutionId;

  Future<void> _onRequested(ImageImportRequested event, Emitter<ImageImportState> emit) async {
    if (state is ImageImportWorking) return;
    final url = event.url.trim();
    if (!isHttpsAddress(url)) {
      emit(ImageImportFailed((FieldProblems()..add('url', 'INVALID_URL')).failure!));
      return;
    }
    emit(const ImageImportWorking());
    try {
      emit(ImageImportDone(await _files.importFromUrl(institutionId: institutionId, url: url), url));
    } on ApiFailure catch (failure) {
      emit(ImageImportFailed(failure));
    }
  }
}
