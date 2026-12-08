import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/ads/domain/ad_banner.dart';
import 'package:bravynix_school_erp/features/ads/domain/ads_repository.dart';
import 'package:equatable/equatable.dart';

sealed class AdsEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Opening the list, Try again, and coming back from a form that may have saved a banner.
final class AdsRequested extends AdsEvent {
  const new();
}

/// The person confirmed removing [bannerId].
final class AdRemoveConfirmed extends AdsEvent {
  const new(this.bannerId);

  final String bannerId;

  @override
  List<Object?> get props => [bannerId];
}

sealed class AdsState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class AdsLoading extends AdsState {
  const new();
}

class AdsFailed extends AdsState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// The banners in display order. [busy]: one is being removed. [failure] is why the last removal was refused.
class AdsLoaded extends AdsState {
  const new(this.banners, {this.busy = false, this.failure});

  final List<AdBanner> banners;
  final bool busy;
  final ApiFailure? failure;

  @override
  List<Object?> get props => [banners, busy, failure];
}

/// "Advertisements" (PRD 7.14, ADS-01) with the removal of a banner (ADS-04). A read again keeps the banners on screen
/// until the new ones arrive.
class AdsBloc extends Bloc<AdsEvent, AdsState> {
  new(this._ads) : super(const AdsLoading()) {
    on<AdsRequested>(_onRequested);
    on<AdRemoveConfirmed>(_onRemoveConfirmed);
  }

  final AdsRepository _ads;

  /// Counts the reads, so the answer to an earlier one can tell it is out of date.
  int _round = 0;

  Future<void> _onRequested(AdsRequested event, Emitter<AdsState> emit) async {
    final round = ++_round;
    if (state is! AdsLoaded) emit(const AdsLoading());
    try {
      final banners = await _ads.banners();
      if (round == _round) emit(AdsLoaded(banners));
    } on ApiFailure catch (failure) {
      if (round == _round) emit(AdsFailed(failure));
    }
  }

  Future<void> _onRemoveConfirmed(AdRemoveConfirmed event, Emitter<AdsState> emit) async {
    if (state case final AdsLoaded loaded when !loaded.busy) {
      emit(AdsLoaded(loaded.banners, busy: true));
      List<AdBanner> without() => [
        for (final banner in loaded.banners)
          if (banner.id != event.bannerId) banner,
      ];
      try {
        await _ads.remove(event.bannerId);
        emit(AdsLoaded(without()));
      } on ApiFailure catch (failure) {
        // A banner that is already gone is what the person wanted.
        emit(failure.code == 'NOT_FOUND' ? AdsLoaded(without()) : AdsLoaded(loaded.banners, failure: failure));
      }
    }
  }
}
