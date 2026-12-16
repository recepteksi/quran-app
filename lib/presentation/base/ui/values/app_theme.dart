import 'package:material_ui/material_ui.dart';
import 'package:quran_app/domain/settings/enums/reader_background_enum.dart';
import 'package:quran_app/domain/settings/read_models/app_settings_read_model.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_sync/quran_sync.dart';

/// The look: dark, calm, one accent, flat (no shadows), in the colour theme
/// `AppPalette.apply` set. [reader] passes the same colours and the user's
/// reading choices (text sizes, meal, word highlight) to quran_sync's reader;
/// its surah line is at the bottom, or left out (`header` false) when the
/// control bar shows it. Over a photo or a drawn background the verse and its
/// meal share one see-through box, so no light part hides a word.
abstract final class AppTheme {
  static QuranReaderStyle reader(
    AppSettingsReadModel s, {
    bool header = true,
  }) => QuranReaderStyle(
    text: AppPalette.ink,
    muted: AppPalette.muted,
    accent: AppPalette.accent,
    showHeader: header,
    showMeal: s.showMeal,
    followWords: s.followWords,
    mealScale: s.mealScale,
    arabicScale: s.arabicScale,
    headerAtBottom: true,
    partBox: s.hasPhoto
        ? AppPalette.photoBox
        : s.background == ReaderBackgroundEnum.plain
        ? null
        : AppPalette.pictureBox,
  );

  static ThemeData get dark => ThemeData(
    colorScheme: ColorScheme.dark(
      primary: AppPalette.accent,
      onPrimary: AppPalette.onAccent,
      secondary: AppPalette.accent,
      surface: AppPalette.surface,
      onSurface: AppPalette.ink,
    ),
    scaffoldBackgroundColor: AppPalette.background,
    appBarTheme: AppBarTheme(
      backgroundColor: AppPalette.background,
      foregroundColor: AppPalette.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    dividerColor: AppPalette.line,
    sliderTheme: SliderThemeData(
      activeTrackColor: AppPalette.accent,
      thumbColor: AppPalette.accent,
      inactiveTrackColor: AppPalette.line,
      trackHeight: AppSizes.sliderTrack,
    ),
    cardTheme: CardThemeData(color: AppPalette.surface, elevation: 0),
    dialogTheme: DialogThemeData(backgroundColor: AppPalette.surface),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: AppPalette.surface,
      constraints: const BoxConstraints(maxWidth: AppSizes.contentMaxWidth),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: AppPalette.ink,
        minimumSize: const Size(AppSizes.touch, AppSizes.touch),
      ),
    ),
  );
}
