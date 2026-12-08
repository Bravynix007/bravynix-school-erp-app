import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/field_error_text.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/sticky_bottom_actions.dart';
import 'package:bravynix_school_erp/features/notes/domain/note.dart';
import 'package:bravynix_school_erp/features/notes/domain/notes_repository.dart';
import 'package:bravynix_school_erp/features/notes/presentation/bloc/note_form_bloc.dart';
import 'package:bravynix_school_erp/features/notes/presentation/view/note_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The longest title and text a note takes (API design NOTE-01).
const maxNoteTitle = 255;
const maxNoteContent = 10000;

/// Adds a note, or with [note] changes it (PRD 7.10). Closes with the saved note.
class NoteFormPage extends StatelessWidget {
  const new({this.note, super.key});

  final Note? note;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => NoteFormBloc(getIt<NotesRepository>(), existing: note),
    child: NoteFormView(note: note),
  );
}

class NoteFormView extends StatefulWidget {
  const new({this.note, super.key});

  final Note? note;

  @override
  State<NoteFormView> createState() => _NoteFormViewState();
}

class _NoteFormViewState extends State<NoteFormView> {
  late final _title = TextEditingController(text: widget.note?.title);
  late final _content = TextEditingController(text: widget.note?.content);

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  void _save() => context.read<NoteFormBloc>().add(NoteFormSubmitted(title: _title.text, content: _content.text));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<NoteFormBloc, NoteFormState>(
      listenWhen: (previous, current) => current is NoteFormSaved,
      listener: (context, state) {
        if (state is! NoteFormSaved) return;
        AppSnackbar.show(context, message: l10n.noteSaved, kind: AppSnackbarKind.success);
        context.pop(state.note);
      },
      builder: (context, state) {
        final editing = state is NoteFormEditing ? state : null;
        final failure = editing?.failure;
        final namesField = failure?.namesOnly(const {'title', 'content'}) ?? false;
        return Scaffold(
          body: Column(
            children: [
              AppTopBar(
                title: widget.note == null ? l10n.noteAddTitle : l10n.noteEditTitle,
                onBack: () => context.pop(),
                backTooltip: l10n.back,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.screenMargin),
                  children: [
                    // A refusal that names none of the fields (a note that is gone) is said above them.
                    if (failure != null && !namesField) ...[
                      InlineMessage.error(noteErrorText(l10n, failure), key: const Key('noteForm.error')),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    AppTextField(
                      key: const Key('noteForm.title'),
                      label: l10n.noteFieldTitle,
                      controller: _title,
                      error: failure == null ? null : failureFieldText(l10n, failure, 'title'),
                      inputFormatters: [LengthLimitingTextInputFormatter(maxNoteTitle)],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      key: const Key('noteForm.content'),
                      label: l10n.noteFieldContent,
                      controller: _content,
                      required: true,
                      requiredLabel: l10n.fieldRequired,
                      error: failure == null ? null : failureFieldText(l10n, failure, 'content'),
                      maxLines: 10,
                      keyboardType: TextInputType.multiline,
                      inputFormatters: [LengthLimitingTextInputFormatter(maxNoteContent)],
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: StickyBottomActions(
            primaryLabel: l10n.noteSave,
            primaryLoading: editing?.saving ?? false,
            onPrimary: editing == null || editing.saving ? null : _save,
            secondaryLabel: l10n.cancel,
            onSecondary: () => context.pop(),
          ),
        );
      },
    );
  }
}
