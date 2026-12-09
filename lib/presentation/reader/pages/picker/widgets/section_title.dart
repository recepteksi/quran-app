import 'package:material_ui/material_ui.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';

/// A gold section heading inside a scroll view.
class SectionTitle extends StatelessWidget {
  const SectionTitle({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.l,
      AppSpacing.l,
      AppSpacing.l,
      AppSpacing.s,
    ),
    sliver: SliverToBoxAdapter(
      child: AppText(
        text,
        style: TextStyle(color: AppPalette.accent, fontSize: AppSizes.textBody),
      ),
    ),
  );
}
