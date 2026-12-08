import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_dialog.dart';
import 'package:bravynix_school_erp/core/widgets/app_icon_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/features/notes/domain/note.dart';
import 'package:bravynix_school_erp/features/notes/domain/notes_repository.dart';
import 'package:bravynix_school_erp/features/notes/presentation/bloc/note_bloc.dart';
import 'package:bravynix_school_erp/features/notes/presentation/view/note_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// One note read in full (PRD 7.10), with its date, and the pin, edit and delete of it.
class NotePage extends StatelessWidget {
  const new({required this.note, super.key});

  final Note note;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => NoteBloc(getIt<NotesRepository>(), note),
    child: const NoteView(),
  );
}

class NoteView extends StatelessWidget {
  const new({super.key});

  /// Opens the form on this note; the note is shown as the form saved it.
  static Future<void> _edit(BuildContext context, Note note) async {
    final bloc = context.read<NoteBloc>();
    final saved = await context.push<Note>(AppRoutes.noteForm, extra: note);
    if (saved != null) bloc.add(NoteReplaced(saved));
  }

  static Future<void> _confirmDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<NoteBloc>();
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.noteDeleteTitle,
      message: l10n.noteDeleteMessage,
      confirmLabel: l10n.noteDeleteConfirm,
      cancelLabel: l10n.cancel,
      destructive: true,
      icon: Icons.delete_outline,
    );
    if (confirmed ?? false) bloc.add(const NoteDeleteConfirmed());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return BlocConsumer<NoteBloc, NoteState>(
      listenWhen: (previous, current) => current is NoteDeleted,
      listener: (context, _) {
        AppSnackbar.show(context, message: l10n.noteDeleted, kind: AppSnackbarKind.success);
        context.pop(true);
      },
      builder: (context, state) {
        final shown = state is NoteShown ? state : null;
        final note = shown?.note;
        return Scaffold(
          body: Column(
            children: [
              AppTopBar(
                title: l10n.noteTitle,
                onBack: () => context.pop(),
                backTooltip: l10n.back,
                actions: [
                  if (shown != null) ...[
                    AppIconButton(
                      key: const Key('note.pin'),
                      icon: shown.note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                      tooltip: shown.note.isPinned ? l10n.noteUnpin : l10n.notePin,
                      onPressed: shown.busy ? null : () => context.read<NoteBloc>().add(const NotePinToggled()),
                    ),
                    AppIconButton(
                      key: const Key('note.edit'),
                      icon: Icons.edit_outlined,
                      tooltip: l10n.noteEdit,
                      onPressed: shown.busy ? null : () => unawaited(_edit(context, shown.note)),
                    ),
                    AppIconButton(
                      key: const Key('note.delete'),
                      icon: Icons.delete_outline,
                      tooltip: l10n.noteDelete,
                      onPressed: shown.busy ? null : () => unawaited(_confirmDelete(context)),
                    ),
                  ],
                ],
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.screenMargin),
                  children: [
                    if (shown?.failure case final failure?) ...[
                      InlineMessage.error(noteErrorText(l10n, failure), key: const Key('note.failed')),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    if (note != null)
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (note.title case final title?) ...[
                              Text(title, key: const Key('note.title'), style: text.titleMedium),
                              const SizedBox(height: AppSpacing.xs),
                            ],
                            Text(l10n.noteUpdated(Formatters.instant(note.updatedAt)), style: text.bodySmall),
                            const SizedBox(height: AppSpacing.sm),
                            Text(note.content, key: const Key('note.content'), style: text.bodyMedium),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
