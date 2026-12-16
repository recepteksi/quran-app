import 'package:quran_app/domain/settings/enums/reader_background_enum.dart';
import 'package:quran_app/domain/settings/enums/sky_phase_enum.dart';

/// The bounds of the saved choices. [wholeQuran] as the passage index means
/// "the whole Quran, from the chosen surah". [bundledMeal] as the
/// translation means the meal bundled with the app, not a quran.com one.
///
/// [textScales] are the sizes of the Arabic and of the meal, each chosen on its
/// own (1 = fitted to the screen), [nearestTextScale] the one closest to a size;
/// [repeatTimes] the repeat counts offered ([endless] = until stopped);
/// [repeatGaps] the silences before a repeat, in seconds; a new range
/// takes the current ayah and [rangeExtra] more. [phaseOf] is the
/// sky a background shows at an hour: night until 5, dawn until 8, day until
/// 17, dusk until 20.
abstract final class SettingsRules {
  static const int wholeQuran = -1;

  static const int bundledMeal = 0;

  static const int firstSurah = 1;

  static const int lastSurah = 114;

  static const int firstAyah = 1;

  static const int longestSurahAyahs = 286;

  static const double fullVolume = 1;

  static const double silent = 0;

  static const double normalTextScale = 1;

  static const int percent = 100;

  static const List<double> textScales = <double>[
    0.8,
    0.9,
    1,
    1.15,
    1.3,
    1.5,
    1.75,
    2,
  ];

  static double nearestTextScale(double scale) => textScales.reduce(
    (double a, double b) => (a - scale).abs() <= (b - scale).abs() ? a : b,
  );

  static const int endless = 0;

  static const List<int> repeatTimes = <int>[endless, 2, 3, 5, 7, 10];

  static const int noGap = 0;

  static const List<int> repeatGaps = <int>[noGap, 2, 5, 10];

  static const int msPerSecond = 1000;

  static const int rangeExtra = 2;

  static const int _dawnFrom = 5;

  static const int _dayFrom = 8;

  static const int _duskFrom = 17;

  static const int _nightFrom = 20;

  static SkyPhaseEnum? phaseOf(ReaderBackgroundEnum background, int hour) =>
      switch (background) {
        ReaderBackgroundEnum.plain ||
        ReaderBackgroundEnum.pattern ||
        ReaderBackgroundEnum.mihrab => null,
        ReaderBackgroundEnum.night => SkyPhaseEnum.night,
        ReaderBackgroundEnum.dawn => SkyPhaseEnum.dawn,
        ReaderBackgroundEnum.day => SkyPhaseEnum.day,
        ReaderBackgroundEnum.dusk => SkyPhaseEnum.dusk,
        ReaderBackgroundEnum.sky =>
          hour < _dawnFrom || hour >= _nightFrom
              ? SkyPhaseEnum.night
              : hour < _dayFrom
              ? SkyPhaseEnum.dawn
              : hour < _duskFrom
              ? SkyPhaseEnum.day
              : SkyPhaseEnum.dusk,
      };
}
