import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_bottom_sheet.dart';
import 'package:bravynix_school_erp/core/widgets/app_progress.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/menu_list_tile.dart';
import 'package:bravynix_school_erp/core/widgets/photo_upload_tile.dart';
import 'package:bravynix_school_erp/features/files/domain/chosen_file.dart';
import 'package:bravynix_school_erp/features/files/domain/file_picking.dart';
import 'package:bravynix_school_erp/features/files/presentation/bloc/file_upload_bloc.dart';
import 'package:bravynix_school_erp/features/files/presentation/view/file_error_text.dart';
import 'package:bravynix_school_erp/features/files/presentation/view/file_pick_failure_message.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Asks whether the photo comes from the camera or the gallery, then takes it there. Null when the person changes their
/// mind; [FilePickFailure] when the phone would not give one (no permission, no camera).
Future<ChosenFile?> choosePhoto(BuildContext context, FilePicking picking) async {
  final l10n = AppLocalizations.of(context);
  final source = await showAppBottomSheet<PhotoSource>(
    context: context,
    title: l10n.filesPhotoSourceTitle,
    builder: (sheet) => Column(
      children: [
        MenuListTile(
          key: const Key('photo.camera'),
          icon: Icons.photo_camera_outlined,
          title: l10n.filesTakePhoto,
          onTap: () => Navigator.of(sheet).pop(PhotoSource.camera),
        ),
        MenuListTile(
          key: const Key('photo.gallery'),
          icon: Icons.photo_library_outlined,
          title: l10n.filesChooseFromGallery,
          onTap: () => Navigator.of(sheet).pop(PhotoSource.gallery),
        ),
      ],
    ),
  );
  if (source == null || !context.mounted) return null;
  return await picking.photo(source);
}

/// Picks a photo from the camera or the gallery and sends it, with progress, an error that says what to do, and a way to
/// send it again. The form reads the file's ID from [onChanged]: the ID once the server has checked the photo, and null
/// when the person removes it. The [FileUploadBloc] comes from the context, so the screen owns the upload.
///
/// [imageLabel] says what the picture shows, for screen readers: "Photo of Kavya".
///
/// A record that already has a picture passes it as [current], with [onRemoveCurrent] for the person to take it off; it
/// shows until a photo is chosen, and the form keeps the ID of the file it holds.
class PhotoUploadField extends StatefulWidget {
  const new({
    required this.picking,
    required this.imageLabel,
    required this.onChanged,
    this.current,
    this.onRemoveCurrent,
    super.key,
  }) : assert(current == null || onRemoveCurrent != null, 'A picture that is shown can be removed');

  final FilePicking picking;
  final String imageLabel;
  final ValueChanged<String?> onChanged;

  /// The picture the record has now, when the person has not chosen another.
  final ImageProvider? current;
  final VoidCallback? onRemoveCurrent;

  @override
  State<PhotoUploadField> createState() => _PhotoUploadFieldState();
}

class _PhotoUploadFieldState extends State<PhotoUploadField> {
  /// Why the phone would not give a photo; gone when the next one is chosen.
  FilePickFailure? _pickFailure;

  Future<void> _choose() async {
    final bloc = context.read<FileUploadBloc>();
    try {
      final photo = await choosePhoto(context, widget.picking);
      // The screen may have gone while the phone's picker was open, and its upload with it.
      if (!mounted) return;
      setState(() => _pickFailure = null);
      if (photo != null) bloc.add(FileUploadStarted(photo));
    } on FilePickFailure catch (failure) {
      if (mounted) setState(() => _pickFailure = failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<FileUploadBloc, FileUploadState>(
      listenWhen: (before, now) => now is FileUploadDone || before is FileUploadDone,
      listener: (context, state) => widget.onChanged(state is FileUploadDone ? state.uploaded.id : null),
      builder: (context, state) {
        final bloc = context.read<FileUploadBloc>();
        final sending = state is FileUploadSending;
        final chosen = switch (state) {
          FileUploadSending(:final file) || FileUploadDone(:final file) => file,
          // A photo that could not be sent stays on the tile, so "Try again" is about what the person sees.
          FileUploadFailed(:final file) when state.canRetry => file,
          _ => null,
        };
        // A photo that will be refused again is not shown: the tile says why, and Change photo replaces it.
        final refusal = switch (state) {
          FileUploadFailed(:final problem?) => fileProblemText(l10n, problem),
          FileUploadFailed(:final failure?) when !state.canRetry => fileErrorText(l10n, failure),
          _ => null,
        };
        final failure = state is FileUploadFailed && state.canRetry ? state.failure : null;
        // The picture the record has stays while a replacement is refused: the record keeps it.
        final kept = chosen == null ? widget.current : null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PhotoUploadTile(
              label: l10n.filesAddPhoto,
              onPick: sending ? null : _choose,
              image: chosen == null ? kept : MemoryImage(chosen.bytes),
              imageLabel: widget.imageLabel,
              changeLabel: l10n.filesChangePhoto,
              onRemove: sending
                  ? null
                  : chosen != null
                  ? () => bloc.add(const FileUploadCleared())
                  : kept == null
                  ? null
                  : widget.onRemoveCurrent,
              removeLabel: l10n.filesRemovePhoto,
              errorText: refusal,
            ),
            if (state case FileUploadSending(:final sent)) ...[
              const SizedBox(height: AppSpacing.xs),
              AppProgressBar(value: sent, semanticLabel: l10n.filesUploadingPhoto),
            ],
            if (failure != null) ...[
              const SizedBox(height: AppSpacing.xs),
              InlineMessage.error(
                fileErrorText(l10n, failure),
                actionLabel: l10n.retry,
                onAction: () => bloc.add(const FileUploadRetried()),
              ),
            ],
            if (_pickFailure != null) ...[
              const SizedBox(height: AppSpacing.xs),
              FilePickFailureMessage(_pickFailure!),
            ],
          ],
        );
      },
    );
  }
}
