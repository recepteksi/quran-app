import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/presentation/quran_app.dart';
import 'package:quran_app/presentation/reader/pages/reader/modal_bottom_sheet/listening_sheet.dart';
import 'package:quran_sync/quran_sync.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/reader_menu.dart';
import '../../../../helpers/real_fonts.dart';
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

      // One bar only: what is read and by whom are in the menu.
      expect(find.text('İsmail Biçer'), findsNothing);
      expect(find.byIcon(Icons.play_arrow), findsOneWidget);
      await tester.tap(find.byIcon(Icons.play_arrow));
      await tester.pump();
      expect(app.player.startedPaused, isFalse);
      await openReaderMenu(tester);
      expect(find.text('İsmail Biçer'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.record_voice_over_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Tayyar Altıkulaç'), findsOneWidget);
      await tester.tap(find.text('Tayyar Altıkulaç'));
      await tester.pumpAndSettle();

      // The listening sheet: speed and the repeater, reachable on every window.
      await tester.tap(find.byTooltip('Dinleme'));
      await tester.pumpAndSettle();
      // Every speed is read whole: no "0…" or "1…" on a phone (2026-12-18).
      for (final String speed in <String>[
        '0,5×',
        '0,75×',
        '1×',
        '1,25×',
        '1,5×',
        '2×',
      ]) {
        final RenderParagraph label = tester.renderObject(
          find.descendant(of: inSheet(speed), matching: find.byType(RichText)),
        );
        expect(label.didExceedMaxLines, isFalse, reason: '$speed is cut');
      }
      await tester.ensureVisible(inSheet('1,5×'));
      await tester.pumpAndSettle();
      await tester.tap(inSheet('1,5×'));
      await tester.pumpAndSettle();
      expect(app.player.speed.value, 1.5);
      await tester.ensureVisible(inSheet('Bu ayet'));
      await tester.pumpAndSettle();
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

      // The volume is in the same sheet.
      await tester.tap(find.byTooltip('Dinleme'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(ListeningSheet),
          matching: find.byType(Slider),
        ),
        findsWidgets,
      );
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(cubit.close);
    });
  }

  for (final MapEntry<String, Size> screen in screens.entries) {
    // A user's photo of a car screen (2026-12-16): long meals were not visible.
    testWidgets('a long meal is readable: ${screen.key}', (
      WidgetTester tester,
    ) async {
      tester.view
        ..physicalSize = screen.value
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(loadRealFonts);
      final TestApp app = (await tester.runAsync(
        () => TestApp.open(
          saved: <String, Object>{'lang': 'tr', 'mealScale': 1.5},
          files: FakeVoiceFiles(),
        ),
      ))!;
      final ReaderCubit cubit = app.cubit();
      await tester.runAsync(cubit.start);
      await tester.runAsync(() => app.session.text.ayahs(2));
      await tester.pumpWidget(
        BlocProvider<ReaderCubit>.value(value: cubit, child: const QuranApp()),
      );
      app.player.position.value = const ReadingPosition(2, 282, word: 1);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      await tester.pump();

      final Finder meal = find.textContaining('Ey iman edenler!');
      expect(meal, findsOneWidget);
      expect(
        tester.widget<Text>(meal).style!.fontSize,
        greaterThanOrEqualTo(16),
      );
      // Where the reading is stands below the text, with the page of the ayah.
      final Finder place = find.textContaining(
        RegExp(r'Bakara · 282 +\(\d/\d+\)'),
        findRichText: true,
      );
      expect(
        tester.getCenter(place.first).dy,
        greaterThan(tester.getBottomLeft(meal).dy),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(cubit.close);
    });
  }
}
