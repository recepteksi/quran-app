import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The safety net for what no `guard` expected (a bug): Flutter's errors,
/// uncaught async errors and Cubit errors are logged with their stack, and
/// the app keeps running. Expected failures never get here; they are values
/// (`Either`) from the repositories and services.
void installErrorHooks() {
  const String name = 'quran_app';
  FlutterError.onError = (FlutterErrorDetails d) {
    FlutterError.presentError(d);
    developer.log(
      '${d.exception}',
      name: name,
      error: d.exception,
      stackTrace: d.stack,
    );
  };
  PlatformDispatcher.instance.onError = (Object e, StackTrace s) {
    developer.log('$e', name: name, error: e, stackTrace: s);
    return true;
  };
  Bloc.observer = const AppBlocObserver();
}

/// Logs a Cubit's uncaught error with its stack.
final class AppBlocObserver extends BlocObserver {
  const AppBlocObserver();

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    developer.log(
      '${bloc.runtimeType}: $error',
      name: 'quran_app',
      error: error,
      stackTrace: stackTrace,
    );
    super.onError(bloc, error, stackTrace);
  }
}
