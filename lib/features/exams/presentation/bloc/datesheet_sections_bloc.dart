import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/features/sections/domain/section_options.dart';

/// The sections of one Institution, for the section a datesheet is narrowed to.
class DatesheetSectionsBloc extends ListBloc<SectionChoice> {
  new(this._options, this.institutionId);

  final SectionOptionsSource _options;
  final String institutionId;

  @override
  Future<List<SectionChoice>> read() async => (await _options.read(institutionId)).sections;
}
