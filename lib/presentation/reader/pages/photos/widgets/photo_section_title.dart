import 'package:material_ui/material_ui.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';

/// A group of photos' heading, in the accent.
class PhotoSectionTitle extends StatelessWidget {
  const PhotoSectionTitle({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xl, bottom: AppSpacing.s),
    child: AppText(text, style: TextStyle(color: AppPalette.accent)),
  );
}
