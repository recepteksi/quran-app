import 'package:quran_app/domain/settings/enums/reader_colors_enum.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';

/// A colour theme's name (the same as on Prayer Times TV).
String colorsCopy(AppLocalizations t, ReaderColorsEnum colors) =>
    switch (colors) {
      ReaderColorsEnum.navyGold => t.colorsNavyGold,
      ReaderColorsEnum.emerald => t.colorsEmerald,
      ReaderColorsEnum.iznik => t.colorsIznik,
      ReaderColorsEnum.silver => t.colorsSilver,
      ReaderColorsEnum.rose => t.colorsRose,
      ReaderColorsEnum.earth => t.colorsEarth,
    };
