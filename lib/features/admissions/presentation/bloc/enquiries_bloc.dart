import 'package:bravynix_school_erp/core/bloc/paged_list_bloc.dart';
import 'package:bravynix_school_erp/core/paging/items_page.dart';
import 'package:bravynix_school_erp/features/admissions/domain/admissions_repository.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';

/// The year or the status group the list is narrowed to changed; the first page is read again.
final class EnquiriesFiltered extends PagedListEvent {
  const new(this.filter);

  final EnquiryFilter filter;

  @override
  List<Object?> get props => [filter];
}

/// The person confirmed Delete on this enquiry's card (ADM-06).
final class EnquiryRemoved extends PagedListEvent {
  const new(this.enquiry);

  final Enquiry enquiry;

  @override
  List<Object?> get props => [enquiry];
}

/// The enquiries of one Institution (ADM-01), searched, filtered and read a page at a time, and the removal of one
/// (ADM-06).
class EnquiriesBloc extends PagedListBloc<Enquiry> {
  new(this._admissions, this.institutionId) {
    on<EnquiriesFiltered>((event, emit) async {
      // Like a search, a filter would drop the outcome of the change that is going, so it waits (the screen locks the
      // filters meanwhile).
      if (event.filter == _filter || (state is PagedListLoaded<Enquiry> && _busy)) return;
      _filter = event.filter;
      await reload(emit);
    });
    on<EnquiryRemoved>(
      (event, emit) => change(emit, event.enquiry, event.enquiry.id, () => _admissions.remove(event.enquiry.id)),
    );
  }

  final AdmissionsRepository _admissions;
  final String institutionId;
  EnquiryFilter _filter = const EnquiryFilter();

  bool get _busy => (state as PagedListLoaded<Enquiry>).busyId != null;

  @override
  Future<ItemsPage<Enquiry>> read(int page, String query) =>
      _admissions.enquiries(institutionId, page: page, query: query, filter: _filter);
}
