import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/presentation/quran_app.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/reader_menu.dart';
import '../../../../helpers/screens.dart';
import '../../../../helpers/test_app.dart';

/// The voices page on the screens the app is made for: the car's head
/// unit first (Size(1024, 600)), phones, a tablet and a desktop window. Any
/// overflow fails the test.
void main() {
  for (final MapEntry<String, Size> screen in screens.entries) {
    testWidgets('voices: ${screen.key}', (WidgetTester tester) async {
      tester.view
        ..physicalSize = screen.value
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final FakeVoiceFiles files = FakeVoiceFiles();
      final TestApp app = (await tester.runAsync(
        () => TestApp.open(
          saved: <String, Object>{'lang': 'tr', 'reciter': 'bicer'},
          files: files,
        ),
      ))!;
      final ReaderCubit cubit = app.cubit();
      await tester.runAsync(cubit.start);
      await tester.pumpWidget(
        BlocProvider<ReaderCubit>.value(value: cubit, child: const QuranApp()),
      );
      await tester.pump();

      await openReaderMenu(tester);

      await tester.tap(find.byIcon(Icons.download_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Sesler'), findsOneWidget);
      expect(find.text('İndir'), findsWidgets);
      await tester.ensureVisible(find.text('İndir').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('İndir').first);
      await tester.pumpAndSettle();
      expect(files.fetched, isNotEmpty);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(cubit.close);
    });
  }
}
