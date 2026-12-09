import 'package:material_ui/material_ui.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/widgets/tiles/app_choice_tile.dart';

/// A grid of [labels] as tiles (as many per row as fit); [selected] is the
/// chosen index (-1 = none).
class ChoiceGrid extends StatelessWidget {
  const ChoiceGrid({
    required this.labels,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
    sliver: SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: AppSizes.tileMaxWidth,
        mainAxisExtent: AppSizes.touch,
        crossAxisSpacing: AppSpacing.s,
        mainAxisSpacing: AppSpacing.s,
      ),
      itemCount: labels.length,
      itemBuilder: (BuildContext context, int i) => AppChoiceTile(
        label: labels[i],
        selected: i == selected,
        onTap: () => onTap(i),
      ),
    ),
  );
}
