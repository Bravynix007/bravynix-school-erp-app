import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/decimal_input.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/stale_copy_guard.dart';
import 'package:bravynix_school_erp/core/widgets/sticky_bottom_actions.dart';
import 'package:bravynix_school_erp/features/grade_bands/domain/grade_band.dart';
import 'package:bravynix_school_erp/features/grade_bands/domain/grade_bands_repository.dart';
import 'package:bravynix_school_erp/features/grade_bands/presentation/bloc/grade_band_form_bloc.dart';
import 'package:bravynix_school_erp/features/grade_bands/presentation/view/grade_band_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Which Institution the form adds a grade band to, and the band it edits (null to add).
class GradeBandFormArgs {
  const new({required this.institutionId, this.band});

  final String institutionId;
  final GradeBand? band;
}

/// School setup → Grade bands → Add, or Edit on one band (GRD-02, GRD-03). Closes with `true` once saved, so the list
/// behind it reads again.
class GradeBandFormPage extends StatelessWidget {
  const new({required this.args, super.key});

  final GradeBandFormArgs args;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => GradeBandFormBloc(getIt<GradeBandsRepository>(), args.institutionId, existing: args.band),
    child: GradeBandFormView(band: args.band),
  );
}

class GradeBandFormView extends StatefulWidget {
  const new({this.band, super.key});

  final GradeBand? band;

  @override
  State<GradeBandFormView> createState() => _GradeBandFormViewState();
}

class _GradeBandFormViewState extends State<GradeBandFormView> {
  late final TextEditingController _name = TextEditingController(text: widget.band?.name);
  late final TextEditingController _min = TextEditingController(
    text: widget.band == null ? null : gradeNumberText(widget.band!.minPercentage),
  );
  late final TextEditingController _max = TextEditingController(
    text: widget.band == null ? null : gradeNumberText(widget.band!.maxPercentage),
  );
  late final TextEditingController _point = TextEditingController(
    text: widget.band?.gradePoint == null ? null : gradeNumberText(widget.band!.gradePoint!),
  );
  late final TextEditingController _description = TextEditingController(text: widget.band?.description);

  /// The fields a refusal can name; a refusal that names anything else is said above the form.
  static const _fields = {'name', 'minPercentage', 'maxPercentage', 'gradePoint', 'description'};

  @override
  void dispose() {
    _name.dispose();
    _min.dispose();
    _max.dispose();
    _point.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final band = widget.band;
    return BlocConsumer<GradeBandFormBloc, GradeBandFormState>(
      listenWhen: (previous, current) => current is GradeBandFormSaved,
      listener: (context, _) {
        AppSnackbar.show(context, message: l10n.gradeBandSaved, kind: AppSnackbarKind.success);
        context.pop(true);
      },
      builder: (context, state) {
        final editing = state is GradeBandFormEditing ? state : const GradeBandFormEditing(saving: true);
        final failure = editing.failure;
        String? error(String field) => failure == null ? null : gradeBandFieldError(l10n, failure, field);
        // A refused field is shown under it; any other refusal (a stale band) is said above.
        final onFields = failure != null && failure.namesOnly(_fields);
        return StaleCopyGuard(
          stale: failure?.outdatesCopy ?? false,
          child: Scaffold(
            body: Column(
              children: [
                AppTopBar(
                  title: band == null ? l10n.gradeBandAddTitle : l10n.gradeBandEditTitle,
                  onBack: () => Navigator.maybePop(context),
                  backTooltip: l10n.back,
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.screenMargin),
                    children: [
                      if (failure != null && !onFields) ...[
                        // The band was changed meanwhile and no endpoint reads one band, so the list is read again.
                        InlineMessage.error(
                          gradeBandErrorText(l10n, failure),
                          key: const Key('gradeBandForm.error'),
                          actionLabel: failure.code == 'VERSION_CONFLICT' ? l10n.backToList : null,
                          onAction: () => context.pop(true),
                          actionKey: const Key('gradeBandForm.backToList'),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      AppTextField(
                        key: const Key('gradeBandForm.name'),
                        label: l10n.gradeBandName,
                        controller: _name,
                        helper: l10n.gradeBandNameHelper,
                        required: true,
                        requiredLabel: l10n.fieldRequired,
                        error: error('name'),
                        inputFormatters: [LengthLimitingTextInputFormatter(20)],
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        key: const Key('gradeBandForm.min'),
                        label: l10n.gradeBandMin,
                        controller: _min,
                        helper: l10n.gradeBandRangeHelper,
                        required: true,
                        requiredLabel: l10n.fieldRequired,
                        error: error('minPercentage'),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: decimalInputFormatters(),
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        key: const Key('gradeBandForm.max'),
                        label: l10n.gradeBandMax,
                        controller: _max,
                        required: true,
                        requiredLabel: l10n.fieldRequired,
                        error: error('maxPercentage'),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: decimalInputFormatters(),
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        key: const Key('gradeBandForm.point'),
                        label: l10n.gradeBandPointLabel,
                        controller: _point,
                        helper: l10n.gradeBandPointHelper,
                        error: error('gradePoint'),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: decimalInputFormatters(),
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        key: const Key('gradeBandForm.description'),
                        label: l10n.gradeBandDescription,
                        controller: _description,
                        helper: l10n.gradeBandDescriptionHelper,
                        error: error('description'),
                        inputFormatters: [LengthLimitingTextInputFormatter(100)],
                        textInputAction: TextInputAction.done,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            bottomNavigationBar: StickyBottomActions(
              primaryLabel: l10n.gradeBandSave,
              primaryLoading: editing.saving,
              onPrimary: editing.saving
                  ? null
                  : () => context.read<GradeBandFormBloc>().add(
                      GradeBandFormSubmitted(
                        GradeBandFields(
                          name: _name.text,
                          minPercentage: _min.text,
                          maxPercentage: _max.text,
                          gradePoint: _point.text,
                          description: _description.text,
                        ),
                      ),
                    ),
              secondaryLabel: l10n.cancel,
              onSecondary: () => Navigator.maybePop(context),
            ),
          ),
        );
      },
    );
  }
}
