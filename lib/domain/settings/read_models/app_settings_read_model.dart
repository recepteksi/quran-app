import 'package:quran_app/core/base/base_read_model.dart';
import 'package:quran_app/core/constants/char_constants.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/domain/quran/enums/reading_speed_enum.dart';
import 'package:quran_app/domain/quran/enums/repeat_mode_enum.dart';
import 'package:quran_app/domain/settings/enums/app_language_enum.dart';
import 'package:quran_app/domain/settings/enums/reader_background_enum.dart';
import 'package:quran_app/domain/settings/enums/reader_colors_enum.dart';
import 'package:quran_app/domain/settings/rules/settings_rules.dart';

/// What the user chose, kept across restarts.
///
/// [passage] is an index into the reader's passage list, or
/// `SettingsRules.wholeQuran` for the whole Quran from [surah]:[ayah] (also
/// where the whole-Quran reading got to). [reciter] null = the first reader,
/// the default.
///
/// Listening: [speed]; the repeater's [repeat] mode, [repeatTimes]
/// (`SettingsRules.endless` = until stopped), [repeatGap] seconds of silence
/// before a repeat, and the range [repeatSurah]:[repeatFrom]-[repeatTo].
/// Look: [colors], [background], [textScale] (all reading text),
/// [arabicScale] (the Arabic beside the meal), [showMeal], [followWords].
/// Meal: [translation], a quran.com translation id shown in place of the
/// bundled meal (`SettingsRules.bundledMeal` = the bundled one), and its
/// [translationName] as the settings page shows it. [juz] is the juz the
/// whole-Quran reading was started at from the juz list (0 = it was started
/// at a surah, an ayah or a search result), so the picker marks that juz.
/// [photo] is the id of a downloaded background photo shown instead of
/// [background]; empty = none.
final class AppSettingsReadModel extends BaseReadModel {
  const AppSettingsReadModel({
    required this.language,
    this.reciter,
    this.passage = SettingsRules.wholeQuran,
    this.surah = SettingsRules.firstSurah,
    this.ayah = SettingsRules.firstAyah,
    this.volume = SettingsRules.fullVolume,
    this.speed = ReadingSpeedEnum.normal,
    this.repeat = RepeatModeEnum.all,
    this.repeatTimes = SettingsRules.endless,
    this.repeatGap = SettingsRules.noGap,
    this.repeatSurah = SettingsRules.firstSurah,
    this.repeatFrom = SettingsRules.firstAyah,
    this.repeatTo = SettingsRules.firstAyah,
    this.colors = ReaderColorsEnum.navyGold,
    this.background = ReaderBackgroundEnum.sky,
    this.textScale = SettingsRules.normalTextScale,
    this.arabicScale = SettingsRules.normalTextScale,
    this.showMeal = true,
    this.followWords = true,
    this.translation = SettingsRules.bundledMeal,
    this.translationName = CharConstants.empty,
    this.juz = ValueConstants.zero,
    this.photo = CharConstants.empty,
  });

  final String? reciter;
  final AppLanguageEnum language;
  final int passage;
  final int surah;
  final int ayah;
  final double volume;
  final ReadingSpeedEnum speed;
  final RepeatModeEnum repeat;
  final int repeatTimes;
  final int repeatGap;
  final int repeatSurah;
  final int repeatFrom;
  final int repeatTo;
  final ReaderColorsEnum colors;
  final ReaderBackgroundEnum background;
  final double textScale;
  final double arabicScale;
  final bool showMeal;
  final bool followWords;
  final int translation;
  final String translationName;
  final int juz;
  final String photo;

  bool get hasPhoto => photo.isNotEmpty;

  bool get whole => passage < ValueConstants.zero;

  AppSettingsReadModel copyWith({
    String? reciter,
    AppLanguageEnum? language,
    int? passage,
    int? surah,
    int? ayah,
    double? volume,
    ReadingSpeedEnum? speed,
    RepeatModeEnum? repeat,
    int? repeatTimes,
    int? repeatGap,
    int? repeatSurah,
    int? repeatFrom,
    int? repeatTo,
    ReaderColorsEnum? colors,
    ReaderBackgroundEnum? background,
    double? textScale,
    double? arabicScale,
    bool? showMeal,
    bool? followWords,
    int? translation,
    String? translationName,
    int? juz,
    String? photo,
  }) => AppSettingsReadModel(
    reciter: reciter ?? this.reciter,
    language: language ?? this.language,
    passage: passage ?? this.passage,
    surah: surah ?? this.surah,
    ayah: ayah ?? this.ayah,
    volume: volume ?? this.volume,
    speed: speed ?? this.speed,
    repeat: repeat ?? this.repeat,
    repeatTimes: repeatTimes ?? this.repeatTimes,
    repeatGap: repeatGap ?? this.repeatGap,
    repeatSurah: repeatSurah ?? this.repeatSurah,
    repeatFrom: repeatFrom ?? this.repeatFrom,
    repeatTo: repeatTo ?? this.repeatTo,
    colors: colors ?? this.colors,
    background: background ?? this.background,
    textScale: textScale ?? this.textScale,
    arabicScale: arabicScale ?? this.arabicScale,
    showMeal: showMeal ?? this.showMeal,
    followWords: followWords ?? this.followWords,
    translation: translation ?? this.translation,
    translationName: translationName ?? this.translationName,
    juz: juz ?? this.juz,
    photo: photo ?? this.photo,
  );

  @override
  List<Object?> get props => <Object?>[
    reciter,
    language,
    passage,
    surah,
    ayah,
    volume,
    speed,
    repeat,
    repeatTimes,
    repeatGap,
    repeatSurah,
    repeatFrom,
    repeatTo,
    colors,
    background,
    textScale,
    arabicScale,
    showMeal,
    followWords,
    translation,
    translationName,
    juz,
    photo,
  ];
}
