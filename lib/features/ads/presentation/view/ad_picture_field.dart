import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/features/ads/presentation/bloc/image_import_bloc.dart';
import 'package:bravynix_school_erp/features/ads/presentation/view/ad_error_text.dart';
import 'package:bravynix_school_erp/features/files/domain/file_picking.dart';
import 'package:bravynix_school_erp/features/files/domain/file_purpose.dart';
import 'package:bravynix_school_erp/features/files/domain/files_repository.dart';
import 'package:bravynix_school_erp/features/files/presentation/bloc/file_upload_bloc.dart';
import 'package:bravynix_school_erp/features/files/presentation/view/photo_upload_field.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The picture of the form of a banner (ADS-02, ADS-03): one the person uploads, or one the server copies from an
/// address (FIL-04), never both: the last choice wins. A picture is stored for an Institution ([institutionId]), which is
/// null until one is chosen; the field starts again when it changes, as a picture stored for one Institution is not valid
/// for a banner of another. [onPicture] tells the form the ID of the picture once the server has it (and the address it
/// came from, if it was copied), and null when there is none; [onBusy] tells it while a picture is on its way.
class AdPictureField extends StatelessWidget {
  const new({
    required this.institutionId,
    required this.onPicture,
    required this.onBusy,
    this.current,
    this.onRemoveCurrent,
    this.error,
    super.key,
  });

  final String? institutionId;
  final void Function(String? fileId, String? sourceUrl) onPicture;
  final ValueChanged<bool> onBusy;

  /// The picture the banner has now, until the person chooses or removes one.
  final ImageProvider? current;
  final VoidCallback? onRemoveCurrent;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final institution = institutionId;
    if (institution == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.adPictureChooseInstitution, key: const Key('adForm.pictureWaits')),
          if (error != null) ...[
            const SizedBox(height: AppSpacing.xs),
            InlineMessage.error(error!, key: const Key('adForm.pictureError')),
          ],
        ],
      );
    }
    return MultiBlocProvider(
      key: ValueKey(institution),
      providers: [
        BlocProvider(
          create: (_) => FileUploadBloc(
            getIt<FilesRepository>(),
            purpose: FilePurpose.adBanner,
            institutionId: institution,
          ),
        ),
        BlocProvider(create: (_) => ImageImportBloc(getIt<FilesRepository>(), institutionId: institution)),
      ],
      child: _Pictures(
        onPicture: onPicture,
        onBusy: onBusy,
        current: current,
        onRemoveCurrent: onRemoveCurrent,
        error: error,
      ),
    );
  }
}

class _Pictures extends StatefulWidget {
  const new({
    required this.onPicture,
    required this.onBusy,
    required this.current,
    required this.onRemoveCurrent,
    required this.error,
  });

  final void Function(String? fileId, String? sourceUrl) onPicture;
  final ValueChanged<bool> onBusy;
  final ImageProvider? current;
  final VoidCallback? onRemoveCurrent;
  final String? error;

  @override
  State<_Pictures> createState() => _PicturesState();
}

class _PicturesState extends State<_Pictures> {
  final _link = TextEditingController();

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  /// What the upload says: a picture sent replaces one copied from an address; one taken away leaves a copied one be.
  void _uploaded(String? id) {
    if (id != null) {
      widget.onPicture(id, null);
      context.read<ImageImportBloc>().add(const ImageImportCleared());
    } else if (context.read<ImageImportBloc>().state is! ImageImportDone) {
      widget.onPicture(null, null);
    }
  }

  void _busy() {
    final sending = context.read<FileUploadBloc>().state is FileUploadSending;
    final working = context.read<ImageImportBloc>().state is ImageImportWorking;
    widget.onBusy(sending || working);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return MultiBlocListener(
      listeners: [
        BlocListener<FileUploadBloc, FileUploadState>(listener: (context, _) => _busy()),
        BlocListener<ImageImportBloc, ImageImportState>(
          listener: (context, state) {
            _busy();
            final upload = context.read<FileUploadBloc>();
            if (state is ImageImportDone) {
              widget.onPicture(state.file.id, state.url);
              upload.add(const FileUploadCleared());
            } else if (state is ImageImportIdle && upload.state is! FileUploadDone) {
              widget.onPicture(null, null);
            }
          },
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PhotoUploadField(
            key: const Key('adForm.upload'),
            picking: getIt<FilePicking>(),
            imageLabel: l10n.adFieldPicture,
            onChanged: _uploaded,
            current: widget.current,
            onRemoveCurrent: widget.onRemoveCurrent,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.adPictureFromLink, style: text.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          BlocBuilder<ImageImportBloc, ImageImportState>(
            builder: (context, state) {
              final bloc = context.read<ImageImportBloc>();
              if (state case ImageImportDone(:final url)) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.adPictureCopied(url), key: const Key('adForm.copied')),
                    const SizedBox(height: AppSpacing.xs),
                    AppButton(
                      key: const Key('adForm.removeCopied'),
                      label: l10n.adPictureRemove,
                      icon: Icons.close,
                      variant: AppButtonVariant.text,
                      onPressed: () => bloc.add(const ImageImportCleared()),
                    ),
                  ],
                );
              }
              final working = state is ImageImportWorking;
              final failure = state is ImageImportFailed ? state.failure : null;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppTextField(
                    key: const Key('adForm.imageLink'),
                    label: l10n.adPictureLinkField,
                    controller: _link,
                    keyboardType: TextInputType.url,
                    error: failure == null ? null : adFieldError(l10n, failure, 'url'),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  AppButton(
                    key: const Key('adForm.useLink'),
                    label: l10n.adPictureUseLink,
                    variant: AppButtonVariant.secondary,
                    loading: working,
                    onPressed: working ? null : () => bloc.add(ImageImportRequested(_link.text)),
                  ),
                  if (failure != null && failure.fieldError('url') == null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    InlineMessage.error(adImportErrorText(l10n, failure), key: const Key('adForm.importError')),
                  ],
                ],
              );
            },
          ),
          if (widget.error != null) ...[
            const SizedBox(height: AppSpacing.xs),
            InlineMessage.error(widget.error!, key: const Key('adForm.pictureError')),
          ],
        ],
      ),
    );
  }
}
