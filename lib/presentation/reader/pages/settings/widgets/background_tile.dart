import 'package:material_ui/material_ui.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/domain/settings/enums/reader_background_enum.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_radii.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/widgets/canvas/app_background.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';

/// One background as a small picture of it (the sky of the hour for the
/// clock's choice), its [label] underneath (two lines when narrow); outlined in the accent while
/// [selected].
class BackgroundTile extends StatelessWidget {
  const BackgroundTile({
    required this.background,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  static const double _edge = 2;
  static const int _lines = 2;

  final ReaderBackgroundEnum background;
  final String label;
  final bool selected;
  final VoidCallback onTap;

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
            Expanded(
              child: AppBackground(
                background: background,
                child: const SizedBox.expand(),
              ),
            ),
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
                  if (selected)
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
