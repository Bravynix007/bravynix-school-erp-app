import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/photos/photo_links.dart';
import 'package:bravynix_school_erp/features/files/presentation/bloc/file_upload_bloc.dart' show FileUploadBloc;
import 'package:equatable/equatable.dart';

sealed class ProfilePhotoEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Opening the profile: the link to the photo the record holds is fetched.
final class ProfilePhotoRequested extends ProfilePhotoEvent {
  const new();
}

/// The uploaded file [fileId] becomes the record's photo; null takes the photo off.
final class ProfilePhotoSaved extends ProfilePhotoEvent {
  const new(this.fileId);

  final String? fileId;

  @override
  List<Object?> get props => [fileId];
}

sealed class ProfilePhotoState<T> extends Equatable {
  const new(this.record, this.link);

  /// The record as the API last answered.
  final T record;

  /// A short-lived address of the record's photo (FIL-03); null when it has none, or the link could not be had.
  final Uri? link;

  @override
  List<Object?> get props => [record, link];
}

final class ProfilePhotoIdle<T> extends ProfilePhotoState<T> {
  const new(super.record, super.link);
}

final class ProfilePhotoSaving<T> extends ProfilePhotoState<T> {
  const new(super.record, super.link);
}

/// The last change was refused; the record and its photo are as they were.
final class ProfilePhotoRefused<T> extends ProfilePhotoState<T> {
  const new(super.record, super.link, this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [record, link, failure];
}

/// The photo on the profile of one record of type [T] (API design 15.2): a student (purpose 3) or a staff member
/// (purpose 4), or the logo of an Institution (purpose 2). It finds the address of the picture the record holds and,
/// where [save] is given, sets or takes it off; the file itself is uploaded by a [FileUploadBloc] beside it. A photo is
/// private, so its address comes from [PhotoLinks]; a photo the caller may not open (FIL-03 is 404) shows as none, so the
/// profile falls back to the initials.
class ProfilePhotoBloc<T> extends Bloc<ProfilePhotoEvent, ProfilePhotoState<T>> {
  new(
    PhotoLinks links,
    T record, {
    required String? Function(T record) photoOf,
    Future<T> Function(T record, String? fileId)? save,
    Future<T> Function(T record)? read,
  }) : this._(
         record,
         photoOf: photoOf,
         linkOf: (record) => switch (photoOf(record)) {
           final fileId? => links.linkOf(fileId),
           null => Future.value(),
         },
         save: save,
         read: read,
       );

  /// A record whose picture is public, such as a logo: its address comes with the record as [urlOf], so nothing is
  /// fetched and the picture shows from the first frame.
  new public(
    T record, {
    required String? Function(T record) photoOf,
    required String? Function(T record) urlOf,
    Future<T> Function(T record, String? fileId)? save,
  }) : this._(
         record,
         photoOf: photoOf,
         linkOf: (record) async => _parse(urlOf(record)),
         link: _parse(urlOf(record)),
         save: save,
       );

  new _(
    T record, {
    required this.photoOf,
    required this._linkOf,
    Uri? link,
    this.save,
    this.read,
  }) : super(ProfilePhotoIdle(record, link)) {
    on<ProfilePhotoRequested>(_onRequested);
    on<ProfilePhotoSaved>(_onSaved);
  }

  /// The address of the picture [T] holds; null when it has none, or it cannot be opened.
  final Future<Uri?> Function(T record) _linkOf;

  /// The ID of the file the record holds as its photo.
  final String? Function(T record) photoOf;

  /// Sets the record's photo to the file, or takes it off for null, and answers the record as it is after. Null when
  /// the caller may only look.
  final Future<T> Function(T record, String? fileId)? save;

  /// Reads the record afresh, after a change refused because someone else changed it first (409 `VERSION_CONFLICT`),
  /// so the next try sends what the record is now. Null for a record that has no version.
  final Future<T> Function(T record)? read;

  bool get canChange => save != null;

  static Uri? _parse(String? url) => url == null ? null : Uri.tryParse(url);

  Future<void> _onRequested(ProfilePhotoRequested event, Emitter<ProfilePhotoState<T>> emit) async {
    emit(ProfilePhotoIdle(state.record, await _linkOf(state.record)));
  }

  Future<void> _onSaved(ProfilePhotoSaved event, Emitter<ProfilePhotoState<T>> emit) async {
    final change = save;
    if (change == null || state is ProfilePhotoSaving<T>) return;
    final ProfilePhotoState<T>(:record, :link) = state;
    emit(ProfilePhotoSaving(record, link));
    try {
      final saved = await change(record, event.fileId);
      emit(ProfilePhotoIdle(saved, await _linkOf(saved)));
    } on ApiFailure catch (failure) {
      final current = failure.code == 'VERSION_CONFLICT' ? await _current(record) : record;
      emit(ProfilePhotoRefused(current, current == record ? link : await _linkOf(current), failure));
    }
  }

  /// The record as it is now; when it cannot be read, as it was.
  Future<T> _current(T record) async {
    final reread = read;
    if (reread == null) return record;
    try {
      return await reread(record);
    } on ApiFailure {
      return record;
    }
  }
}
