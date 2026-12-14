import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/presentation/base/ui/widgets/tiles/app_choice_tile.dart';
import 'package:quran_app/presentation/quran_app.dart';
import 'package:quran_sync/quran_sync.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/reader_menu.dart';
import '../../../../helpers/screens.dart';
import '../../../../helpers/test_app.dart';

/// The picker page on the screens the app is made for: the car's head
/// unit first (Size(1024, 600)), phones, a tablet and a desktop window. Any
/// overflow fails the test. The list opens at the surah being read. The
/// search reads every surah, so it starts from an empty asset cache (an
/// earlier test's fake clock may hold a load that never finishes).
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

      await openReaderMenu(tester);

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
      await openReaderMenu(tester);
      expect(find.text('Haşr 18-24'), findsOneWidget);
      expect(app.player.queue.first, const AyahRange(59, 18, 24));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(cubit.close);
    });
  }

  testWidgets('picker: search and juz on the car screen', (
    WidgetTester tester,
  ) async {
    rootBundle.clear();
    tester.view
      ..physicalSize = screens.values.first
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final TestApp app = (await tester.runAsync(
      () => TestApp.open(saved: <String, Object>{'lang': 'tr'}),
    ))!;
    final ReaderCubit cubit = app.cubit();
    await tester.runAsync(cubit.start);
    await tester.pumpWidget(
      BlocProvider<ReaderCubit>.value(value: cubit, child: const QuranApp()),
    );
    await tester.pump();
    await openReaderMenu(tester);
    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('30. Cüz'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('30. Cüz'));
    await tester.pumpAndSettle();
    expect(app.player.queue[app.player.first], const AyahRange(78, 1, 40));
    expect(app.settings.read().juz, 30);

    await openReaderMenu(tester);
    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await tester.pumpAndSettle();
    expect(
      find.text('30. Cüz'),
      findsOneWidget,
      reason: 'the picker opens at the chosen juz',
    );
    final Iterable<AppChoiceTile> marked = tester
        .widgetList<AppChoiceTile>(find.byType(AppChoiceTile))
        .where((AppChoiceTile c) => c.selected);
    expect(marked.map((AppChoiceTile c) => c.label), <String>['30. Cüz']);
    const String query = "Allah'tır, tektir";
    await tester.scrollUntilVisible(
      find.byType(TextField),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.runAsync(() => cubit.search(query));
    await tester.enterText(find.byType(TextField), query);
    await tester.runAsync(() => cubit.search(query));
    await tester.pump();
    expect(find.text('İhlâs 1'), findsOneWidget);
    await tester.tap(find.text('İhlâs 1'));
    await tester.pumpAndSettle();
    expect(app.player.queue[app.player.first], const AyahRange(112, 1, 4));
    expect(app.settings.read().juz, 0, reason: 'a search result is no juz');

    await openReaderMenu(tester);
    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await tester.pumpAndSettle();
    expect((cubit.state as ReaderReadyState).searchQuery, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(cubit.close);
  });
}
