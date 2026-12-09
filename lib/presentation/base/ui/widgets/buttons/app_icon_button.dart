import 'package:material_ui/material_ui.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';

/// An icon button with a [tooltip] (also its accessible name), at least
/// [AppSizes.touch] wide. [prominent] draws the round gold play button;
/// [color] tints the icon (e.g. the accent while something is on). Icons are
/// [AppSizes.icon] unless [size] says otherwise: large enough to see and hit
/// on a car's screen at arm's length.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
    this.size,
    this.prominent = false,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final double? size;
  final bool prominent;
  final Color? color;

  @override
  Widget build(BuildContext context) => prominent
      ? IconButton.filled(
          tooltip: tooltip,
          iconSize: AppSizes.iconPlay,
          style: IconButton.styleFrom(
            backgroundColor: AppPalette.accent,
            foregroundColor: AppPalette.onAccent,
            minimumSize: const Size(AppSizes.play, AppSizes.play),
          ),
          icon: Icon(icon),
          onPressed: onPressed,
        )
      : IconButton(
          tooltip: tooltip,
          constraints: const BoxConstraints(
            minWidth: AppSizes.touch,
            minHeight: AppSizes.touch,
          ),
          icon: Icon(icon, size: size ?? AppSizes.icon, color: color),
          onPressed: onPressed,
        );
}
