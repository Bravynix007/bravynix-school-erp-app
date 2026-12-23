import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_avatar.dart';
import 'package:bravynix_school_erp/core/widgets/app_progress.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/logo_avatar.dart';
import 'package:bravynix_school_erp/core/widgets/photo_viewer.dart';
import 'package:bravynix_school_erp/core/widgets/ring_ink_well.dart';
import 'package:bravynix_school_erp/features/files/domain/file_picking.dart';
import 'package:bravynix_school_erp/features/files/presentation/bloc/file_upload_bloc.dart';
import 'package:bravynix_school_erp/features/files/presentation/view/file_error_text.dart';
import 'package:bravynix_school_erp/features/files/presentation/view/file_pick_failure_message.dart';
import 'package:bravynix_school_erp/features/files/presentation/view/photo_upload_field.dart';
import 'package:bravynix_school_erp/features/people/presentation/bloc/profile_photo_bloc.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// What a profile that changes its photo tells the [ProfilePhotoSection]: where photos come from, the words for a
/// refused change, and [onChanged], which tells the profile behind of the record the change answered.
class ProfilePhotoEditing<T> {
  const new({required this.picking, required this.errorText, required this.onChanged});

  final FilePicking picking;
  final String Function(ApiFailure failure) errorText;
  final void Function(BuildContext context, T record) onChanged;
}

/// What the picture at the head of a profile is: a person's photo, drawn to fill the circle, or a school's logo, drawn
/// whole inside it. Each has its own words.
enum ProfilePicture { photo, logo }

/// The photo at the head of a profile (a student, a staff member) or the logo of an Institution: the picture, or the
/// initials of [name] when there is none, and a tap on the picture opens it full screen to zoom. It needs the
/// [ProfilePhotoBloc] of [T] above it. Where that bloc can change the picture, a [FileUploadBloc] is above it too and
/// [editing] is given: the picture is added, changed and removed here, chosen from the camera or the gallery, uploaded,
/// then set on the record.
class ProfilePhotoSection<T> extends StatefulWidget {
  const new({required this.name, this.editing, this.picture = ProfilePicture.photo, super.key});

  final String name;
  final ProfilePhotoEditing<T>? editing;
  final ProfilePicture picture;

  @override
  State<ProfilePhotoSection<T>> createState() => _ProfilePhotoSectionState<T>();
}

class _ProfilePhotoSectionState<T> extends State<ProfilePhotoSection<T>> {
  /// Why the phone would not give a photo; gone when the next one is chosen.
  FilePickFailure? _pickFailure;

  Future<void> _choose() async {
    final upload = context.read<FileUploadBloc>();
    try {
      final photo = await choosePhoto(context, widget.editing!.picking);
      if (!mounted) return;
      setState(() => _pickFailure = null);
      if (photo != null) upload.add(FileUploadStarted(photo));
    } on FilePickFailure catch (failure) {
      if (mounted) setState(() => _pickFailure = failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final photos = context.watch<ProfilePhotoBloc<T>>();
    final photoState = photos.state;
    final words = _Words.of(l10n, widget.picture, widget.name);
    final avatar = _Avatar(picture: widget.picture, name: widget.name, image: _shown(photoState), words: words);
    final editing = widget.editing;
    if (!photos.canChange || editing == null) return Center(child: avatar);

    final upload = context.watch<FileUploadBloc>().state;
    final busy = upload is FileUploadSending || photoState is ProfilePhotoSaving<T>;
    // The record holds a photo even when its link could not be had, so it can still be changed or taken off.
    final hasPhoto = photos.photoOf(photoState.record) != null;
    final uploadProblem = switch (upload) {
      FileUploadFailed(:final problem?) => fileProblemText(l10n, problem),
      FileUploadFailed(:final failure?) => fileErrorText(l10n, failure),
      _ => null,
    };
    final refusal = switch (photoState) {
      // A file the record cannot take (another purpose, or already another record's) reads as a photo to replace.
      ProfilePhotoRefused(:final failure) when failure.code == 'VALIDATION_FAILED' => words.notUsable,
      ProfilePhotoRefused(:final failure) => editing.errorText(failure),
      _ => null,
    };
    return MultiBlocListener(
      listeners: [
        // The server has checked the upload: the record takes it.
        BlocListener<FileUploadBloc, FileUploadState>(
          listenWhen: (_, now) => now is FileUploadDone,
          listener: (context, upload) {
            if (upload is FileUploadDone) {
              context.read<ProfilePhotoBloc<T>>().add(ProfilePhotoSaved(upload.uploaded.id));
            }
          },
        ),
        BlocListener<ProfilePhotoBloc<T>, ProfilePhotoState<T>>(
          listenWhen: (before, now) => before is ProfilePhotoSaving<T> && now is! ProfilePhotoSaving<T>,
          listener: (context, now) {
            // Saved or refused, the upload is done with: the record's photo shows from here.
            context.read<FileUploadBloc>().add(const FileUploadCleared());
            editing.onChanged(context, now.record);
          },
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: _Avatar(
              picture: widget.picture,
              name: widget.name,
              image: switch (upload) {
                FileUploadSending(:final file) || FileUploadDone(:final file) => MemoryImage(file.bytes),
                _ => _shown(photoState),
              },
              words: words,
              onAddPhoto: busy ? null : _choose,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.xs,
            children: [
              TextButton(
                key: const Key('profilePhoto.choose'),
                onPressed: busy ? null : _choose,
                child: Text(hasPhoto ? words.change : words.add),
              ),
              if (hasPhoto)
                TextButton(
                  key: const Key('profilePhoto.remove'),
                  onPressed: busy ? null : () => context.read<ProfilePhotoBloc<T>>().add(const ProfilePhotoSaved(null)),
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                  child: Text(words.remove),
                ),
            ],
          ),
          if (upload case FileUploadSending(:final sent)) ...[
            const SizedBox(height: AppSpacing.xs),
            AppProgressBar(value: sent, semanticLabel: words.uploading),
          ],
          if (uploadProblem != null) ...[
            const SizedBox(height: AppSpacing.xs),
            if (upload case final FileUploadFailed failed when failed.canRetry)
              InlineMessage.error(
                uploadProblem,
                actionLabel: l10n.retry,
                onAction: () => context.read<FileUploadBloc>().add(const FileUploadRetried()),
              )
            else
              InlineMessage.error(uploadProblem),
          ],
          if (refusal != null) ...[
            const SizedBox(height: AppSpacing.xs),
            InlineMessage.error(refusal),
          ],
          if (_pickFailure != null) ...[
            const SizedBox(height: AppSpacing.xs),
            FilePickFailureMessage(_pickFailure!),
          ],
        ],
      ),
    );
  }

  ImageProvider? _shown(ProfilePhotoState<T> state) => switch (state.link) {
    final link? => NetworkImage(link.toString()),
    null => null,
  };
}

/// The words of a [ProfilePicture], for the record they name.
class _Words {
  const new({
    required this.label,
    required this.add,
    required this.change,
    required this.remove,
    required this.uploading,
    required this.open,
    required this.notUsable,
  });

  factory of(AppLocalizations l10n, ProfilePicture picture, String name) => switch (picture) {
    ProfilePicture.photo => _Words(
      label: l10n.profilePhotoOf(name),
      add: l10n.filesAddPhoto,
      change: l10n.filesChangePhoto,
      remove: l10n.filesRemovePhoto,
      uploading: l10n.filesUploadingPhoto,
      open: l10n.profilePhotoOpen,
      notUsable: l10n.errorPhotoNotUsable,
    ),
    ProfilePicture.logo => _Words(
      label: l10n.logoOf(name),
      add: l10n.filesAddLogo,
      change: l10n.filesChangeLogo,
      remove: l10n.filesRemoveLogo,
      uploading: l10n.filesUploadingLogo,
      open: l10n.logoOpen,
      notUsable: l10n.errorLogoNotUsable,
    ),
  };

  /// What the picture shows, for screen readers: "Photo of Kavya".
  final String label;
  final String add;
  final String change;
  final String remove;
  final String uploading;
  final String open;
  final String notUsable;
}

/// The picture at the size of a profile's head: round for a person, a rounded square for a school. With a picture, a tap
/// opens it full screen; without one, a tap adds one where [onAddPhoto] is given.
class _Avatar extends StatelessWidget {
  const new({
    required this.picture,
    required this.name,
    required this.image,
    required this.words,
    this.onAddPhoto,
  });

  final ProfilePicture picture;
  final String name;
  final ImageProvider? image;
  final _Words words;
  final VoidCallback? onAddPhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final shown = image;
    final onTap = shown != null
        ? () => showPhotoViewer(context, image: shown, label: words.label, closeLabel: l10n.photoViewerClose)
        : onAddPhoto;
    final avatar = switch (picture) {
      ProfilePicture.photo => AppAvatar(name: name, image: shown, size: AvatarSize.profile),
      ProfilePicture.logo => LogoAvatar(name: name, image: shown, size: AvatarSize.profile),
    };
    if (onTap == null) return avatar;
    return Semantics(
      button: true,
      label: words.label,
      hint: shown != null ? words.open : words.add,
      child: RingInkWell(
        key: const Key('profilePhoto.avatar'),
        onTap: onTap,
        borderRadius: switch (picture) {
          ProfilePicture.photo => BorderRadius.circular(AvatarSize.profile.dimension / 2),
          ProfilePicture.logo => LogoAvatar.cornersOf(AvatarSize.profile),
        },
        child: ExcludeSemantics(child: avatar),
      ),
    );
  }
}
