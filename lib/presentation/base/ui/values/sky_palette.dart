import 'package:flutter/painting.dart';
import 'package:quran_app/domain/settings/enums/sky_phase_enum.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';

/// The sky behind the reading for a part of the day ([phase]): gradient
/// [top] and [bottom], the [glow] at the horizon and how strongly stars
/// show ([starAlpha]). Each part of the day has its own colours (night
/// black-blue, dawn rose, day blue, dusk red) and its own light in the sky
/// (crescent, sun). [of] gives it with a touch of the current theme.
final class SkyPalette {
  const SkyPalette(
    this.phase,
    this.top,
    this.bottom,
    this.glow,
    this.starAlpha,
  );

  final SkyPhaseEnum phase;
  final Color top;
  final Color bottom;
  final Color glow;
  final double starAlpha;

  static const double _allStars = 1;
  static const double _dawnStars = .3;
  static const double _noStars = 0;
  static const double _duskStars = .25;

  static SkyPalette of(SkyPhaseEnum phase) {
    final SkyPalette b = switch (phase) {
      SkyPhaseEnum.night => const SkyPalette(
        SkyPhaseEnum.night,
        AppPalette.nightTop,
        AppPalette.nightBottom,
        AppPalette.nightGlow,
        _allStars,
      ),
      SkyPhaseEnum.dawn => const SkyPalette(
        SkyPhaseEnum.dawn,
        AppPalette.dawnTop,
        AppPalette.dawnBottom,
        AppPalette.dawnGlow,
        _dawnStars,
      ),
      SkyPhaseEnum.day => const SkyPalette(
        SkyPhaseEnum.day,
        AppPalette.dayTop,
        AppPalette.dayBottom,
        AppPalette.dayGlow,
        _noStars,
      ),
      SkyPhaseEnum.dusk => const SkyPalette(
        SkyPhaseEnum.dusk,
        AppPalette.duskTop,
        AppPalette.duskBottom,
        AppPalette.duskGlow,
        _duskStars,
      ),
    };
    return SkyPalette(
      phase,
      AppPalette.skyTinted(b.top),
      AppPalette.skyTinted(b.bottom),
      b.glow,
      b.starAlpha,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SkyPalette &&
      other.phase == phase &&
      other.top == top &&
      other.bottom == bottom &&
      other.glow == glow &&
      other.starAlpha == starAlpha;

  @override
  int get hashCode => Object.hash(phase, top, bottom, glow, starAlpha);
}
