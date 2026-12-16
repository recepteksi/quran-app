import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/core/constants/app_version.dart';
import 'package:quran_app/domain/settings/enums/reader_background_enum.dart';
import 'package:quran_app/domain/settings/enums/reader_colors_enum.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/quran_app.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/reader_menu.dart';
import '../../../../helpers/screens.dart';
import '../../../../helpers/test_app.dart';

/// The settings page on the screens the app is made for: the car's head
/// unit first (Size(1024, 600)), phones, a tablet and a desktop window. Any
/// overflow fails the test.
/// The slider under the size called [title].
Finder _slider(String title) => find.descendant(
  of: find.ancestor(of: find.text(title), matching: find.byType(Column)).first,
  matching: find.byType(Slider),
);

void main() {
  for (final MapEntry<String, Size> screen in screens.entries) {
    testWidgets('settings: ${screen.key}', (WidgetTester tester) async {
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

      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Türkçe'), findsOneWidget);
      await tester.tap(find.text('Zümrüt'));
      await tester.pumpAndSettle();
      expect(app.settings.read().colors, ReaderColorsEnum.emerald);
      expect(
        AppPalette.accent,
        AppPalette.themes[ReaderColorsEnum.emerald]!.$1,
      );
      await tester.scrollUntilVisible(
        find.text('Gece'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Gece'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gece'));
      await tester.pumpAndSettle();
      expect(app.settings.read().background, ReaderBackgroundEnum.night);
      await tester.scrollUntilVisible(
        find.text('Mihrap'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Mihrap'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mihrap'));
      await tester.pumpAndSettle();
      expect(app.settings.read().background, ReaderBackgroundEnum.mihrab);
      // Sizes: the Arabic alone grows (the meal keeps its size), saved.
      await tester.scrollUntilVisible(
        find.text('Arapça yazı boyutu'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      final Finder arabicSlider = _slider('Arapça yazı boyutu');
      await tester.ensureVisible(arabicSlider);
      await tester.pumpAndSettle();
      await tester.drag(arabicSlider, const Offset(400, 0));
      await tester.pumpAndSettle();
      expect(app.settings.read().arabicScale, 2);
      expect(app.settings.read().mealScale, 1);
      // The meal has its own size too (a user's wish, 2026-12-16).
      final Finder mealSlider = _slider('Meal yazı boyutu');
      await tester.ensureVisible(mealSlider);
      await tester.pumpAndSettle();
      await tester.drag(mealSlider, const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(app.settings.read().mealScale, 0.8);
      expect(app.settings.read().arabicScale, 2);
      await tester.scrollUntilVisible(
        find.text('Kelime takibi'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Meali göster'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Meali göster'));
      await tester.ensureVisible(find.text('Kelime takibi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kelime takibi'));
      await tester.pumpAndSettle();
      expect(app.settings.read().showMeal, isFalse);
      expect(app.settings.read().followWords, isFalse);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Version $appVersion'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Version $appVersion'), findsOneWidget);
      AppPalette.apply(ReaderColorsEnum.navyGold);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(cubit.close);
    });
  }

  // Android in a car: "open when the car starts" is off until the user turns
  // it on; without "display over other apps" a line and a button ask for it.
  testWidgets('settings: open when the car starts', (
    WidgetTester tester,
  ) async {
    tester.view
      ..physicalSize = screens.values.first
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final FakeAutoStart autoStart = FakeAutoStart();
    final TestApp app = (await tester.runAsync(
      () => TestApp.open(
        saved: <String, Object>{'lang': 'tr'},
        autoStart: autoStart,
      ),
    ))!;
    final ReaderCubit cubit = app.cubit();
    await tester.runAsync(cubit.start);
    await tester.pumpWidget(
      BlocProvider<ReaderCubit>.value(value: cubit, child: const QuranApp()),
    );
    await tester.pump();
    await openReaderMenu(tester);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    final Finder toggle = find.widgetWithText(
      SwitchListTile,
      'Araç çalışınca aç',
    );
    await tester.scrollUntilVisible(
      toggle,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
    expect(find.text('İzin ver'), findsNothing);

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(autoStart.enabled, isTrue);
    expect(autoStart.notice, "Araç çalışınca Kur'an-ı Kerim'i açar");
    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
    await tester.ensureVisible(find.text('İzin ver'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('İzin ver'));
    await tester.pumpAndSettle();
    expect(autoStart.permissionRequests, 1);

    // Back from Android's page with the permission on: the warning goes.
    autoStart.granted = true;
    await tester.runAsync(cubit.refreshAutoStart);
    await tester.pumpAndSettle();
    expect(find.text('İzin ver'), findsNothing);

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(autoStart.enabled, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(cubit.close);
  });

  testWidgets('settings: no car section off Android', (
    WidgetTester tester,
  ) async {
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
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(find.text('Araç çalışınca aç'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(cubit.close);
  });

  // The meal: quran.com's list in a sheet (fetched once, here from the fake
  // quran.com); the choice is saved with its name, the tile shows it.
  testWidgets('settings: choose a translation', (WidgetTester tester) async {
    tester.view
      ..physicalSize = screens.values.first
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final TestApp app = (await tester.runAsync(
      () => TestApp.open(saved: <String, Object>{'lang': 'tr'}),
    ))!;
    final ReaderCubit cubit = app.cubit();
    await tester.runAsync(cubit.start);
    await tester.runAsync(cubit.loadTranslations);
    await tester.pumpWidget(
      BlocProvider<ReaderCubit>.value(value: cubit, child: const QuranApp()),
    );
    await tester.pump();
    await openReaderMenu(tester);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Meal'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(
      find.text("Diyanet İşleri · Kur'an Yolu Meali (uygulamayla gelen)"),
      findsOneWidget,
    );
    await tester.tap(find.text('Meal'));
    await tester.pumpAndSettle();
    // Turkish app: only Turkish meals, no English one.
    expect(find.text('Dr. Mustafa Khattab, The Clear Quran'), findsNothing);
    await tester.tap(find.text('Elmalılı Hamdi Yazır'));
    await tester.pumpAndSettle();
    expect(app.settings.read().translation, 52);
    expect(app.settings.read().translationName, 'Elmalılı Hamdi Yazır');
    expect(find.text('Elmalılı Hamdi Yazır'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(cubit.close);
  });
}
