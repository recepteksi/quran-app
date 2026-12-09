import 'package:material_ui/material_ui.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';

/// One quiet line under the title (empty [text] keeps its height, so the
/// ayah never jumps).
class NoticeLine extends StatelessWidget {
  const NoticeLine({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: AppSizes.noticeHeight,
    child: AppText(
      text,
      maxLines: ValueConstants.one,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: AppPalette.muted,
        fontSize: AppSizes.textSmall,
      ),
    ),
  );
}
