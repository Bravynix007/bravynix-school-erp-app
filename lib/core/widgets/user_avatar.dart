import 'package:bravynix_school_erp/core/photos/avatar_photo_bloc.dart';
import 'package:bravynix_school_erp/core/photos/photo_links.dart';
import 'package:bravynix_school_erp/core/widgets/app_avatar.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The avatar of a student or a staff member, wherever one is listed (PRD 11.3): the photo the record holds as
/// [photoFileId], fetched through FIL-03, or the first letter of [name] on the accent colour when there is no photo,
/// when it cannot be opened, or when the picture does not load. While the address is fetched, a placeholder shimmers in
/// its place. It needs the [PhotoLinks] of the app above it. This is the one place a photo is shown from a file ID; a
/// screen never fetches one itself.
class UserAvatar extends StatelessWidget {
  const new({required this.name, this.photoFileId, this.size = AvatarSize.medium, super.key});

  final String name;
  final String? photoFileId;
  final AvatarSize size;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AvatarPhotoBloc>(
      // Another file is another photo: a list that is reused for another record starts again.
      key: ValueKey(photoFileId),
      create: (context) => AvatarPhotoBloc(context.read<PhotoLinks>(), photoFileId)..add(const AvatarPhotoRequested()),
      child: BlocBuilder<AvatarPhotoBloc, AvatarPhotoState>(
        builder: (context, state) => switch (state) {
          AvatarPhotoLoading() => AppAvatar(name: name, size: size, loading: true),
          AvatarPhotoNone() => AppAvatar(name: name, size: size),
          AvatarPhotoReady(:final link) => AppAvatar(name: name, size: size, image: NetworkImage(link.toString())),
        },
      ),
    );
  }
}
