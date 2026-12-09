import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran_app/application/di/app_error_hooks.dart';
import 'package:quran_app/application/di/injection.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/presentation/quran_app.dart';
import 'package:quran_sync/quran_sync.dart';

/// Composition root: error hooks, audio backends, dependencies (the store,
/// the voice folder and the Quran session open here), then the app with its
/// one Cubit.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  installErrorHooks();
  initQuranSync();
  await configureDependencies();
  runApp(
    BlocProvider<ReaderCubit>(
      create: (_) => getIt<ReaderCubit>()..start(),
      child: const QuranApp(),
    ),
  );
}
