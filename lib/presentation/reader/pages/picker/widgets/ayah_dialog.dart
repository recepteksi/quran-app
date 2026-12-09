import 'package:material_ui/material_ui.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/presentation/base/ui/values/app_button_kind_enum.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';
import 'package:quran_app/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';
import 'package:quran_app/presentation/base/ui/widgets/tiles/app_choice_tile.dart';

/// Asks which of [count] ayahs to start at (the first one marked); [show]
/// answers the ayah, or null when cancelled or dismissed.
class AyahDialog extends StatelessWidget {
  const AyahDialog({required this.title, required this.count, super.key});

  static Future<int?> show(
    BuildContext context, {
    required String title,
    required int count,
  }) => showDialog<int>(
    context: context,
    builder: (_) => AyahDialog(title: title, count: count),
  );

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: AppText(title),
    content: SizedBox(
      width: AppSizes.ayahDialogWidth,
      child: GridView.builder(
        shrinkWrap: true,
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: AppSizes.ayahTileMaxWidth,
          mainAxisExtent: AppSizes.touch,
          crossAxisSpacing: AppSpacing.xs,
          mainAxisSpacing: AppSpacing.xs,
        ),
        itemCount: count,
        itemBuilder: (BuildContext context, int i) => AppChoiceTile(
          label: '${i + ValueConstants.one}',
          selected: i == ValueConstants.zero,
          centered: true,
          onTap: () => Navigator.of(context).pop(i + ValueConstants.one),
        ),
      ),
    ),
    actions: <Widget>[
      AppButton(
        label: AppLocalizations.of(context).cancel,
        kind: AppButtonKindEnum.text,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ],
  );
}
