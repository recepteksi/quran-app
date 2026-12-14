import 'package:material_ui/material_ui.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_radii.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';

/// One background as a small [picture] of it (a painted background, a
/// photo's preview, or a placeholder while it loads), its [label] underneath
/// (two lines when narrow); outlined in the accent while [selected]. A
/// [busy] tile shows a small spinner in place of the check.
class AppPictureTile extends StatelessWidget {
  const AppPictureTile({
    required this.picture,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
    this.busy = false,
  });

  static const double _edge = 2;
  static const int _lines = 2;

  final Widget picture;
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(AppRadii.tile);
    return Material(
      color: AppPalette.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: selected ? AppPalette.accent : AppPalette.line,
          width: selected ? _edge : ValueConstants.oneDouble,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(child: picture),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: AppText(
                      label,
                      maxLines: _lines,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppPalette.ink,
                        fontSize: AppSizes.textSmall,
                      ),
                    ),
                  ),
                  if (busy)
                    const SizedBox.square(
                      dimension: AppSizes.iconSmall,
                      child: CircularProgressIndicator(
                        strokeWidth: AppSizes.loadingStroke,
                      ),
                    )
                  else if (selected)
                    Icon(
                      Icons.check,
                      size: AppSizes.iconSmall,
                      color: AppPalette.accent,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
