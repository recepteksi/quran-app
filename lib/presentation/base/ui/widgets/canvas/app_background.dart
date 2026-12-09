import 'package:material_ui/material_ui.dart';
import 'package:quran_app/domain/settings/enums/reader_background_enum.dart';
import 'package:quran_app/domain/settings/enums/sky_phase_enum.dart';
import 'package:quran_app/domain/settings/rules/settings_rules.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/sky_palette.dart';
import 'package:quran_app/presentation/base/ui/widgets/canvas/sky_painter.dart';

/// The chosen [background] behind [child]: the theme's plain colour, or a
/// sky (by the clock for `ReaderBackgroundEnum.sky`, checked when rebuilt).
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
    if (phase == null) {
      return ColoredBox(color: AppPalette.background, child: child);
    }
    return CustomPaint(
      painter: SkyPainter(palette: SkyPalette.of(phase)),
      child: child,
    );
  }
}
