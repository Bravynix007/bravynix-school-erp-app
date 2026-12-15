import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/photos/photo_links.dart';
import 'package:bravynix_school_erp/core/widgets/user_avatar.dart' show UserAvatar;
import 'package:equatable/equatable.dart';

sealed class AvatarPhotoEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// The avatar is on the screen: the address of its photo is asked for.
final class AvatarPhotoRequested extends AvatarPhotoEvent {
  const new();
}

sealed class AvatarPhotoState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// The address of the photo is being fetched.
final class AvatarPhotoLoading extends AvatarPhotoState {
  const new();
}

/// There is no photo to show: the person has none, it cannot be opened, or its address could not be had.
final class AvatarPhotoNone extends AvatarPhotoState {
  const new();
}

/// The address of the photo; whether the picture itself loads is up to the image.
final class AvatarPhotoReady extends AvatarPhotoState {
  const new(this.link);

  final Uri link;

  @override
  List<Object?> get props => [link];
}

/// The photo of one [UserAvatar]: from the file ID the record holds to an address the image can load. An address
/// already known is the first state, so a tile that scrolls back into view shows its photo at once.
class AvatarPhotoBloc extends Bloc<AvatarPhotoEvent, AvatarPhotoState> {
  new(this._links, this._fileId) : super(_first(_links, _fileId)) {
    on<AvatarPhotoRequested>(_onRequested);
  }

  final PhotoLinks _links;
  final String? _fileId;

  static AvatarPhotoState _first(PhotoLinks links, String? fileId) {
    if (fileId == null) return const AvatarPhotoNone();
    final known = links.knownLink(fileId);
    return known == null ? const AvatarPhotoLoading() : AvatarPhotoReady(known);
  }

  Future<void> _onRequested(AvatarPhotoRequested event, Emitter<AvatarPhotoState> emit) async {
    final fileId = _fileId;
    if (fileId == null || state is AvatarPhotoReady) return;
    final link = await _links.linkOf(fileId);
    emit(link == null ? const AvatarPhotoNone() : AvatarPhotoReady(link));
  }
}
