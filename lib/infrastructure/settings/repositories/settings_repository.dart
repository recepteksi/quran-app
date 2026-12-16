import 'dart:ui';

import 'package:either_dart/either.dart';
import 'package:injectable/injectable.dart';
import 'package:quran_app/core/base/base_repository.dart';
import 'package:quran_app/core/constants/char_constants.dart';
import 'package:quran_app/core/constants/failure_message_key.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/core/failure/failure.dart';
import 'package:quran_app/domain/quran/enums/reading_speed_enum.dart';
import 'package:quran_app/domain/quran/enums/repeat_mode_enum.dart';
import 'package:quran_app/domain/settings/enums/app_language_enum.dart';
import 'package:quran_app/domain/settings/enums/reader_background_enum.dart';
import 'package:quran_app/domain/settings/enums/reader_colors_enum.dart';
import 'package:quran_app/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:quran_app/domain/settings/read_models/app_settings_read_model.dart';
import 'package:quran_app/domain/settings/rules/settings_rules.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The saved choices in the platform's key-value store (a file on devices,
/// localStorage on the web). Until a language is chosen, the device's is
/// used when it is Turkish, else English. A value that is not one of the
/// offered choices (an old or broken entry) reads as the default. Only what
/// changed is written: the place in the reading is saved at every ayah. Up to
/// 1.6.0 one size ([_oldTextScale]) scaled the Arabic and the meal together and
/// the Arabic's came on top of it: both sizes start from what that showed.
@LazySingleton(as: SettingsRepositoryInterface)
final class SettingsRepository extends BaseRepository
    implements SettingsRepositoryInterface {
  const SettingsRepository(this._prefs);

  static const String _reciter = 'reciter';
  static const String _languageKey = 'lang';
  static const String _passage = 'passage';
  static const String _surah = 'surah';
  static const String _ayah = 'ayah';
  static const String _volume = 'volume';
  static const String _speed = 'speed';
  static const String _repeat = 'repeat';
  static const String _repeatTimes = 'repeatTimes';
  static const String _repeatGap = 'repeatGap';
  static const String _repeatSurah = 'repeatSurah';
  static const String _repeatFrom = 'repeatFrom';
  static const String _repeatTo = 'repeatTo';
  static const String _colors = 'colors';
  static const String _background = 'background';
  static const String _mealScale = 'mealScale';
  static const String _arabicScale = 'arabicScale';
  static const String _oldTextScale = 'textScale';
  static const String _showMeal = 'showMeal';
  static const String _followWords = 'followWords';
  static const String _translation = 'translation';
  static const String _translationName = 'translationName';
  static const String _juz = 'juz';
  static const String _photo = 'photo';

  final SharedPreferences _prefs;

  static AppLanguageEnum get _deviceLanguage =>
      PlatformDispatcher.instance.locales.any(
        (Locale l) => l.languageCode == AppLanguageEnum.tr.name,
      )
      ? AppLanguageEnum.tr
      : AppLanguageEnum.en;

  T? _get<T>(String key) {
    final Object? v = _prefs.get(key);
    return v is T ? v : null;
  }

  T _choice<T extends Enum>(List<T> values, String key, T fallback) {
    final String? name = _get<String>(key);
    return values.where((T v) => v.name == name).firstOrNull ?? fallback;
  }

  T _oneOf<T>(List<T> offered, String key, T fallback) {
    final T? v = _get<T>(key);
    return v != null && offered.contains(v) ? v : fallback;
  }

  Future<bool> _put<T extends Object>(
    String key,
    T value,
    Future<bool> Function(String key, T value) set,
  ) => _prefs.get(key) == value ? Future<bool>.value(true) : set(key, value);

  int _ayahOf(String key) => (_get<int>(key) ?? SettingsRules.firstAyah).clamp(
    SettingsRules.firstAyah,
    SettingsRules.longestSurahAyahs,
  );

  @override
  AppSettingsReadModel read() {
    final String? language = _get<String>(_languageKey);
    final double oldText = _oneOf(
      SettingsRules.textScales,
      _oldTextScale,
      SettingsRules.normalTextScale,
    );
    final double arabic = _oneOf(
      SettingsRules.textScales,
      _arabicScale,
      SettingsRules.normalTextScale,
    );
    return AppSettingsReadModel(
      reciter: _get<String>(_reciter),
      language:
          AppLanguageEnum.values
              .where((AppLanguageEnum l) => l.name == language)
              .firstOrNull ??
          _deviceLanguage,
      passage: _get<int>(_passage) ?? SettingsRules.wholeQuran,
      surah: (_get<int>(_surah) ?? SettingsRules.firstSurah).clamp(
        SettingsRules.firstSurah,
        SettingsRules.lastSurah,
      ),
      ayah: (_get<int>(_ayah) ?? SettingsRules.firstAyah).clamp(
        SettingsRules.firstAyah,
        SettingsRules.longestSurahAyahs,
      ),
      volume: (_get<double>(_volume) ?? SettingsRules.fullVolume).clamp(
        SettingsRules.silent,
        SettingsRules.fullVolume,
      ),
      speed: _choice(ReadingSpeedEnum.values, _speed, ReadingSpeedEnum.normal),
      repeat: _choice(RepeatModeEnum.values, _repeat, RepeatModeEnum.all),
      repeatTimes: _oneOf(
        SettingsRules.repeatTimes,
        _repeatTimes,
        SettingsRules.endless,
      ),
      repeatGap: _oneOf(
        SettingsRules.repeatGaps,
        _repeatGap,
        SettingsRules.noGap,
      ),
      repeatSurah: (_get<int>(_repeatSurah) ?? SettingsRules.firstSurah).clamp(
        SettingsRules.firstSurah,
        SettingsRules.lastSurah,
      ),
      repeatFrom: _ayahOf(_repeatFrom),
      repeatTo: _ayahOf(_repeatTo),
      colors: _choice(
        ReaderColorsEnum.values,
        _colors,
        ReaderColorsEnum.navyGold,
      ),
      background: _choice(
        ReaderBackgroundEnum.values,
        _background,
        ReaderBackgroundEnum.sky,
      ),
      mealScale: _oneOf(SettingsRules.textScales, _mealScale, oldText),
      arabicScale: _prefs.containsKey(_mealScale)
          ? arabic
          : SettingsRules.nearestTextScale(oldText * arabic),
      showMeal: _get<bool>(_showMeal) ?? true,
      followWords: _get<bool>(_followWords) ?? true,
      translation: _get<int>(_translation) ?? SettingsRules.bundledMeal,
      translationName: _get<String>(_translationName) ?? CharConstants.empty,
      juz: _get<int>(_juz) ?? ValueConstants.zero,
      photo: _get<String>(_photo) ?? CharConstants.empty,
    );
  }

  @override
  Future<Either<Failure, AppSettingsReadModel>> write(AppSettingsReadModel s) =>
      guard(() async {
        final String? reciter = s.reciter;
        await Future.wait(<Future<bool>>[
          if (reciter == null)
            _prefs.remove(_reciter)
          else
            _put(_reciter, reciter, _prefs.setString),
          _put(_languageKey, s.language.name, _prefs.setString),
          _put(_passage, s.passage, _prefs.setInt),
          _put(_surah, s.surah, _prefs.setInt),
          _put(_ayah, s.ayah, _prefs.setInt),
          _put(_volume, s.volume, _prefs.setDouble),
          _put(_speed, s.speed.name, _prefs.setString),
          _put(_repeat, s.repeat.name, _prefs.setString),
          _put(_repeatTimes, s.repeatTimes, _prefs.setInt),
          _put(_repeatGap, s.repeatGap, _prefs.setInt),
          _put(_repeatSurah, s.repeatSurah, _prefs.setInt),
          _put(_repeatFrom, s.repeatFrom, _prefs.setInt),
          _put(_repeatTo, s.repeatTo, _prefs.setInt),
          _put(_colors, s.colors.name, _prefs.setString),
          _put(_background, s.background.name, _prefs.setString),
          _put(_mealScale, s.mealScale, _prefs.setDouble),
          _put(_arabicScale, s.arabicScale, _prefs.setDouble),
          _put(_showMeal, s.showMeal, _prefs.setBool),
          _put(_followWords, s.followWords, _prefs.setBool),
          _put(_translation, s.translation, _prefs.setInt),
          _put(_translationName, s.translationName, _prefs.setString),
          _put(_juz, s.juz, _prefs.setInt),
          _put(_photo, s.photo, _prefs.setString),
        ]);
        return s;
      }, const StorageFailure(FailureMessageKey.storage));
}
