import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_icon_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/sticky_bottom_actions.dart';
import 'package:bravynix_school_erp/features/checklists/domain/checklists_repository.dart';
import 'package:bravynix_school_erp/features/checklists/presentation/bloc/checklist_form_bloc.dart';
import 'package:bravynix_school_erp/features/checklists/presentation/view/checklist_error_text.dart';
import 'package:bravynix_school_erp/features/checklists/presentation/view/checklist_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Adds a checklist (PRD 7.10): a title and its points, one field each. Closes with the saved checklist.
class ChecklistFormPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ChecklistFormBloc(getIt<ChecklistsRepository>()),
    child: const ChecklistFormView(),
  );
}

class ChecklistFormView extends StatefulWidget {
  const new({super.key});

  @override
  State<ChecklistFormView> createState() => _ChecklistFormViewState();
}

class _ChecklistFormViewState extends State<ChecklistFormView> {
  final _title = TextEditingController();

  /// One controller for each point field; a form starts with one.
  final _points = [TextEditingController()];

  @override
  void dispose() {
    _title.dispose();
    for (final point in _points) {
      point.dispose();
    }
    super.dispose();
  }

  void _addPoint() => setState(() => _points.add(TextEditingController()));

  void _removePoint(int index) {
    final removed = _points.removeAt(index);
    setState(() {});
    // The field is gone from the tree after this frame; disposing it first would break the build.
    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
  }

  void _save() => context.read<ChecklistFormBloc>().add(
    ChecklistFormSubmitted(title: _title.text, items: [for (final point in _points) point.text]),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<ChecklistFormBloc, ChecklistFormState>(
      listenWhen: (previous, current) => current is ChecklistFormSaved,
      listener: (context, state) {
        if (state is! ChecklistFormSaved) return;
        AppSnackbar.show(context, message: l10n.checklistSaved, kind: AppSnackbarKind.success);
        context.pop(state.checklist);
      },
      builder: (context, state) {
        final editing = state is ChecklistFormEditing ? state : null;
        final failure = editing?.failure;
        final namesField = failure?.namesOnly(const {'title', 'items'}) ?? false;
        final itemsError = failure == null ? null : checklistItemsError(l10n, failure);
        return Scaffold(
          body: Column(
            children: [
              AppTopBar(title: l10n.checklistAddTitle, onBack: () => context.pop(), backTooltip: l10n.back),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.screenMargin),
                  children: [
                    // A refusal that names none of the fields is said above them.
                    if (failure != null && !namesField) ...[
                      InlineMessage.error(checklistErrorText(l10n, failure), key: const Key('checklistForm.error')),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    AppTextField(
                      key: const Key('checklistForm.title'),
                      label: l10n.checklistFieldTitle,
                      controller: _title,
                      required: true,
                      requiredLabel: l10n.fieldRequired,
                      error: failure == null ? null : checklistTitleError(l10n, failure),
                      inputFormatters: [LengthLimitingTextInputFormatter(maxChecklistTitle)],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (var i = 0; i < _points.length; i += 1) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: AppTextField(
                              key: ObjectKey(_points[i]),
                              label: l10n.checklistPointN(i + 1),
                              controller: _points[i],
                              inputFormatters: [LengthLimitingTextInputFormatter(maxChecklistPoint)],
                            ),
                          ),
                          if (_points.length > 1)
                            AppIconButton(
                              key: ValueKey('checklistForm.remove.$i'),
                              icon: Icons.close,
                              tooltip: l10n.checklistRemovePoint,
                              onPressed: () => _removePoint(i),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                    if (itemsError != null) InlineMessage.error(itemsError, key: const Key('checklistForm.itemsError')),
                    AppButton(
                      key: const Key('checklistForm.addPoint'),
                      label: l10n.checklistAddAnotherPoint,
                      icon: Icons.add,
                      variant: AppButtonVariant.secondary,
                      onPressed: _points.length >= maxChecklistItems ? null : _addPoint,
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: StickyBottomActions(
            primaryLabel: l10n.checklistSave,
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
