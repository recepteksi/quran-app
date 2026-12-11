import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/presentation/quran_app.dart';
import 'package:quran_app/presentation/reader/pages/reader/modal_bottom_sheet/listening_sheet.dart';
import 'package:quran_sync/quran_sync.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/screens.dart';
import '../../../../helpers/test_app.dart';

/// The reader page on the screens the app is made for: the car's head
/// unit first (Size(1024, 600)), phones, a tablet and a desktop window. Any
/// overflow fails the test.
void main() {
  Finder inSheet(String text) => find.descendant(
    of: find.byType(ListeningSheet),
    matching: find.text(text),
  );

  for (final MapEntry<String, Size> screen in screens.entries) {
    testWidgets('reader: ${screen.key}', (WidgetTester tester) async {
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

      expect(find.text('İsmail Biçer'), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow), findsOneWidget);
      // The top bar names its buttons where there is room; icons alone on
      // a narrow phone.
      expect(
        find.text('İndir'),
        screen.value.width >= 640 ? findsOneWidget : findsNothing,
      );
      await tester.tap(find.byIcon(Icons.play_arrow));
      await tester.pump();
      expect(app.player.startedPaused, isFalse);
      await tester.tap(find.byIcon(Icons.record_voice_over_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Tayyar Altıkulaç'), findsOneWidget);
      await tester.tap(find.text('Tayyar Altıkulaç'));
      await tester.pumpAndSettle();

      // The listening sheet: speed and the repeater, reachable on every window.
      await tester.tap(find.byTooltip('Dinleme'));
      await tester.pumpAndSettle();
      await tester.tap(inSheet('1,5×'));
      await tester.pumpAndSettle();
      expect(app.player.speed.value, 1.5);
      await tester.tap(inSheet('Bu ayet'));
      await tester.pumpAndSettle();
      expect(app.player.repeat.value?.mode, QuranRepeatMode.ayah);
      await tester.scrollUntilVisible(
        inSheet('3 kez'),
        100,
        scrollable: find
            .descendant(
              of: find.byType(ListeningSheet),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(inSheet('3 kez'));
      await tester.pumpAndSettle();
      expect(app.player.repeat.value?.times, 3);
      await tester.scrollUntilVisible(
        inSheet('5 sn'),
        100,
        scrollable: find
            .descendant(
              of: find.byType(ListeningSheet),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(inSheet('5 sn'));
      await tester.pumpAndSettle();
      expect(app.player.repeat.value?.gapMs, 5000);
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(find.byType(ListeningSheet), findsNothing);

      // The speed button on the controls shows the speed; a tap opens every
      // speed to choose from (0.5× to 2×), a choice closes the list.
      final Finder speed = find.descendant(
        of: find.byTooltip('Okuma hızı'),
        matching: find.text('1,5×'),
      );
      expect(speed, findsOneWidget, reason: 'the speed on the controls');
      await tester.tap(speed);
      await tester.pumpAndSettle();
      final Finder menu = find.byType(MenuItemButton);
      expect(menu, findsNWidgets(6), reason: 'six speeds to choose from');
      await tester.tap(find.widgetWithText(MenuItemButton, '2×'));
      await tester.pumpAndSettle();
      expect(app.player.speed.value, 2);
      expect(menu, findsNothing, reason: 'the list closes after a choice');
      await tester.tap(find.text('2×'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(MenuItemButton, '0,5×'));
      await tester.pumpAndSettle();
      expect(app.player.speed.value, 0.5);
      expect(find.text('0,5×'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(cubit.close);
    });
  }
}
