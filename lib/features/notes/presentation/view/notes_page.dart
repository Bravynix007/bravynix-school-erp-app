import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:bravynix_school_erp/features/notes/domain/note.dart';
import 'package:bravynix_school_erp/features/notes/domain/notes_repository.dart';
import 'package:bravynix_school_erp/features/notes/presentation/bloc/notes_bloc.dart';
import 'package:bravynix_school_erp/features/notes/presentation/view/note_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// "My Notes" (PRD 7.10): the person's own notes, pinned first. Private to the person, in every role.
class NotesPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => NotesBloc(getIt<NotesRepository>())..add(const NotesRequested()),
    child: const NotesView(),
  );
}

class NotesView extends StatelessWidget {
  const new({super.key});

  /// Opens the form for a new note, and reads the list again when it saved one.
  static Future<void> _add(BuildContext context) async {
    final bloc = context.read<NotesBloc>();
    final saved = await context.push<Note>(AppRoutes.noteForm);
    if (saved != null) bloc.add(const NotesRequested());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<NotesBloc>();
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: l10n.notesTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenMargin, vertical: AppSpacing.xs),
            child: AppButton(
              key: const Key('notes.add'),
              label: l10n.notesAdd,
              icon: Icons.add,
              variant: AppButtonVariant.secondary,
              onPressed: () => unawaited(_add(context)),
            ),
          ),
          Expanded(
            child: BlocBuilder<NotesBloc, NotesState>(
              builder: (context, state) => switch (state) {
                NotesLoading() => SkeletonCards(semanticLabel: l10n.loading, heights: const [88, 88, 88]),
                NotesFailed(:final failure) => StatePanel.error(
                  key: const Key('notes.failed'),
                  title: noteErrorText(l10n, failure),
                  actionLabel: l10n.retry,
                  onAction: () => bloc.add(const NotesRequested()),
                ),
                NotesLoaded(:final notes) when notes.isEmpty => StatePanel.empty(
                  key: const Key('notes.empty'),
                  title: l10n.notesEmptyTitle,
                  message: l10n.notesEmptyMessage,
                ),
                NotesLoaded(:final notes) => ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenMargin,
                    0,
                    AppSpacing.screenMargin,
                    AppSpacing.screenMargin,
                  ),
                  children: [
                    for (final note in notes) ...[
                      _NoteCard(note: note, onClosed: () => bloc.add(const NotesRequested())),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                  ],
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const new({required this.note, required this.onClosed});

  final Note note;

  /// Said when the note's screen closes: it may have been pinned, changed or deleted, so the list is read again.
  final VoidCallback onClosed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final title = note.title;
    final when = Formatters.instant(note.updatedAt);
    return AppCard(
      key: ValueKey('notes.item.${note.id}'),
      onTap: () async {
        await context.push<bool>(AppRoutes.note, extra: note);
        onClosed();
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            // A word wider than the line is shrunk to fit it rather than broken in half.
            child: LayoutBuilder(
              builder: (context, constraints) {
                final titleStyle = text.titleSmall;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null)
                      Text(
                        title,
                        style: titleStyle,
                        textScaler: fitWordScaler(context, title, titleStyle, constraints.maxWidth),
                      ),
                    Text(
                      note.content,
                      style: text.bodyMedium,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      when,
                      style: text.bodySmall,
                      textScaler: fitWordScaler(context, when, text.bodySmall, constraints.maxWidth),
                    ),
                  ],
                );
              },
            ),
          ),
          if (note.isPinned)
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.xs, top: AppSpacing.xxs),
              child: Semantics(
                label: l10n.notesPinned,
                child: Icon(Icons.push_pin, size: 18, color: Theme.of(context).colorScheme.primary),
              ),
            ),
        ],
      ),
    );
  }
}
