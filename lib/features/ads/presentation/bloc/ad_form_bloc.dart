import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/validation/field_problems.dart';
import 'package:bravynix_school_erp/features/ads/domain/ad_banner.dart';
import 'package:bravynix_school_erp/features/ads/domain/ads_repository.dart';
import 'package:bravynix_school_erp/features/events/domain/event.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institution.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institutions_repository.dart';
import 'package:equatable/equatable.dart';

/// What the form holds: the banner as typed, and for a new banner its [scope] and, for an Institution, which one.
class AdFields extends Equatable {
  const new({required this.input, this.scope = EventScope.institution, this.institutionId});

  /// [AdBannerInput.imageFileId] is empty until a picture is chosen.
  final AdBannerInput input;
  final EventScope scope;
  final String? institutionId;

  @override
  List<Object?> get props => [input, scope, institutionId];
}

sealed class AdFormEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Reads the Institutions the form offers; sent again on Try again.
final class AdFormStarted extends AdFormEvent {
  const new();
}

final class AdFormSubmitted extends AdFormEvent {
  const new(this.fields);

  final AdFields fields;

  @override
  List<Object?> get props => [fields];
}

sealed class AdFormState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class AdFormLoading extends AdFormState {
  const new();
}

class AdFormLoadFailed extends AdFormState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// The form is open, with the Institutions it can use ([institutions]). [failure] is why the last save was refused.
class AdFormEditing extends AdFormState {
  const new(this.institutions, {this.saving = false, this.failure});

  final List<InstitutionSummary> institutions;
  final bool saving;
  final ApiFailure? failure;

  @override
  List<Object?> get props => [institutions, saving, failure];
}

class AdFormSaved extends AdFormState {
  const new(this.banner);

  final AdBanner banner;

  @override
  List<Object?> get props => [banner];
}

/// Creates a banner (ADS-02), or, with [existing], changes that banner (ADS-03).
class AdFormBloc extends Bloc<AdFormEvent, AdFormState> {
  new(this._ads, this._institutions, {this.existing}) : super(const AdFormLoading()) {
    on<AdFormStarted>(_onStarted);
    on<AdFormSubmitted>(_onSubmitted);
  }

  final AdsRepository _ads;
  final InstitutionsRepository _institutions;
  final AdBanner? existing;

  Future<void> _onStarted(AdFormStarted event, Emitter<AdFormState> emit) async {
    emit(const AdFormLoading());
    try {
      // A new banner asks which Institution; a change to a banner of the whole Society needs one to upload a picture
      // for. An Institution's own banner names its Institution.
      final institutions = existing == null || existing?.scope == EventScope.society
          ? await _institutions.institutions()
          : const <InstitutionSummary>[];
      emit(AdFormEditing(institutions));
    } on ApiFailure catch (failure) {
      emit(AdFormLoadFailed(failure));
    }
  }

  Future<void> _onSubmitted(AdFormSubmitted event, Emitter<AdFormState> emit) async {
    if (state case final AdFormEditing editing when !editing.saving) {
      final fields = event.fields;
      final input = fields.input;
      final problems = FieldProblems()
        ..requireText('title', input.title)
        ..requireText('imageFileId', input.imageFileId);
      if (input.endDate.isBefore(input.startDate)) problems.add('endDate', 'OUT_OF_RANGE');
      if (input.linkUrl case final link? when !isHttpsAddress(link)) problems.add('linkUrl', 'INVALID_URL');
      if (existing == null && fields.scope == EventScope.institution) {
        problems.requireChoice('institutionId', fields.institutionId);
      }
      if (problems.failure case final failure?) {
        emit(AdFormEditing(editing.institutions, failure: failure));
        return;
      }
      emit(AdFormEditing(editing.institutions, saving: true));
      try {
        emit(
          AdFormSaved(
            existing == null
                ? await _ads.create(input, scope: fields.scope, institutionId: _institutionOf(fields))
                : await _ads.change(existing!, input),
          ),
        );
      } on ApiFailure catch (failure) {
        emit(AdFormEditing(editing.institutions, failure: failure));
      }
    }
  }

  /// A Society banner names no Institution.
  static String? _institutionOf(AdFields fields) =>
      fields.scope == EventScope.institution ? fields.institutionId : null;
}
