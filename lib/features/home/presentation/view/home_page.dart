import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/storage/institution_choice_store.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_fab.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/glass_bar.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/blocks/presentation/view/blocked_access_notice.dart';
import 'package:bravynix_school_erp/features/blocks/presentation/view/society_blocks_section.dart';
import 'package:bravynix_school_erp/features/children/presentation/bloc/active_child_bloc.dart';
import 'package:bravynix_school_erp/features/children/presentation/view/child_panel.dart';
import 'package:bravynix_school_erp/features/home/domain/home_overview.dart';
import 'package:bravynix_school_erp/features/home/domain/home_repository.dart';
import 'package:bravynix_school_erp/features/home/presentation/bloc/home_bloc.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_banners.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_events_card.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_header.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_quick_access.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_role_cards.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_section.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institutions_repository.dart';
import 'package:bravynix_school_erp/features/institutions/presentation/bloc/institution_scope_bloc.dart';
import 'package:bravynix_school_erp/features/institutions/presentation/view/institution_scope.dart';
import 'package:bravynix_school_erp/features/notifications/presentation/view/notification_bell_button.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The home for every role (PRD 6.1): the greeting, the ads, the cards of the role for the Institution or child chosen,
/// the next events and Quick Access. The cards come in one call (HOME-01); Quick Access never waits for it.
class HomePage extends StatelessWidget {
  const new({this.clock = DateTime.now, super.key});

  /// What "now" is, for the greeting.
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<SessionBloc>().state;
    final active = state is SessionAuthenticated ? state.session.activeContext : null;
    final name = state is SessionAuthenticated ? state.session.person.greetingName : '';
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: switch (active?.role) {
        // The Institution chosen is read above the frame, as the bar carries its switcher.
        RoleCode.societyOwner || RoleCode.institutionAdmin => BlocProvider(
          create: (_) =>
              InstitutionScopeBloc(getIt<InstitutionsRepository>(), getIt<InstitutionChoiceStore>())
                ..add(const InstitutionScopeStarted()),
          child: _HomeFrame(
            name: name,
            bar: const _InstitutionChip(),
            child: _InstitutionHome(clock: clock),
          ),
        ),
        RoleCode.teacherStaff => _HomeFrame(
          name: name,
          child: HomeBody(
            clock: clock,
            scope: active?.homeInstitutionId == null ? null : InstitutionHome(active!.homeInstitutionId!),
          ),
        ),
        RoleCode.studentParent => _HomeFrame(
          name: name,
          child: _ChildHome(clock: clock),
        ),
        _ => _HomeFrame(
          name: name,
          child: HomeBody(clock: clock),
        ),
      },
      // Chat Buddy is for a student's parent, about a child whose data is open (PRD 7.15).
      floatingActionButton: active?.role == RoleCode.studentParent && _chatOpen(context)
          // Above the navigation that floats over the tab.
          ? Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
              child: AppFab(
                key: const Key('home.chat'),
                icon: Icons.chat_bubble_outline,
                label: l10n.aiChatOpen,
                onPressed: () => context.push(AppRoutes.aiChat),
              ),
            )
          : null,
    );
  }
}

/// The home's page: what scrolls, and the bar that floats over the top of it. The bar is clear while the greeting shows,
/// with only the bell on the page; once the greeting has scrolled away it turns to frosted glass and carries the name.
/// It lives here, not in the layout of one Institution or child, so switching them does not read the unread count again.
class _HomeFrame extends StatefulWidget {
  const new({required this.name, required this.child, this.bar});

  final String name;
  final Widget child;

  /// What stands in the bar's place of the name, always, as an Owner's Institution switcher does.
  final Widget? bar;

  @override
  State<_HomeFrame> createState() => _HomeFrameState();
}

class _HomeFrameState extends State<_HomeFrame> {
  /// How far the page has scrolled when the greeting's name is about to go under the bar.
  static const _collapseAt = 40.0;

  bool _collapsed = false;

  final GlobalKey _barKey = GlobalKey();

  /// The bar's height as drawn, from the top of the screen: more than the least when text is large, which the list
  /// under it must clear. Null until the first frame has been laid out.
  double? _barHeight;

  void _measureBar() {
    final height = _barKey.currentContext?.size?.height;
    if (height != null && height != _barHeight) setState(() => _barHeight = height);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _measureBar();
    });
  }

  bool _scrolled(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) return false;
    final collapsed = notification.metrics.pixels > _collapseAt;
    if (collapsed != _collapsed) setState(() => _collapsed = collapsed);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: _BarInset(
            height: _barHeight ?? MediaQuery.paddingOf(context).top + AppTopBar.height,
            child: NotificationListener<ScrollNotification>(onNotification: _scrolled, child: widget.child),
          ),
        ),
        PositionedDirectional(
          top: 0,
          start: 0,
          end: 0,
          child: NotificationListener<SizeChangedLayoutNotification>(
            onNotification: (_) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _measureBar();
              });
              return true;
            },
            child: SizeChangedLayoutNotifier(
              key: _barKey,
              child: GlassBar(
                frosted: _collapsed,
                child: Row(
                  children: [
                    Expanded(
                      child: widget.bar != null
                          ? Align(alignment: AlignmentDirectional.centerStart, child: widget.bar)
                          : _collapsed
                          ? Semantics(
                              container: true,
                              header: true,
                              child: Text(
                                widget.name,
                                key: const Key('home.collapsedName'),
                                style: Theme.of(context).textTheme.titleMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    const NotificationBellButton(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// How far down the bar over the page reaches, so the list under it starts below it.
class _BarInset extends InheritedWidget {
  const new({required this.height, required super.child});

  final double height;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BarInset>()?.height ??
      MediaQuery.paddingOf(context).top + AppTopBar.height;

  @override
  bool updateShouldNotify(_BarInset old) => old.height != height;
}

/// The Institution switcher in the home's bar: a pill with the school's logo and name. Its place shimmers while the
/// Institutions are read.
class _InstitutionChip extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => BlocBuilder<InstitutionScopeBloc, InstitutionScopeState>(
    builder: (context, state) => switch (state) {
      InstitutionScopeReady(:final institutions, :final selected) => InstitutionSwitcher(
        institutions: institutions,
        selected: selected,
        chip: true,
      ),
      // It says nothing of its own: the cards' placeholders say that the home is loading.
      InstitutionScopeLoading() => const Align(
        alignment: AlignmentDirectional.centerStart,
        child: ExcludeSemantics(
          child: SkeletonBox(width: 180, height: AppSpacing.minTouchTarget, radius: AppRadius.full),
        ),
      ),
      _ => const SizedBox.shrink(),
    },
  );
}

/// The child chosen may be talked about: their data is not blocked and they have not left owing fees only.
bool _chatOpen(BuildContext context) => switch (context.watch<ActiveChildBloc>().state) {
  ActiveChildReady(:final selected) => !selected.isBlocked && !selected.feesOnly,
  _ => false,
};

/// An Owner's or an Admin's home: the cards of the Institution chosen (the switcher is in the bar). Quick Access is there
/// even when the Institutions could not be read, or the Society has none yet and the Owner is about to add the first.
class _InstitutionHome extends StatelessWidget {
  const new({required this.clock});

  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<InstitutionScopeBloc, InstitutionScopeState>(
      builder: (context, state) => switch (state) {
        InstitutionScopeReady(:final selected) => HomeBody(
          // A new key per Institution reads its cards from the start.
          key: ValueKey('home.${selected.id}'),
          clock: clock,
          scope: InstitutionHome(selected.id),
        ),
        InstitutionScopeFailed(:final failure) => HomeBody(
          clock: clock,
          lead: [
            InlineMessage.error(
              apiErrorText(l10n, failure, notFound: l10n.errorInstitutionNotFound),
              key: const Key('home.institutionsFailed'),
              actionLabel: l10n.retry,
              onAction: () => context.read<InstitutionScopeBloc>().add(const InstitutionScopeStarted()),
            ),
          ],
        ),
        InstitutionScopeLoading() => HomeBody(clock: clock, reading: true),
        InstitutionScopeEmpty() => HomeBody(clock: clock),
      },
    );
  }
}

/// A parent's home: the child panel, and the cards of the child chosen, unless their data is closed.
class _ChildHome extends StatelessWidget {
  const new({required this.clock});

  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    final selected = switch (context.watch<ActiveChildBloc>().state) {
      ActiveChildReady(:final selected) => selected,
      _ => null,
    };
    // A child who has left and still owes shows the Fees tab only, and a blocked child has no cards to read.
    final feesOnly = selected?.feesOnly ?? false;
    final readable = selected != null && !selected.isBlocked && !feesOnly;
    return HomeBody(
      key: ValueKey('home.child.${selected?.studentId}'),
      clock: clock,
      scope: readable ? ChildHome(selected.studentId) : null,
      lead: const [ChildPanel()],
      feesOnly: feesOnly,
    );
  }
}

/// The home of one scope: its cards are read in one call, and again when the person comes back from a screen they
/// opened here, or pulls the page down. Without a [scope] there are no cards and the rest of the home shows.
class HomeBody extends StatelessWidget {
  const new({
    required this.clock,
    this.scope,
    this.reading = false,
    this.lead = const [],
    this.feesOnly = false,
    super.key,
  });

  final DateTime Function() clock;
  final HomeScope? scope;

  /// The Institutions are still being read, so there is no scope yet: the cards' placeholders show.
  final bool reading;

  /// What goes under the greeting: the Institution or child switcher, and its notices.
  final List<Widget> lead;
  final bool feesOnly;

  @override
  Widget build(BuildContext context) {
    final scope = this.scope;
    if (scope == null) {
      return HomeLayout(
        clock: clock,
        lead: lead,
        feesOnly: feesOnly,
        state: reading ? const HomeLoading() : null,
        open: (location) async {
          await context.push<Object?>(location);
        },
      );
    }
    return BlocProvider(
      key: ValueKey(scope),
      create: (_) => HomeBloc(getIt<HomeRepository>(), scope)..add(const HomeStarted()),
      child: Builder(
        builder: (context) {
          final bloc = context.read<HomeBloc>();
          return BlocBuilder<HomeBloc, HomeState>(
            builder: (context, state) => HomeLayout(
              clock: clock,
              lead: lead,
              feesOnly: feesOnly,
              state: state,
              isChild: scope is ChildHome,
              open: (location) async {
                await context.push<Object?>(location);
                bloc.add(const HomeRefreshed());
              },
              onRetry: () => bloc.add(const HomeStarted()),
              onRefresh: () async {
                bloc.add(const HomeRefreshed());
                await bloc.stream.firstWhere((state) => state is! HomeReady || !state.refreshing);
              },
            ),
          );
        },
      ),
    );
  }
}

/// Draws the home from what has been read so far.
class HomeLayout extends StatelessWidget {
  const new({
    required this.clock,
    required this.lead,
    required this.feesOnly,
    required this.open,
    this.state,
    this.isChild = false,
    this.onRetry,
    this.onRefresh,
    super.key,
  });

  final DateTime Function() clock;
  final List<Widget> lead;
  final bool feesOnly;
  final HomeOpen open;

  /// Null when this home has no cards to read.
  final HomeState? state;
  final bool isChild;
  final VoidCallback? onRetry;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = context.watch<SessionBloc>().state;
    final person = session is SessionAuthenticated ? session.session.person : null;
    final active = session is SessionAuthenticated ? session.session.activeContext : null;
    final overview = switch (state) {
      HomeReady(:final overview) => overview,
      _ => null,
    };
    final refreshFailed = switch (state) {
      HomeReady(:final refreshFailure) => refreshFailure != null,
      _ => false,
    };
    final banners = overview?.banners;
    final events = overview?.upcomingEvents;
    const gap = SizedBox(height: AppSpacing.md);
    final childName = isChild
        ? switch (context.watch<ActiveChildBloc>().state) {
            ActiveChildReady(:final selected) => selected.firstName,
            _ => null,
          }
        : null;
    final list = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenMargin,
        // Below the bar that floats over the top of the page.
        _BarInset.of(context),
        AppSpacing.screenMargin,
        // Clear of the navigation that floats over the tab; a child's home also has the chat button over its last card.
        MediaQuery.paddingOf(context).bottom +
            (isChild && !feesOnly ? AppFab.listClearance(context, l10n.aiChatOpen) : AppSpacing.screenMargin),
      ),
      children: [
        HomeHeader(
          name: overview?.greeting?.firstName ?? person?.greetingName ?? '',
          now: clock(),
          date: overview?.greeting?.date,
          roleName: overview?.greeting?.roleName,
          roleDetail: switch (overview?.classAttendance) {
            final lead? when active?.role == RoleCode.teacherStaff => l10n.homeClassTeacher(
              '${lead.className} ${lead.sectionName}',
            ),
            _ => null,
          },
          logoUrl: overview?.greeting?.logoUrl,
        ),
        gap,
        for (final widget in lead) ...[widget, const SizedBox(height: AppSpacing.sm)],
        if (active != null) ...[
          BlockedAccessNotice(active: active),
          if (active.role == RoleCode.societyOwner)
            SocietyBlocksSection(
              // One bloc per Society, so switching Society reads that Society's blocks again.
              key: ValueKey('home.blocks.${active.societyId}'),
              societyName: active.societyName ?? '',
            ),
          const SizedBox(height: AppSpacing.sm),
        ],
        switch (state) {
          HomeLoading() => _HomeSkeleton(label: l10n.loading),
          HomeFailed(:final failure) => InlineMessage.error(
            apiErrorText(
              l10n,
              failure,
              notFound: isChild ? l10n.homeChildNotFound : l10n.errorInstitutionNotFound,
            ),
            key: const Key('home.failed'),
            actionLabel: l10n.retry,
            onAction: onRetry,
          ),
          _ when overview != null && overview.failedCards.isNotEmpty => InlineMessage.warning(
            l10n.homeSomeMissing,
            key: const Key('home.missing'),
            actionLabel: l10n.retry,
            onAction: onRetry == null ? null : () => onRefresh?.call(),
          ),
          _ when refreshFailed => InlineMessage.warning(l10n.homeRefreshFailed, key: const Key('home.refreshFailed')),
          _ => const SizedBox.shrink(),
        },
        if (banners != null && banners.isNotEmpty) ...[HomeBanners(banners: banners), gap],
        if (overview != null && active != null)
          HomeRoleCards(
            role: active.role,
            overview: overview,
            clock: clock,
            open: open,
            childName: childName,
          ),
        if (events != null) ...[HomeEventsCard(events: events, open: open), gap],
        HomeQuickAccess(active: active, feesOnly: feesOnly, open: open),
      ],
    );
    final refresh = onRefresh;
    return refresh == null
        ? list
        : RefreshIndicator(
            // The spinner comes out under the bar that floats over the top of the page.
            edgeOffset: _BarInset.of(context),
            onRefresh: refresh,
            child: list,
          );
  }
}

/// Placeholders for the cards while they are read. [SkeletonCards] scrolls on its own, which the home already does.
class _HomeSkeleton extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      liveRegion: true,
      child: const ExcludeSemantics(
        child: Column(
          children: [
            SkeletonBox(height: 120, radius: AppRadius.card),
            SizedBox(height: AppSpacing.sm),
            SkeletonBox(height: 88, radius: AppRadius.card),
            SizedBox(height: AppSpacing.sm),
            SkeletonBox(height: 88, radius: AppRadius.card),
            SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}
