import 'package:material_ui/material_ui.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_radii.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/widgets/buttons/app_icon_button.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';

/// A top-bar button: the [icon] with its short [label] under it when
/// [labelled] (people find a named button faster than a bare icon), the icon
/// alone with the [tooltip] otherwise (narrow phones).
class BarButton extends StatelessWidget {
  const BarButton({
    required this.icon,
    required this.label,
    required this.tooltip,
    required this.labelled,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;
  final String tooltip;
  final bool labelled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (!labelled) {
      return AppIconButton(icon: icon, tooltip: tooltip, onPressed: onPressed);
    }
    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadii.tile),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppSizes.touch + AppSpacing.l,
            minHeight: AppSizes.touch,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.xxs,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(icon, size: AppSizes.icon),
                AppText(
                  label,
                  maxLines: ValueConstants.one,
                  style: const TextStyle(
                    color: AppPalette.muted,
                    fontSize: AppSizes.textSmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
