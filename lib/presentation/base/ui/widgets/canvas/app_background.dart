import 'package:material_ui/material_ui.dart';
import 'package:quran_app/domain/settings/enums/reader_background_enum.dart';
import 'package:quran_app/domain/settings/enums/sky_phase_enum.dart';
import 'package:quran_app/domain/settings/rules/settings_rules.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/sky_palette.dart';
import 'package:quran_app/presentation/base/ui/widgets/canvas/mihrab_painter.dart';
import 'package:quran_app/presentation/base/ui/widgets/canvas/pattern_painter.dart';
import 'package:quran_app/presentation/base/ui/widgets/canvas/sky_painter.dart';

/// The chosen [background] behind [child]: the theme's plain colour, a sky
/// (by the clock for `ReaderBackgroundEnum.sky`, checked when rebuilt), a
/// geometric pattern or a mihrab arch.
class AppBackground extends StatelessWidget {
  const AppBackground({
    required this.background,
    required this.child,
    super.key,
  });

  final ReaderBackgroundEnum background;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final SkyPhaseEnum? phase = SettingsRules.phaseOf(
      background,
      DateTime.now().hour,
    );
    final CustomPainter? painter = phase != null
        ? SkyPainter(palette: SkyPalette.of(phase))
        : switch (background) {
            ReaderBackgroundEnum.pattern => PatternPainter(
              ground: AppPalette.background,
              accent: AppPalette.accent,
            ),
            ReaderBackgroundEnum.mihrab => MihrabPainter(
              ground: AppPalette.background,
              accent: AppPalette.accent,
            ),
            _ => null,
          };
    if (painter == null) {
      return ColoredBox(color: AppPalette.background, child: child);
    }
    return CustomPaint(painter: painter, child: child);
  }
}
