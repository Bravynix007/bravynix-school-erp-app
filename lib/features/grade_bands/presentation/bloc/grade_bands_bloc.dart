import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/features/grade_bands/domain/grade_band.dart';
import 'package:bravynix_school_erp/features/grade_bands/domain/grade_bands_repository.dart';

final class GradeBandDeactivated extends ListEvent {
  const new(this.band);

  final GradeBand band;

  @override
  List<Object?> get props => [band];
}

/// The grade bands of one Institution (GRD-01), and deactivating one (GRD-04).
class GradeBandsBloc extends ListBloc<GradeBand> {
  new(this._bands, this.institutionId) {
    on<GradeBandDeactivated>(
      (event, emit) => change(emit, event.band, event.band.id, () => _bands.deactivate(event.band.id)),
    );
  }

  final GradeBandsRepository _bands;
  final String institutionId;

  @override
  Future<List<GradeBand>> read() => _bands.bands(institutionId);
}
