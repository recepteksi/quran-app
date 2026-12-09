import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/presentation/quran_app.dart';
import 'package:quran_sync/quran_sync.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/screens.dart';
import '../../../../helpers/test_app.dart';

/// The picker page on the screens the app is made for: the car's head
/// unit first (Size(1024, 600)), phones, a tablet and a desktop window. Any
/// overflow fails the test. The list opens at the surah being read.
void main() {
  for (final MapEntry<String, Size> screen in screens.entries) {
    testWidgets('picker: ${screen.key}', (WidgetTester tester) async {
      tester.view
        ..physicalSize = screen.value
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final FakeVoiceFiles files = FakeVoiceFiles();
      final TestApp app = (await tester.runAsync(
        () => TestApp.open(
          saved: <String, Object>{
            'lang': 'tr',
            'reciter': 'bicer',
            'passage': -1,
            'surah': 36,
          },
          files: files,
        ),
      ))!;
      final ReaderCubit cubit = app.cubit();
      await tester.runAsync(cubit.start);
      await tester.pumpWidget(
        BlocProvider<ReaderCubit>.value(value: cubit, child: const QuranApp()),
      );
      await tester.pump();

      await tester.tap(find.byIcon(Icons.menu_book_outlined));
      await tester.pumpAndSettle();
      final ReaderReadyState s = cubit.state as ReaderReadyState;
      expect(
        find.text('${s.selectedSurah}. ${s.surahNames[s.selectedSurah - 1]}'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('Okunacak bölümler'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.scrollUntilVisible(
        find.text('Haşr 18-24'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Haşr 18-24'));
      await tester.pumpAndSettle();
      expect(find.text('Haşr 18-24'), findsOneWidget);
      expect(app.player.queue.first, const AyahRange(59, 18, 24));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(cubit.close);
    });
  }
}
