import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/domain/quran/enums/reading_speed_enum.dart';
import 'package:quran_app/domain/quran/enums/repeat_mode_enum.dart';
import 'package:quran_app/domain/settings/enums/app_language_enum.dart';
import 'package:quran_app/domain/settings/enums/reader_background_enum.dart';
import 'package:quran_app/domain/settings/enums/reader_colors_enum.dart';
import 'package:quran_app/domain/settings/read_models/app_settings_read_model.dart';
import 'package:quran_app/infrastructure/settings/repositories/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SettingsRepository> open(Map<String, Object> saved) async {
  SharedPreferences.setMockInitialValues(saved);
  return SettingsRepository(await SharedPreferences.getInstance());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'defaults: first reader, whole Quran from Fâtiha, full volume',
    () async {
      final AppSettingsReadModel s = (await open(<String, Object>{})).read();
      expect(s.reciter, isNull);
      expect(s.whole, isTrue);
      expect((s.surah, s.ayah, s.volume), (1, 1, 1.0));
      expect(s.speed, ReadingSpeedEnum.normal);
    },
  );

  test('what is written is read back after a restart', () async {
    final SettingsRepository a = await open(<String, Object>{});
    const AppSettingsReadModel chosen = AppSettingsReadModel(
      reciter: 'bicer',
      language: AppLanguageEnum.en,
      passage: 3,
      surah: 18,
      ayah: 10,
      volume: 0.5,
      speed: ReadingSpeedEnum.twice,
      repeat: RepeatModeEnum.range,
      repeatTimes: 5,
      repeatGap: 2,
      repeatSurah: 2,
      repeatFrom: 10,
      repeatTo: 20,
      colors: ReaderColorsEnum.iznik,
      background: ReaderBackgroundEnum.dusk,
      mealScale: 1.3,
      arabicScale: 1.5,
      showMeal: false,
      followWords: false,
    );
    expect((await a.write(chosen)).right, chosen);
    final SettingsRepository b = SettingsRepository(
      await SharedPreferences.getInstance(),
    );
    expect(b.read(), chosen);
  });

  test('broken values fall back to defaults instead of failing', () async {
    final AppSettingsReadModel s = (await open(<String, Object>{
      'lang': 'xx',
      'surah': 500,
      'passage': 'oops',
      'volume': 7.0,
      'speed': '3x',
      'repeat': 'twice',
      'repeatTimes': 4,
      'mealScale': 9.0,
      'arabicScale': 0.1,
      'colors': 'pink',
    })).read();
    expect((s.surah, s.passage, s.volume), (114, -1, 1.0));
    expect(s.speed, ReadingSpeedEnum.normal);
    expect(
      (s.repeat, s.repeatTimes, s.mealScale, s.arabicScale),
      (RepeatModeEnum.all, 0, 1.0, 1.0),
    );
    expect(s.colors, ReaderColorsEnum.navyGold);
    expect(AppLanguageEnum.values, contains(s.language));
  });

  test('the sizes chosen up to 1.6.0 look the same as two own sizes', () async {
    // The car of the user's photo: all text 150 %, the Arabic 80 % of it.
    final SettingsRepository a = await open(<String, Object>{
      'textScale': 1.5,
      'arabicScale': 0.8,
    });
    expect((a.read().mealScale, a.read().arabicScale), (1.5, 1.15));
    // Once saved the old size no longer counts.
    await a.write(a.read().copyWith(mealScale: 0.8));
    expect((a.read().mealScale, a.read().arabicScale), (0.8, 1.15));
  });
}
