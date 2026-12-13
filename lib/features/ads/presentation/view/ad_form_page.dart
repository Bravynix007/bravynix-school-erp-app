import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/choice_chip_group.dart';
import 'package:bravynix_school_erp/core/widgets/day_picker.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/section_header.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/stale_copy_guard.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/sticky_bottom_actions.dart';
import 'package:bravynix_school_erp/features/ads/domain/ad_banner.dart';
import 'package:bravynix_school_erp/features/ads/domain/ads_repository.dart';
import 'package:bravynix_school_erp/features/ads/presentation/bloc/ad_form_bloc.dart';
import 'package:bravynix_school_erp/features/ads/presentation/view/ad_error_text.dart';
import 'package:bravynix_school_erp/features/ads/presentation/view/ad_picture_field.dart';
import 'package:bravynix_school_erp/features/ads/presentation/view/ad_text.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/events/domain/event.dart';
import 'package:bravynix_school_erp/features/events/presentation/view/event_scope_fields.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institution.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institutions_repository.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Advertisements → Add banner, or Edit banner on one (ADS-02, ADS-03). Closes with `true` once saved, so the list reads
/// again. An Owner adds a banner for the whole Society or for one Institution, an Admin for one Institution of theirs.
class AdFormPage extends StatelessWidget {
  const new({this.banner, this.clock = DateTime.now, super.key});

  /// The banner to change, or null to add one.
  final AdBanner? banner;

  /// What "today" is, for the days a new banner opens on.
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        AdFormBloc(getIt<AdsRepository>(), getIt<InstitutionsRepository>(), existing: banner)
          ..add(const AdFormStarted()),
    child: AdFormView(
      banner: banner,
      owner: context.read<SessionBloc>().state.activeRole == RoleCode.societyOwner,
      today: Formatters.parseDay(Formatters.schoolDay(clock()))!,
    ),
  );
}

class AdFormView extends StatefulWidget {
  const new({required this.owner, required this.today, this.banner, super.key});

  final AdBanner? banner;

  /// Only an Owner can add a banner for the whole Society.
  final bool owner;

  /// The school day, which a new banner starts on, and ends a month after.
  final DateTime today;

  @override
  State<AdFormView> createState() => _AdFormViewState();
}

class _AdFormViewState extends State<AdFormView> {
  late final _title = TextEditingController(text: widget.banner?.title);
  late final _link = TextEditingController(text: widget.banner?.linkUrl);
  late final _order = TextEditingController(text: '${widget.banner?.displayOrder ?? 0}');
  late DateTime _start = widget.banner?.startDate ?? widget.today;
  late DateTime _end = widget.banner?.endDate ?? _monthAfter(widget.today);
  late AdAudience _audience = widget.banner?.audience ?? AdAudience.everyone;
  late EventScope _scope = widget.owner ? EventScope.society : EventScope.institution;
  String? _institutionId;

  /// The picture the banner will have: the one it holds, until it is replaced or taken off. [_sourceUrl] is where it was
  /// copied from, when it was.
  late String? _imageFileId = widget.banner?.imageId;
  late String? _sourceUrl = widget.banner?.sourceImageUrl;

  /// A picture is on its way, and the form waits for it.
  bool _busy = false;

  /// The same day of the next month, or its last day when that month is shorter (31 January gives 28 February).
  static DateTime _monthAfter(DateTime day) {
    final daysInNext = DateTime(day.year, day.month + 2, 0).day;
    return DateTime(day.year, day.month + 1, day.day < daysInNext ? day.day : daysInNext);
  }

  /// The fields a refusal can name; a refusal that names anything else is said above the form.
  static const _fields = {'title', 'imageFileId', 'linkUrl', 'startDate', 'endDate', 'displayOrder', 'institutionId'};

  /// The Institution a picture is stored for: the banner's own, or for a banner of the whole Society any one the person
  /// reaches; null while a new Institution banner has none chosen.
  String? _pictureInstitution(List<InstitutionSummary> institutions) {
    final banner = widget.banner;
    if (banner?.institutionId case final id?) return id;
    if (banner != null || _scope == EventScope.society) return institutions.firstOrNull?.id;
    return offeredInstitution(institutions, _institutionId);
  }

  /// Changes where a new banner belongs. A picture stored for one Institution is not valid for another, so when the
  /// Institution it is stored for changes, the picture is let go and the field starts again.
  void _place(List<InstitutionSummary> institutions, VoidCallback change) {
    final before = _pictureInstitution(institutions);
    setState(() {
      change();
      if (_pictureInstitution(institutions) != before) {
        _imageFileId = null;
        _sourceUrl = null;
        _busy = false;
      }
    });
  }

  /// The picture the banner holds, shown until another is chosen or it is taken off.
  ImageProvider? get _currentPicture {
    final banner = widget.banner;
    return banner != null && banner.imageId == _imageFileId ? NetworkImage(banner.imageUrl) : null;
  }

  @override
  void dispose() {
    _title.dispose();
    _link.dispose();
    _order.dispose();
    super.dispose();
  }

  void _submit(List<InstitutionSummary> institutions) => context.read<AdFormBloc>().add(
    AdFormSubmitted(
      AdFields(
        input: AdBannerInput(
          title: _title.text.trim(),
          imageFileId: _imageFileId ?? '',
          sourceImageUrl: _sourceUrl,
          linkUrl: _link.text.trim().isEmpty ? null : _link.text.trim(),
          startDate: _start,
          endDate: _end,
          audience: _audience,
          displayOrder: int.tryParse(_order.text) ?? 0,
        ),
        scope: _scope,
        institutionId: offeredInstitution(institutions, _institutionId),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<AdFormBloc, AdFormState>(
      listenWhen: (previous, current) => current is AdFormSaved,
      listener: (context, _) {
        AppSnackbar.show(context, message: l10n.adSaved, kind: AppSnackbarKind.success);
        context.pop(true);
      },
      builder: (context, state) {
        final editing = state is AdFormEditing ? state : null;
        final failure = editing?.failure;
        final noInstitutions = widget.banner == null && editing != null && editing.institutions.isEmpty;
        return StaleCopyGuard(
          stale: failure?.outdatesCopy ?? false,
          child: Scaffold(
            body: Column(
              children: [
                AppTopBar(
                  title: widget.banner == null ? l10n.adAddTitle : l10n.adEditTitle,
                  onBack: () => Navigator.maybePop(context),
                  backTooltip: l10n.back,
                ),
                Expanded(
                  child: switch (state) {
                    AdFormLoading() || AdFormSaved() => SkeletonCards(
                      semanticLabel: l10n.loading,
                      heights: const [64, 64, 64],
                    ),
                    AdFormLoadFailed(:final failure) when failure.code == 'FORBIDDEN' => StatePanel.forbidden(
                      key: const Key('adForm.forbidden'),
                      title: adErrorText(l10n, failure),
                    ),
                    AdFormLoadFailed(:final failure) => StatePanel.error(
                      key: const Key('adForm.failed'),
                      title: adErrorText(l10n, failure),
                      actionLabel: l10n.retry,
                      onAction: () => context.read<AdFormBloc>().add(const AdFormStarted()),
                    ),
                    AdFormEditing() when noInstitutions => StatePanel.empty(
                      key: const Key('adForm.noInstitutions'),
                      title: l10n.errorAdNoInstitutions,
                    ),
                    AdFormEditing(:final institutions) => _form(context, l10n, institutions, failure),
                  },
                ),
              ],
            ),
            bottomNavigationBar: editing == null || noInstitutions
                ? null
                : StickyBottomActions(
                    primaryLabel: l10n.adSave,
                    primaryLoading: editing.saving,
                    onPrimary: editing.saving || _busy ? null : () => _submit(editing.institutions),
                    secondaryLabel: l10n.cancel,
                    onSecondary: () => Navigator.maybePop(context),
                  ),
          ),
        );
      },
    );
  }

  Widget _form(
    BuildContext context,
    AppLocalizations l10n,
    List<InstitutionSummary> institutions,
    ApiFailure? failure,
  ) {
    String? error(String field) => failure == null ? null : adFieldError(l10n, failure, field);
    final first = DateTime(widget.today.year - 1, widget.today.month, widget.today.day);
    final last = DateTime(widget.today.year + 2, widget.today.month, widget.today.day);
    final earliest = [first, ?widget.banner?.startDate].reduce((a, b) => a.isBefore(b) ? a : b);
    final latest = [last, ?widget.banner?.endDate].reduce((a, b) => a.isAfter(b) ? a : b);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenMargin),
      children: [
        // A refused field is shown under it; any other refusal (a scope, a stale banner) is said above.
        if (failure != null && !failure.namesOnly(_fields)) ...[
          // The banner was changed or removed meanwhile, so what is behind this form reads it again.
          InlineMessage.error(
            adErrorText(l10n, failure),
            key: const Key('adForm.error'),
            actionLabel: failure.outdatesCopy ? l10n.backToList : null,
            onAction: () => context.pop(true),
            actionKey: const Key('adForm.backToList'),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        AppTextField(
          key: const Key('adForm.title'),
          label: l10n.adFieldTitle,
          controller: _title,
          required: true,
          requiredLabel: l10n.fieldRequired,
          error: error('title'),
          inputFormatters: [LengthLimitingTextInputFormatter(maxAdTitle)],
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          key: const Key('adForm.link'),
          label: l10n.adFieldLink,
          helper: l10n.adFieldLinkHelper,
          controller: _link,
          keyboardType: TextInputType.url,
          error: error('linkUrl'),
          inputFormatters: [LengthLimitingTextInputFormatter(maxAdUrl)],
        ),
        const SizedBox(height: AppSpacing.sm),
        DayField(
          key: const Key('adForm.start'),
          label: l10n.adFieldStart,
          day: Formatters.isoDay(_start),
          firstDay: earliest,
          lastDay: latest,
          error: error('startDate'),
          // An end that falls before a later start moves with it.
          onChanged: (day) => setState(() {
            _start = Formatters.parseDay(day)!;
            if (_end.isBefore(_start)) _end = _start;
          }),
        ),
        const SizedBox(height: AppSpacing.sm),
        DayField(
          key: const Key('adForm.end'),
          label: l10n.adFieldEnd,
          day: Formatters.isoDay(_end),
          firstDay: earliest,
          lastDay: latest,
          error: error('endDate'),
          onChanged: (day) => setState(() => _end = Formatters.parseDay(day)!),
        ),
        const SizedBox(height: AppSpacing.md),
        SectionHeader(title: l10n.adFieldAudience),
        const SizedBox(height: AppSpacing.xs),
        ChoiceChipGroup<AdAudience>(
          key: const Key('adForm.audience'),
          options: AdAudience.values,
          labelOf: (audience) => AdText.audience(l10n, audience),
          selected: _audience,
          onSelected: (audience) => setState(() => _audience = audience),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          key: const Key('adForm.order'),
          label: l10n.adFieldOrder,
          helper: l10n.adFieldOrderHelper,
          controller: _order,
          keyboardType: TextInputType.number,
          error: error('displayOrder'),
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
        ),
        if (widget.banner == null) ...[
          const SizedBox(height: AppSpacing.md),
          SectionHeader(title: l10n.eventScope),
          const SizedBox(height: AppSpacing.xs),
          EventScopeFields(
            keyPrefix: 'adForm',
            scope: _scope,
            onScope: widget.owner ? (scope) => _place(institutions, () => _scope = scope) : null,
            institutions: institutions,
            institutionId: offeredInstitution(institutions, _institutionId),
            onInstitution: (id) => _place(institutions, () => _institutionId = id),
            error: error('institutionId'),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        SectionHeader(title: l10n.adFieldPicture),
        const SizedBox(height: AppSpacing.xs),
        AdPictureField(
          institutionId: _pictureInstitution(institutions),
          current: _currentPicture,
          onRemoveCurrent: () => setState(() {
            _imageFileId = null;
            _sourceUrl = null;
          }),
          onPicture: (id, source) => setState(() {
            _imageFileId = id;
            _sourceUrl = source;
          }),
          onBusy: (busy) => setState(() => _busy = busy),
          error: error('imageFileId'),
        ),
        if (_busy) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.adUploadingWait,
            key: const Key('adForm.uploadingWait'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}
