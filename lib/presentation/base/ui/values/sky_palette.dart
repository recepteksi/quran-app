import 'package:flutter/painting.dart';
import 'package:quran_app/domain/settings/enums/sky_phase_enum.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';

/// The sky behind the reading for a part of the day (as on Prayer Times
/// TV): gradient [top] and [bottom], the [glow] at the horizon and how
/// strongly stars show ([starAlpha]). [of] gives it in the current theme.
final class SkyPalette {
  const SkyPalette(this.top, this.bottom, this.glow, this.starAlpha);

  final Color top;
  final Color bottom;
  final Color glow;
  final double starAlpha;

  static const double _allStars = 1;
  static const double _dawnStars = .35;
  static const double _noStars = 0;
  static const double _duskStars = .5;

  static SkyPalette of(SkyPhaseEnum phase) {
    final SkyPalette b = switch (phase) {
      SkyPhaseEnum.night => const SkyPalette(
        AppPalette.nightTop,
        AppPalette.nightBottom,
        AppPalette.none,
        _allStars,
      ),
      SkyPhaseEnum.dawn => const SkyPalette(
        AppPalette.dawnTop,
        AppPalette.dawnBottom,
        AppPalette.dawnGlow,
        _dawnStars,
      ),
      SkyPhaseEnum.day => const SkyPalette(
        AppPalette.dayTop,
        AppPalette.dayBottom,
        AppPalette.dayGlow,
        _noStars,
      ),
      SkyPhaseEnum.dusk => const SkyPalette(
        AppPalette.duskTop,
        AppPalette.duskBottom,
        AppPalette.duskGlow,
        _duskStars,
      ),
    };
    return SkyPalette(
      AppPalette.tinted(b.top),
      AppPalette.tinted(b.bottom),
      b.glow,
      b.starAlpha,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SkyPalette &&
      other.top == top &&
      other.bottom == bottom &&
      other.glow == glow &&
      other.starAlpha == starAlpha;

  @override
  int get hashCode => Object.hash(top, bottom, glow, starAlpha);
}
