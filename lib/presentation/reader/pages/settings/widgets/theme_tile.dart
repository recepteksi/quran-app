import 'package:material_ui/material_ui.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_radii.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';

/// One colour theme: its [accent] on its [ground] as a swatch, then its
/// [label] (two lines when narrow); outlined in the current accent while
/// [selected].
class ThemeTile extends StatelessWidget {
  const ThemeTile({
    required this.label,
    required this.accent,
    required this.ground,
    required this.selected,
    required this.onTap,
    super.key,
  });

  static const double _edge = 2;
  static const int _lines = 2;

  final String label;
  final Color accent;
  final Color ground;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(AppRadii.tile);
    return Material(
      color: AppPalette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: selected ? AppPalette.accent : AppPalette.line,
          width: selected ? _edge : ValueConstants.oneDouble,
        ),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
          child: Row(
            children: <Widget>[
              Container(
                width: AppSizes.swatch,
                height: AppSizes.swatch,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ground,
                  border: Border.all(color: accent, width: _edge * _edge),
                ),
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: AppText(
                  label,
                  maxLines: _lines,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppPalette.ink,
                    fontSize: AppSizes.textBody,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
