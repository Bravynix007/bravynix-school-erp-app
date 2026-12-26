import 'dart:typed_data';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_icon_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/photo_viewer.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/features/files/domain/file_opening.dart';
import 'package:bravynix_school_erp/features/files/domain/files_repository.dart';
import 'package:bravynix_school_erp/features/files/domain/viewed_file.dart';
import 'package:bravynix_school_erp/features/files/presentation/bloc/file_viewer_bloc.dart';
import 'package:bravynix_school_erp/features/files/presentation/view/file_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pdfx/pdfx.dart';

/// A stored file shown over the whole screen: a PDF page by page, or a picture, each to pinch and zoom. The cross closes
/// it; Download hands the file to the phone as before. A kind the app does not draw offers Download only.
class FileViewerPage extends StatelessWidget {
  const new({required this.file, super.key});

  final ViewedFile file;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        FileViewerBloc(getIt<FilesRepository>(), getIt<FileOpening>(), file)..add(const FileViewerRequested()),
    child: FileViewerView(title: file.title),
  );
}

/// Draws the pages of a PDF, or [fallback] when they will not open.
typedef PdfPagesBuilder = Widget Function(Uint8List bytes, Widget fallback);

/// [PdfPages] as a [PdfPagesBuilder], what a screen uses on a phone.
Widget phonePdfPages(Uint8List bytes, Widget fallback) => PdfPages(bytes: bytes, fallback: fallback);

class FileViewerView extends StatelessWidget {
  const new({required this.title, this.pdfPages = phonePdfPages, super.key});

  final String title;

  /// The phone's own PDF renderer ([PdfPages]); a test gives its own, as no renderer runs in a test.
  final PdfPagesBuilder pdfPages;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<FileViewerBloc>();
    void download() => bloc.add(const FileViewerDownloadRequested());
    return Scaffold(
      body: Column(
        children: [
          BlocBuilder<FileViewerBloc, FileViewerState>(
            buildWhen: (before, now) => before.downloading != now.downloading,
            builder: (context, state) => AppTopBar(
              title: title,
              onBack: () => context.pop(),
              backTooltip: l10n.fileViewerClose,
              backIcon: Icons.close,
              actions: [
                AppIconButton(
                  key: const Key('fileViewer.download'),
                  icon: Icons.download_outlined,
                  tooltip: l10n.fileDownload,
                  onPressed: state.downloading ? null : download,
                ),
              ],
            ),
          ),
          BlocBuilder<FileViewerBloc, FileViewerState>(
            buildWhen: (before, now) =>
                before.downloadFailure != now.downloadFailure || before.phoneRefused != now.phoneRefused,
            builder: (context, state) {
              final message = switch (state) {
                FileViewerState(downloadFailure: final failure?) => fileViewErrorText(l10n, failure),
                FileViewerState(phoneRefused: true) => l10n.errorDocumentOpen,
                _ => null,
              };
              if (message == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.screenMargin, 0, AppSpacing.screenMargin, AppSpacing.xs),
                child: InlineMessage.error(message, key: const Key('fileViewer.downloadError')),
              );
            },
          ),
          Expanded(
            child: ColoredBox(
              color: AppColors.sunken,
              child: BlocBuilder<FileViewerBloc, FileViewerState>(
                buildWhen: (before, now) => before.content != now.content,
                builder: (context, state) => switch (state.content) {
                  FileViewerLoading() => Semantics(
                    label: l10n.loading,
                    liveRegion: true,
                    child: const ExcludeSemantics(
                      key: Key('fileViewer.loading'),
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.screenMargin),
                        child: AspectRatio(
                          aspectRatio: 1 / 1.414,
                          child: SkeletonBox(height: double.infinity),
                        ),
                      ),
                    ),
                  ),
                  FileViewerFailed(:final failure) when _final(failure) => StatePanel.forbidden(
                    key: const Key('fileViewer.unavailable'),
                    title: fileViewErrorText(l10n, failure),
                  ),
                  FileViewerFailed(:final failure) when failure.isNetwork => StatePanel.offline(
                    key: const Key('fileViewer.offline'),
                    title: fileViewErrorText(l10n, failure),
                    actionLabel: l10n.retry,
                    onAction: () => bloc.add(const FileViewerRequested()),
                  ),
                  FileViewerFailed(:final failure) => StatePanel.error(
                    key: const Key('fileViewer.failed'),
                    title: fileViewErrorText(l10n, failure),
                    actionLabel: l10n.retry,
                    onAction: () => bloc.add(const FileViewerRequested()),
                  ),
                  FileViewerShown(kind: ShownKind.pdf, :final bytes) => KeyedSubtree(
                    key: const Key('fileViewer.pdf'),
                    child: pdfPages(bytes, _NotShowable(onDownload: download)),
                  ),
                  FileViewerShown(kind: ShownKind.image, :final bytes) => InteractiveViewer(
                    key: const Key('fileViewer.image'),
                    maxScale: PhotoViewer.maxScale,
                    child: Center(
                      child: Image.memory(
                        bytes,
                        fit: BoxFit.contain,
                        semanticLabel: title,
                        errorBuilder: (_, _, _) => _NotShowable(onDownload: download),
                      ),
                    ),
                  ),
                  FileViewerNotShowable() => _NotShowable(onDownload: download),
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// A file the caller may not open, that is gone or that its record no longer gives: trying again would answer the same.
  static bool _final(ApiFailure failure) => const {
    'FORBIDDEN',
    'NOT_FOUND',
    'CHILD_ACCESS_BLOCKED',
    'SECTION_BLOCKED',
    'INVALID_STATE',
  }.contains(failure.code);
}

/// A file the app does not draw, or one that would not draw: the phone may have an app that opens it.
class _NotShowable extends StatelessWidget {
  const new({required this.onDownload});

  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StatePanel(
      key: const Key('fileViewer.notShowable'),
      icon: Icons.insert_drive_file_outlined,
      title: l10n.fileViewerNotShowable,
      message: l10n.fileViewerNotShowableHint,
      actionLabel: l10n.fileDownload,
      onAction: onDownload,
    );
  }
}

/// The pages of a PDF, drawn by the phone's own PDF renderer (pdfx: PdfRenderer on Android, PDFKit on iOS) and zoomed
/// with a pinch. A file the renderer will not open shows [fallback].
class PdfPages extends StatefulWidget {
  const new({required this.bytes, required this.fallback, super.key});

  final Uint8List bytes;
  final Widget fallback;

  @override
  State<PdfPages> createState() => _PdfPagesState();
}

class _PdfPagesState extends State<PdfPages> {
  late final _controller = PdfControllerPinch(document: PdfDocument.openData(widget.bytes));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PdfViewPinch(
      controller: _controller,
      padding: AppSpacing.xs,
      maxScale: PhotoViewer.maxScale,
      backgroundDecoration: const BoxDecoration(color: AppColors.surface),
      builders: PdfViewPinchBuilders<DefaultBuilderOptions>(
        options: const DefaultBuilderOptions(loaderSwitchDuration: Duration(milliseconds: 200)),
        documentLoaderBuilder: (_) => const SkeletonBox(height: double.infinity),
        pageLoaderBuilder: (_) => const SkeletonBox(height: double.infinity),
        errorBuilder: (_, _) => widget.fallback,
      ),
    );
  }
}
