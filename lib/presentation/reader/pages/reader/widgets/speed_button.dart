import 'package:material_ui/material_ui.dart';
import 'package:quran_app/domain/quran/enums/reading_speed_enum.dart';
import 'package:quran_app/presentation/base/ui/values/app_button_kind_enum.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/speed_copy.dart';
import 'package:quran_app/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';

/// The [speed] ("1×", gold when not 1×); a tap opens every speed in a list,
/// the current one ticked, each row a full touch target.
class SpeedButton extends StatelessWidget {
  const SpeedButton({required this.speed, required this.onSpeed, super.key});

  static const ButtonStyle _row = ButtonStyle(
    minimumSize: WidgetStatePropertyAll<Size>(
      Size(AppSizes.optionWidth, AppSizes.touch),
    ),
  );

  final ReadingSpeedEnum speed;
  final ValueChanged<ReadingSpeedEnum> onSpeed;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations t = AppLocalizations.of(context);
    return MenuAnchor(
      menuChildren: <Widget>[
        for (final ReadingSpeedEnum v in ReadingSpeedEnum.values)
          MenuItemButton(
            style: _row,
            leadingIcon: Icon(
              Icons.check,
              size: AppSizes.iconSmall,
              color: v == speed ? AppPalette.accent : AppPalette.none,
            ),
            onPressed: () => onSpeed(v),
            child: AppText(
              speedCopy(t, v),
              style: TextStyle(
                fontSize: AppSizes.textBody,
                color: v == speed ? AppPalette.accent : AppPalette.ink,
              ),
            ),
          ),
      ],
      builder: (BuildContext context, MenuController menu, Widget? _) =>
          Tooltip(
            message: t.speed,
            child: AppButton(
              label: speedCopy(t, speed),
              kind: AppButtonKindEnum.text,
              fontSize: AppSizes.textControl,
              color: speed == ReadingSpeedEnum.normal
                  ? AppPalette.ink
                  : AppPalette.accent,
              onPressed: () => menu.isOpen ? menu.close() : menu.open(),
            ),
          ),
    );
  }
}
