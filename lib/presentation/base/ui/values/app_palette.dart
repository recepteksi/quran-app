import 'package:flutter/painting.dart';
import 'package:quran_app/domain/settings/enums/reader_colors_enum.dart';

/// Every colour the app uses: one calm [accent] on deep blue. A theme (the
/// same six as Prayer Times TV) is an accent plus a tint for the dark
/// colours; [apply] sets both before the app is rebuilt, [groundOf] is a
/// theme's background (for its swatch).
///
/// [background] is behind everything, [surface] the tiles, cards and
/// sheets; [ink] the text, [muted] the secondary text, [onAccent] text on
/// the accent; [line] the hairlines. The sky backgrounds use the `sky…`
/// gradients, glows and [star]; [mosque] is the silhouette on the horizon.
abstract final class AppPalette {
  static const Color ink = Color(0xFFF3EEDF);
  static const Color muted = Color(0xA6F3EEDF);
  static const Color onAccent = Color(0xFF0E1626);
  static const Color line = Color(0x26F3EEDF);
  static const Color star = Color(0xFFFFFFFF);
  static const Color mosque = Color(0xFF02040A);
  static const Color none = Color(0x00000000);

  static const Color nightTop = Color(0xFF05080F);
  static const Color nightBottom = Color(0xFF0D1830);
  static const Color dawnTop = Color(0xFF0A1226);
  static const Color dawnBottom = Color(0xFF2A2440);
  static const Color dawnGlow = Color(0x55C98B5B);
  static const Color dayTop = Color(0xFF0B1A33);
  static const Color dayBottom = Color(0xFF1C3A5E);
  static const Color dayGlow = Color(0x226E9CC8);
  static const Color duskTop = Color(0xFF080D1D);
  static const Color duskBottom = Color(0xFF2B2038);
  static const Color duskGlow = Color(0x66C0794E);

  static const Color _background = Color(0xFF0E1626);
  static const Color _surface = Color(0xFF16213A);
  static const double _tintAmount = .6;

  static const Map<ReaderColorsEnum, (Color, Color?)> themes =
      <ReaderColorsEnum, (Color, Color?)>{
        ReaderColorsEnum.navyGold: (Color(0xFFE0B25B), null),
        ReaderColorsEnum.emerald: (Color(0xFFE3C27A), Color(0xFF07291F)),
        ReaderColorsEnum.iznik: (Color(0xFF72C6C9), Color(0xFF061F2E)),
        ReaderColorsEnum.silver: (Color(0xFFCDD3DD), Color(0xFF111317)),
        ReaderColorsEnum.rose: (Color(0xFFDDA3A0), Color(0xFF221322)),
        ReaderColorsEnum.earth: (Color(0xFFD9A06C), Color(0xFF221A12)),
      };

  static Color accent = themes[ReaderColorsEnum.navyGold]!.$1;
  static Color background = _background;
  static Color surface = _surface;
  static Color? _tint;

  static void apply(ReaderColorsEnum colors) {
    final (Color, Color?) theme = themes[colors]!;
    accent = theme.$1;
    _tint = theme.$2;
    background = tinted(_background);
    surface = tinted(_surface);
  }

  static Color groundOf(ReaderColorsEnum colors) {
    final Color? tint = themes[colors]!.$2;
    return tint == null
        ? _background
        : Color.lerp(_background, tint, _tintAmount)!;
  }

  static Color tinted(Color c) =>
      _tint == null ? c : Color.lerp(c, _tint, _tintAmount)!;
}
