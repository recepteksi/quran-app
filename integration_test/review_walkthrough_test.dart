import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/di/injection.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/presentation/base/ui/widgets/tiles/app_choice_tile.dart';
import 'package:quran_app/presentation/quran_app.dart';
import 'package:quran_sync/quran_sync.dart';

/// Not a test of behaviour: a paced walk through the app's typical flow, run
/// while the screen is recorded for App Review (reply kept in ~/Desktop/AppStore-Quran/).
void main() {
  final IntegrationTestWidgetsFlutterBinding binding =
      IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  Future<void> pause(WidgetTester tester, int seconds) async {
    for (int i = 0; i < seconds * 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(WidgetTester tester, Finder f, {int wait = 3}) async {
    await tester.tap(f.hitTestable().first);
    await pause(tester, wait);
  }

  testWidgets('App Review walkthrough', (WidgetTester tester) async {
    // As lib/main.dart, without its error hooks: the test harness owns those.
    initQuranSync();
    await configureDependencies();
    await tester.pumpWidget(
      BlocProvider<ReaderCubit>(
        create: (_) => getIt<ReaderCubit>()..start(),
        child: const QuranApp(),
      ),
    );
    await pause(tester, 5);

    // Reciters.
    await tap(tester, find.byIcon(Icons.record_voice_over_outlined));
    await tap(tester, find.byType(ListTile).at(1));

    // A passage, played with the word highlight and the translation.
    await tap(tester, find.byIcon(Icons.menu_book_outlined));
    await tap(tester, find.byType(AppChoiceTile), wait: 15); // plays at once
    await tap(tester, find.byIcon(Icons.skip_next), wait: 10);
    await tap(tester, find.byIcon(Icons.skip_previous), wait: 6);
    await tap(tester, find.byIcon(Icons.pause), wait: 2);

    // Offline audio.
    await tap(tester, find.byIcon(Icons.download_outlined), wait: 5);
    await tap(tester, find.byType(BackButton), wait: 2);

    // Settings: language to English and back to the reader.
    await tap(tester, find.byIcon(Icons.settings_outlined));
    await tap(tester, find.text('English'), wait: 4);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await pause(tester, 3);
    await tap(tester, find.byType(BackButton), wait: 2);
    await tap(tester, find.byIcon(Icons.play_arrow), wait: 12);
    await tap(tester, find.byIcon(Icons.pause), wait: 2);
  });
}
