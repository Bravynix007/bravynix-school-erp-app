import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/home/domain/home_overview.dart';
import 'package:bravynix_school_erp/features/home/domain/home_repository.dart';
import 'package:equatable/equatable.dart';

sealed class HomeEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Opening the home, and Try again after it could not be read.
final class HomeStarted extends HomeEvent {
  const new();
}

/// Coming back to the home from a screen where something may have changed, and pulling it down: the cards are read
/// again, and the ones on show stay until the new ones are in.
final class HomeRefreshed extends HomeEvent {
  const new();
}

sealed class HomeState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class HomeLoading extends HomeState {
  const new();
}

class HomeFailed extends HomeState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

class HomeReady extends HomeState {
  const new(this.overview, {this.refreshing = false, this.refreshFailure});

  final HomeOverview overview;

  /// A newer read is on its way; these cards stay on show until it is in.
  final bool refreshing;

  /// Why the last refresh did not bring newer cards; the old ones stay on show.
  final ApiFailure? refreshFailure;

  @override
  List<Object?> get props => [overview, refreshing, refreshFailure];
}

/// The home cards of one Institution or child (HOME-01), read in one call.
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  new(this._home, this._scope) : super(const HomeLoading()) {
    on<HomeStarted>(_onStarted);
    on<HomeRefreshed>(_onRefreshed);
  }

  final HomeRepository _home;
  final HomeScope _scope;

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    emit(const HomeLoading());
    try {
      emit(HomeReady(await _home.overview(_scope)));
    } on ApiFailure catch (failure) {
      emit(HomeFailed(failure));
    }
  }

  Future<void> _onRefreshed(HomeRefreshed event, Emitter<HomeState> emit) async {
    final shown = state;
    if (shown is HomeLoading) return;
    if (shown is! HomeReady) {
      add(const HomeStarted());
      return;
    }
    if (shown.refreshing) return;
    emit(HomeReady(shown.overview, refreshing: true));
    try {
      emit(HomeReady(await _home.overview(_scope)));
    } on ApiFailure catch (failure) {
      emit(HomeReady(shown.overview, refreshFailure: failure));
    }
  }
}
