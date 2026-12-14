import 'package:material_ui/material_ui.dart';
import 'package:quran_app/domain/settings/read_models/app_settings_read_model.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_sync/quran_sync.dart';

/// The look: dark, calm, one accent, flat (no shadows), in the colour theme
/// `AppPalette.apply` set. [reader] passes the same colours and the user's
/// reading choices (text sizes, meal, word highlight) to quran_sync's reader.
abstract final class AppTheme {
  static QuranReaderStyle reader(
    AppSettingsReadModel s, {
    bool photo = false,
  }) => QuranReaderStyle(
    text: AppPalette.ink,
    muted: AppPalette.muted,
    accent: AppPalette.accent,
    showMeal: s.showMeal,
    followWords: s.followWords,
    textScale: s.textScale,
    arabicScale: s.arabicScale,
    partBox: photo ? AppPalette.photoBox : null,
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
