import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_router.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/app/router/push_screens.dart';
import 'package:bravynix_school_erp/core/l10n/app_language.dart';
import 'package:bravynix_school_erp/core/network/api_events.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/photos/photo_links.dart';
import 'package:bravynix_school_erp/core/storage/accent_choice_store.dart';
import 'package:bravynix_school_erp/core/storage/child_choice_store.dart';
import 'package:bravynix_school_erp/core/storage/language_choice_store.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_repository.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/children/presentation/bloc/active_child_bloc.dart';
import 'package:bravynix_school_erp/features/language/domain/language_repository.dart';
import 'package:bravynix_school_erp/features/language/presentation/bloc/language_bloc.dart';
import 'package:bravynix_school_erp/features/push/domain/push_messaging.dart';
import 'package:bravynix_school_erp/features/push/domain/push_registrar.dart';
import 'package:bravynix_school_erp/features/theme/presentation/bloc/accent_bloc.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

String _accountLanguage(SessionState state) => (state as SessionAuthenticated).session.person.preferredLanguage;

/// The children a parent guards in the role they are acting in; none for any other role or when signed out.
List<LinkedChild> _childrenOf(SessionState state) =>
    state is SessionAuthenticated ? state.session.activeContext?.children ?? const [] : const [];

/// Whether the children changed between two states, compared by value: a session read again builds new lists that are
/// equal, and the child chosen must not be reconsidered for them.
@visibleForTesting
bool childrenChanged(SessionState previous, SessionState current) =>
    !listEquals(_childrenOf(previous), _childrenOf(current));

class App extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<PhotoLinks>.value(
      // Above every screen: each avatar and logo asks it for the address of its picture.
      value: getIt<PhotoLinks>(),
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => SessionBloc(getIt<AuthRepository>())..add(const SessionStarted())),
          // Above the router, so every screen a parent opens reads the same child.
          BlocProvider(create: (_) => ActiveChildBloc(getIt<ChildChoiceStore>())),
          // Above the router too: the accent colour is the theme of every screen, signed in or not.
          BlocProvider(create: (_) => AccentBloc(getIt<AccentChoiceStore>())..add(const AccentStarted())),
          // And the language: the sign-in screen offers it, and Profile once signed in.
          BlocProvider(
            create: (_) =>
                LanguageBloc(getIt<AppLanguage>(), getIt<LanguageChoiceStore>(), getIt<LanguageRepository>())
                  ..add(const LanguageStarted()),
          ),
        ],
        child: const AppView(),
      ),
    );
  }
}

class AppView extends StatefulWidget {
  const new({super.key});

  @override
  State<AppView> createState() => _AppViewState();
}

class _AppViewState extends State<AppView> {
  late final SessionBloc _session = context.read<SessionBloc>();
  final AppLanguage _language = getIt<AppLanguage>();
  late final SessionChanges _sessionChanges = SessionChanges(_session.stream);
  late final GoRouter _router = createRouter(_session, changes: _sessionChanges);
  late final StreamSubscription<ApiFailure> _updates;
  late final StreamSubscription<String> _pushTokens;
  late final StreamSubscription<String> _pushTaps;

  /// The route of an alert tapped before the person was signed in and working as a role (the app was started by it):
  /// opened once they are.
  String? _pendingRoute;

  @override
  void initState() {
    super.initState();
    _updates = getIt<ApiEvents>().updateRequired.listen((failure) {
      final url = failure.details['storeUrl'];
      _router.go(AppRoutes.updateRequired, extra: url is String ? url : null);
    });
    _pushTokens = getIt<PushMessaging>().tokenRefreshes.listen((_) => _registerForAlerts());
    // Alerts are pushed in the language the phone registered with.
    _language.addListener(_registerForAlerts);
    _pushTaps = getIt<PushMessaging>().screenTaps.listen(_openScreen);
    unawaited(getIt<PushMessaging>().launchScreen().then((screen) => screen == null ? null : _openScreen(screen)));
  }

  void _registerForAlerts() {
    if (_session.state is SessionAuthenticated) unawaited(getIt<PushRegistrar>().register());
  }

  void _openScreen(String screen) {
    final route = routeOfPushScreen(screen);
    if (route == null) return;
    if (_session.state.activeRole != null) {
      _push(route);
    } else {
      _pendingRoute = route;
    }
  }

  /// After the frame, so the router has settled on the signed-in screen the alert opens above.
  void _push(String route) {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) unawaited(_router.push<void>(route));
      })
      ..scheduleFrame();
  }

  void _openPending() {
    final route = _pendingRoute;
    if (route == null) return;
    _pendingRoute = null;
    _push(route);
  }

  @override
  void dispose() {
    unawaited(_updates.cancel());
    unawaited(_pushTokens.cancel());
    unawaited(_pushTaps.cancel());
    _language.removeListener(_registerForAlerts);
    _router.dispose();
    _sessionChanges.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // The app follows the account's language once signed in (PRD 11.3), and a fresh sign-in may give the account
        // the language the person signed in with.
        BlocListener<SessionBloc, SessionState>(
          listenWhen: (previous, current) => previous is SessionUnauthenticated && current is SessionAuthenticated,
          listener: (context, state) => context.read<LanguageBloc>().add(LanguageSignedIn(_accountLanguage(state))),
        ),
        BlocListener<SessionBloc, SessionState>(
          listenWhen: (previous, current) =>
              previous is! SessionUnauthenticated &&
              previous is! SessionAuthenticated &&
              current is SessionAuthenticated,
          listener: (context, state) => context.read<LanguageBloc>().add(LanguageRestored(_accountLanguage(state))),
        ),
        BlocListener<SessionBloc, SessionState>(
          listenWhen: (previous, current) => current is SessionAuthenticated,
          // Alerts need this install's push token on the server, before a role is chosen too (ME-04).
          listener: (context, state) => _registerForAlerts(),
        ),
        BlocListener<SessionBloc, SessionState>(
          // Only with a role at work: before one is chosen every route leads back to the role chooser.
          listenWhen: (previous, current) => current.activeRole != null,
          listener: (context, state) => _openPending(),
        ),
        BlocListener<SessionBloc, SessionState>(
          // Which pictures a person may open depends on the role at work: signing out or changing role starts afresh.
          listenWhen: (previous, current) => previous.activeRole != current.activeRole,
          listener: (context, state) => context.read<PhotoLinks>().clear(),
        ),
        BlocListener<SessionBloc, SessionState>(
          listenWhen: childrenChanged,
          listener: (context, state) =>
              context.read<ActiveChildBloc>().add(ActiveChildChildrenChanged(_childrenOf(state))),
        ),
      ],
      child: ValueListenableBuilder<String>(
        valueListenable: _language,
        builder: (context, language, _) => MaterialApp.router(
          onGenerateTitle: (context) => AppLocalizations.of(context).appName,
          theme: AppTheme.light(accent: context.watch<AccentBloc>().state.accent),
          routerConfig: _router,
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          debugShowCheckedModeBanner: false,
          builder: (context, child) => SnackbarEscape(child: child!),
        ),
      ),
    );
  }
}
