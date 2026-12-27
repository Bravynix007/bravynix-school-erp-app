import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/bloc/paged_list_bloc.dart';
import 'package:bravynix_school_erp/core/widgets/app_fab.dart';
import 'package:bravynix_school_erp/core/widgets/app_filter_bar.dart';
import 'package:bravynix_school_erp/core/widgets/app_menu_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/paged_list_view.dart';
import 'package:bravynix_school_erp/core/widgets/person_list_tile.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_years_repository.dart';
import 'package:bravynix_school_erp/features/classes/domain/classes_repository.dart';
import 'package:bravynix_school_erp/features/institutions/presentation/view/institution_scope.dart';
import 'package:bravynix_school_erp/features/sections/domain/section_options.dart';
import 'package:bravynix_school_erp/features/sections/domain/sections_repository.dart';
import 'package:bravynix_school_erp/features/students/domain/student.dart';
import 'package:bravynix_school_erp/features/students/domain/students_repository.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/student_filters_bloc.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/students_bloc.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_error_text.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_filter_sheet.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_form_page.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_promote_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// School setup → Students: the students of the chosen Institution (STU-01). Owners and Institution Admins reach School
/// setup, and both may deactivate (STU-05).
class StudentsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // The one Scaffold of the screen is the list's own (in [StudentsView]), so that a snackbar, such as the one the form
    // shows once a student is added, is lifted above its floating button.
    // A Material and not a Scaffold: the scope's panels (no access, failed) need one for their text style, and a
    // Scaffold here would bring the snackbar back below the button.
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        children: [
          AppTopBar(title: l10n.studentsTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          Expanded(
            child: InstitutionScope(
              builder: (context, institution) => MultiRepositoryProvider(
                providers: [
                  // The list names the sections and the filters offer them: read once.
                  RepositoryProvider(
                    create: (_) => SectionOptionsSource(
                      years: getIt<AcademicYearsRepository>(),
                      classes: getIt<ClassesRepository>(),
                      sections: getIt<SectionsRepository>(),
                    ),
                  ),
                ],
                child: MultiBlocProvider(
                  providers: [
                    BlocProvider(
                      create: (context) => StudentsBloc(
                        getIt<StudentsRepository>(),
                        context.read<SectionOptionsSource>(),
                        institution.id,
                      )..add(const PagedListRequested()),
                    ),
                    BlocProvider(
                      create: (context) =>
                          StudentFiltersBloc(context.read<SectionOptionsSource>(), institution.id)
                            ..add(const StudentFiltersStarted()),
                    ),
                  ],
                  child: const StudentsView(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens the form that adds a student to this Institution; one saved joins the list, so it is read again when the form
/// closes with true.
Future<void> _openAddForm(BuildContext context) async {
  final bloc = context.read<StudentsBloc>();
  final saved = await context.push<bool>(AppRoutes.studentForm, extra: StudentFormArgs.add(bloc.institutionId));
  if (saved ?? false) bloc.add(const PagedListRequested());
}

/// Opens the form that promotes a class or a section; a promotion changes the list, so it is read again when the form
/// closes with true.
Future<void> _openPromoteForm(BuildContext context) async {
  final bloc = context.read<StudentsBloc>();
  final saved = await context.push<bool>(AppRoutes.studentPromote, extra: StudentPromoteArgs.group(bloc.institutionId));
  if (saved ?? false) bloc.add(const PagedListRequested());
}

/// Opens the import of students from a file; students that were imported change the list, so it is read again when the
/// screen closes with true.
Future<void> _openImport(BuildContext context) async {
  final bloc = context.read<StudentsBloc>();
  final started = await context.push<bool>(AppRoutes.studentImport, extra: bloc.institutionId);
  if (started ?? false) bloc.add(const PagedListRequested());
}

/// Opens one student's profile; Edit there changes the student, so the list is read again on the way back.
Future<void> _openProfile(BuildContext context, String id) async {
  final bloc = context.read<StudentsBloc>();
  await context.push<void>(AppRoutes.student(id));
  if (!bloc.isClosed) bloc.add(const PagedListRequested());
}

/// The students of one Institution, under the switcher: a search box, the year, class and section filters, a menu for
/// what is done to a class or a file of them, and the pages read so far as the rows of one glass card, with Add student
/// floating over it. What is done to one student (Move, Promote, Deactivate) is on their profile.
class StudentsView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<StudentsBloc>();
    return BlocListener<StudentFiltersBloc, StudentFiltersState>(
      listenWhen: (previous, current) =>
          current is StudentFiltersReady && (previous is! StudentFiltersReady || previous.filter != current.filter),
      listener: (context, state) {
        if (state is StudentFiltersReady) bloc.add(StudentsFiltered(state.filter));
      },
      // The button floats over this body only, under the bar and the switcher.
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: _OnceRead(
          child: AppFab(
            key: const Key('students.add'),
            icon: Icons.add,
            label: l10n.studentsAddTitle,
            onPressed: () => unawaited(_openAddForm(context)),
          ),
        ),
        body: Builder(
          builder: (context) => PagedListView<StudentListEntry>(
            bloc: bloc,
            keyPrefix: 'students',
            searchHint: l10n.studentsSearchHint,
            searchClearTooltip: l10n.studentsSearchClear,
            loadMoreLabel: l10n.studentsLoadMore,
            errorText: (failure) => studentErrorText(l10n, failure),
            onRetry: () {
              bloc.add(const PagedListRequested());
              // The filters read the same options, so they try again with the list when they failed; a chosen filter stays.
              final filters = context.read<StudentFiltersBloc>();
              if (filters.state is StudentFiltersFailed) filters.add(const StudentFiltersStarted());
            },
            belowSearch: (context, {required idle}) => const _FiltersAndMenu(),
            empty: (context, query) => _Empty(query: query),
            grouped: true,
            flushRows: true,
            bottomPadding: AppFab.listClearance(context, l10n.studentsAddTitle),
            idOf: (entry) => entry.summary.id,
            itemBuilder: (context, entry, {required busy, required locked}) => _StudentRow(entry: entry),
          ),
        ),
      ),
    );
  }
}

/// Shows [child] once the list is read (an empty one is read too), and nothing while it loads or after it failed: a role
/// that may not see students may not add or import them either.
class _OnceRead extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => BlocSelector<StudentsBloc, PagedListState<StudentListEntry>, bool>(
    selector: (state) => state is PagedListLoaded<StudentListEntry>,
    builder: (context, read) => read ? child : const SizedBox.shrink(),
  );
}

/// What an empty list says: nothing at all yet, nothing for the search, or nothing for the filters.
class _Empty extends StatelessWidget {
  const new({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filtered = switch (context.watch<StudentFiltersBloc>().state) {
      StudentFiltersReady(:final filter) => !filter.isEmpty,
      _ => false,
    };
    if (query.isNotEmpty) {
      return StatePanel.empty(
        key: const Key('students.noMatch'),
        title: l10n.studentsNoMatchTitle(query),
        message: l10n.studentsNoMatchMessage,
      );
    }
    if (filtered) {
      return StatePanel.empty(
        key: const Key('students.noFilterMatch'),
        title: l10n.studentsNoFilterMatchTitle,
        message: l10n.studentsNoFilterMatchMessage,
      );
    }
    return StatePanel.empty(title: l10n.studentsEmptyTitle, message: l10n.studentsEmptyMessage);
  }
}

/// The filters, and beside them the menu of what is done to a class or a file of students (Promote a class, Import).
class _FiltersAndMenu extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Expanded(child: _Filters()),
        _OnceRead(
          child: AppMenuButton(
            key: const Key('students.menu'),
            tooltip: l10n.studentsMoreActions,
            items: [
              AppMenuItem(
                itemKey: const Key('students.promoteClass'),
                icon: Icons.trending_up,
                label: l10n.studentsPromoteClass,
                onSelected: () => unawaited(_openPromoteForm(context)),
              ),
              AppMenuItem(
                itemKey: const Key('students.import'),
                icon: Icons.upload_file,
                label: l10n.importFromFile,
                onSelected: () => unawaited(_openImport(context)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The year, class and section pills, which open a sheet of choices each. They wait for the options.
class _Filters extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<StudentFiltersBloc>();
    return BlocBuilder<StudentFiltersBloc, StudentFiltersState>(
      builder: (context, state) {
        if (state is StudentFiltersLoading) return const AppFilterBarSkeleton(pills: 3);
        if (state is! StudentFiltersReady) return const SizedBox.shrink();
        final options = state.options;
        final filter = state.filter;
        String? nameOf(Iterable<({String id, String name})> choices, String? id) =>
            choices.where((choice) => choice.id == id).map((choice) => choice.name).firstOrNull;
        final years = [for (final year in options.years) (id: year.id, name: year.name)];
        final classes = [for (final schoolClass in options.classes) (id: schoolClass.id, name: schoolClass.name)];
        final sections = [for (final section in state.sections) (id: section.id, name: section.name)];
        Future<void> pick(
          String title,
          List<({String id, String name})> choices,
          String? selected,
          StudentFiltersEvent Function(String? id) event,
        ) async {
          final chosen = await showStudentFilterSheet(context, title: title, options: choices, selected: selected);
          if (chosen != null) bloc.add(event(chosen.id));
        }

        VoidCallback opens(
          String title,
          List<({String id, String name})> choices,
          String? selected,
          StudentFiltersEvent Function(String? id) event,
        ) =>
            () => unawaited(pick(title, choices, selected, event));

        return AppFilterBar(
          clearLabel: l10n.studentsFiltersClear,
          pillHint: l10n.studentsFilterHint,
          onClear: () => bloc.add(const StudentFiltersCleared()),
          filters: [
            AppFilter(
              label: l10n.studentsFilterYear,
              value: nameOf(years, filter.academicYearId),
              onTap: opens(l10n.studentsFilterYear, years, filter.academicYearId, StudentFiltersYearChosen.new),
            ),
            AppFilter(
              label: l10n.studentsFilterClass,
              value: nameOf(classes, filter.classId),
              onTap: opens(l10n.studentsFilterClass, classes, filter.classId, StudentFiltersClassChosen.new),
            ),
            AppFilter(
              label: l10n.studentsFilterSection,
              value: nameOf(sections, filter.sectionId),
              onTap: opens(l10n.studentsFilterSection, sections, filter.sectionId, StudentFiltersSectionChosen.new),
            ),
          ],
        );
      },
    );
  }
}

/// One student: their photo, name, where they sit, their roll number and Admission ID, and a Blocked badge; a tap opens
/// the profile.
class _StudentRow extends StatelessWidget {
  const new({required this.entry});

  final StudentListEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final summary = entry.summary;
    final detail = [
      ?entry.placeName,
      l10n.studentsRoll(summary.placement.rollNumber),
      if (summary.admissionNo case final id?) l10n.studentsAdmissionId(id),
    ].join(' · ');
    return PersonListTile(
      key: ValueKey('students.${summary.id}'),
      name: summary.fullName,
      photoFileId: summary.photoFileId,
      subtitle: detail,
      trailing: summary.isBlocked ? StatusChip(label: l10n.studentsBlocked, tone: StatusTone.error) : null,
      trailingMinWidth: summary.isBlocked ? StatusChip.widthOf(context, l10n.studentsBlocked) : null,
      onTap: () => unawaited(_openProfile(context, summary.id)),
      inset: PersonListTile.cardInset,
    );
  }
}
