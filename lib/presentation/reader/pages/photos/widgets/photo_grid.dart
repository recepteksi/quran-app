import 'package:material_ui/material_ui.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';

/// Picture tiles in as many columns as the width allows.
class PhotoGrid extends StatelessWidget {
  const PhotoGrid({required this.tiles, super.key});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => GridView(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: AppSizes.swatchMaxWidth,
      mainAxisExtent: AppSizes.previewTile,
      crossAxisSpacing: AppSpacing.s,
      mainAxisSpacing: AppSpacing.s,
    ),
    children: tiles,
  );
}
