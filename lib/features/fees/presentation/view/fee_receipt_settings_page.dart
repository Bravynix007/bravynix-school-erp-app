import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_avatar.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_switch_tile.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/logo_avatar.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_receipt_settings.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';
import 'package:bravynix_school_erp/features/fees/presentation/bloc/fee_receipt_settings_bloc.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fee_receipt_text.dart';
import 'package:bravynix_school_erp/features/institutions/presentation/view/institution_scope.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// School setup → Fee receipt (PRD 8.4): whether the school's fee receipts show its logo, address and phone number, with
/// a preview. Owners and Institution Admins reach School setup and both set it.
class FeeReceiptSettingsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // A Material and not a Scaffold: the form below has its own, and the scope's panels still need a Material.
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        children: [
          AppTopBar(title: l10n.feeReceiptTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          Expanded(
            child: InstitutionScope(
              builder: (context, institution) => BlocProvider(
                create: (_) =>
                    FeeReceiptSettingsBloc(getIt<FeesRepository>(), institution.id)
                      ..add(const FeeReceiptSettingsRequested()),
                child: FeeReceiptSettingsView(schoolName: institution.name),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FeeReceiptSettingsView extends StatelessWidget {
  const new({required this.schoolName, super.key});

  /// Names the logo, whose first letter stands for it while it loads.
  final String schoolName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void reload() => context.read<FeeReceiptSettingsBloc>().add(const FeeReceiptSettingsRequested());
    return Scaffold(
      body: BlocConsumer<FeeReceiptSettingsBloc, FeeReceiptSettingsState>(
        listenWhen: (_, state) => state is FeeReceiptSettingsSaved || state is FeeReceiptPreviewed,
        listener: (context, state) {
          if (state case FeeReceiptPreviewed(:final pdf)) {
            unawaited(context.push(AppRoutes.feeReceiptPreview, extra: pdf));
          } else {
            AppSnackbar.show(context, message: l10n.feeReceiptSaved, kind: AppSnackbarKind.success);
          }
        },
        builder: (context, state) => switch (state) {
          FeeReceiptSettingsLoading() => SkeletonCards(semanticLabel: l10n.loading, heights: const [160, 144, 120]),
          FeeReceiptSettingsFailed(:final failure) when failure.refused => StatePanel.forbidden(
            key: const Key('feeReceipt.forbidden'),
            title: _errorText(l10n, failure),
          ),
          FeeReceiptSettingsFailed(:final failure) => StatePanel.error(
            key: const Key('feeReceipt.failed'),
            title: _errorText(l10n, failure),
            actionLabel: l10n.retry,
            onAction: reload,
          ),
          FeeReceiptSettingsOpen() => _Form(state: state, schoolName: schoolName, onReload: reload),
        },
      ),
    );
  }
}

String _errorText(AppLocalizations l10n, ApiFailure failure) =>
    apiErrorText(l10n, failure, notFound: l10n.errorInstitutionNotFound);

class _Form extends StatefulWidget {
  const new({required this.state, required this.schoolName, required this.onReload});

  final FeeReceiptSettingsOpen state;
  final String schoolName;
  final VoidCallback onReload;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final GlobalKey<State<StatefulWidget>> _addressField = GlobalKey();
  final GlobalKey<State<StatefulWidget>> _phoneField = GlobalKey();
  late bool _showLogo;
  late bool _showAddress;
  late bool _showPhone;

  @override
  void initState() {
    super.initState();
    _fill();
  }

  @override
  void didUpdateWidget(_Form old) {
    super.didUpdateWidget(old);
    // A save answers with what is now stored.
    if (old.state.settings != widget.state.settings) _fill();
    final failure = widget.state.failure;
    if (failure != null && failure != old.state.failure) _showRefused(failure);
  }

  @override
  void dispose() {
    _address.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _fill() {
    final FeeReceiptSettings(:choice, :profile) = widget.state.settings;
    _showLogo = choice.showLogo;
    _showAddress = choice.showAddress;
    _showPhone = choice.showPhone;
    _address.text = choice.address ?? profile.address ?? '';
    _phone.text = choice.phone ?? profile.phone ?? '';
  }

  /// Brings the first refused field into view: its words are under it, which may be far above the button pressed.
  void _showRefused(ApiFailure failure) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final field = failure.fieldError('address') != null
          ? _addressField
          : failure.fieldError('phone') != null
          ? _phoneField
          : null;
      // No context: the refusal names no field, or one that is switched off and said by the buttons.
      final shown = field?.currentContext;
      if (shown != null) Scrollable.ensureVisible(shown);
    });
  }

  FeeReceiptInput get _input => FeeReceiptInput(
    showLogo: _showLogo,
    showAddress: _showAddress,
    address: _address.text,
    showPhone: _showPhone,
    phone: _phone.text,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = widget.state;
    final profile = state.settings.profile;
    final busy = state.busy != null;
    final failure = state.failure;
    // A refused line is shown under its field while the field is on the screen; anything else is said by the buttons.
    final onFields = failure != null && failure.namesOnly({if (_showAddress) 'address', if (_showPhone) 'phone'});
    final bloc = context.read<FeeReceiptSettingsBloc>();

    Widget card({required Widget toggle, Widget? below}) => AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          toggle,
          if (below != null) ...[const SizedBox(height: AppSpacing.xs), below],
        ],
      ),
    );
    ValueChanged<bool>? turn(ValueChanged<bool> set) => busy ? null : (on) => setState(() => set(on));

    // Built whole, not as it scrolls, so a refused field out of view is there to be brought back.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screenMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          card(
            toggle: AppSwitchTile(
              key: const Key('feeReceipt.showLogo'),
              title: l10n.feeReceiptLogo,
              subtitle: l10n.feeReceiptLogoSubtitle,
              value: _showLogo,
              onChanged: turn((on) => _showLogo = on),
            ),
            below: _logo(context),
          ),
          const SizedBox(height: AppSpacing.sm),
          card(
            toggle: AppSwitchTile(
              key: const Key('feeReceipt.showAddress'),
              title: l10n.feeReceiptAddress,
              value: _showAddress,
              onChanged: turn((on) => _showAddress = on),
            ),
            below: !_showAddress
                ? null
                : KeyedSubtree(
                    key: _addressField,
                    child: AppTextField(
                      key: const Key('feeReceipt.address'),
                      label: l10n.feeReceiptAddressField,
                      controller: _address,
                      enabled: !busy,
                      helper: profile.address == null ? l10n.feeReceiptNotInProfile : l10n.feeReceiptAddressFromProfile,
                      error: failure == null ? null : feeReceiptFieldError(l10n, failure, 'address'),
                      maxLines: 3,
                      inputFormatters: [LengthLimitingTextInputFormatter(300)],
                    ),
                  ),
          ),
          const SizedBox(height: AppSpacing.sm),
          card(
            toggle: AppSwitchTile(
              key: const Key('feeReceipt.showPhone'),
              title: l10n.feeReceiptPhone,
              value: _showPhone,
              onChanged: turn((on) => _showPhone = on),
            ),
            below: !_showPhone
                ? null
                : KeyedSubtree(
                    key: _phoneField,
                    child: AppTextField(
                      key: const Key('feeReceipt.phone'),
                      label: l10n.feeReceiptPhoneField,
                      controller: _phone,
                      enabled: !busy,
                      helper: profile.phone == null ? l10n.feeReceiptNotInProfile : l10n.feeReceiptPhoneFromProfile,
                      error: failure == null ? null : feeReceiptFieldError(l10n, failure, 'phone'),
                      keyboardType: TextInputType.phone,
                      inputFormatters: [LengthLimitingTextInputFormatter(20)],
                      textInputAction: TextInputAction.done,
                    ),
                  ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (failure != null && !onFields) ...[
            // Someone else saved first, so the screen is read again before another Save can succeed (API design 8.2).
            InlineMessage.error(
              _errorText(l10n, failure),
              key: const Key('feeReceipt.error'),
              actionLabel: failure.code == 'VERSION_CONFLICT' ? l10n.institutionReload : null,
              onAction: widget.onReload,
              actionKey: const Key('feeReceipt.reload'),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          AppButton(
            key: const Key('feeReceipt.preview'),
            label: l10n.feeReceiptPreview,
            variant: AppButtonVariant.secondary,
            loading: state.busy == FeeReceiptAction.previewing,
            fitLabel: true,
            onPressed: busy ? null : () => bloc.add(FeeReceiptPreviewRequested(_input)),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppButton(
            key: const Key('feeReceipt.save'),
            label: l10n.feeReceiptSave,
            loading: state.busy == FeeReceiptAction.saving,
            fitLabel: true,
            onPressed: busy ? null : () => bloc.add(FeeReceiptSettingsSubmitted(_input)),
          ),
        ],
      ),
    );
  }

  /// The profile's logo as a receipt draws it, or why it cannot.
  Widget _logo(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = widget.state.settings.profile;
    final note = Theme.of(context).textTheme.bodySmall;
    if (profile.logoUrl == null) return Text(l10n.feeReceiptNoLogo, style: note);
    if (!profile.logoPrintable) {
      return InlineMessage.warning(l10n.feeReceiptLogoNotPrintable, key: const Key('feeReceipt.logoNotPrintable'));
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: LogoAvatar.network(name: widget.schoolName, url: profile.logoUrl, size: AvatarSize.large),
    );
  }
}
