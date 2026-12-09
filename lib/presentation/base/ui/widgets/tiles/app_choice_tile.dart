import 'package:material_ui/material_ui.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_radii.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';

/// One choice in a grid (a passage, a surah, an ayah number): gold while
/// [selected]; [centered] for short labels on one line.
class AppChoiceTile extends StatelessWidget {
  const AppChoiceTile({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
    this.centered = false,
  });

  static const int _lines = 2;

  final String label;
  final bool selected;
  final bool centered;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(AppRadii.tile);
    return Material(
      color: selected ? AppPalette.accent : AppPalette.surface,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
          child: Align(
            alignment: centered ? Alignment.center : Alignment.centerLeft,
            child: AppText(
              label,
              maxLines: centered ? ValueConstants.one : _lines,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected ? AppPalette.onAccent : AppPalette.ink,
                fontSize: AppSizes.textBody,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
