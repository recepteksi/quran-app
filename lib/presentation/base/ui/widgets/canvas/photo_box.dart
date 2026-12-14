import 'package:material_ui/material_ui.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_radii.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';

/// [child] on a see-through black box while [on] (a photo is behind it), so
/// the text stays readable over any picture; just [child] otherwise.
class PhotoBox extends StatelessWidget {
  const PhotoBox({required this.on, required this.child, super.key});

  final bool on;
  final Widget child;

  @override
  Widget build(BuildContext context) => on
      ? Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppPalette.photoBox,
              borderRadius: BorderRadius.circular(AppRadii.panel),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
              child: child,
            ),
          ),
        )
      : child;
}
