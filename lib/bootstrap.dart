import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/app/app.dart';
import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/bloc/app_bloc_observer.dart';
import 'package:bravynix_school_erp/features/push/data/firebase_push_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Starts the app with the config compiled in by `--dart-define-from-file`.
/// Crash reporting (Sentry, system design 17) plugs in here.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();

  FlutterError.onError = (details) {
    log(details.exceptionAsString(), name: 'flutter', stackTrace: details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    log('Uncaught', name: 'app', error: error, stackTrace: stack);
    return true;
  };
  Bloc.observer = const AppBlocObserver(verbose: kDebugMode);

  await configureDependencies(config, push: await FirebasePushMessaging.start());
  runApp(const App());
}
