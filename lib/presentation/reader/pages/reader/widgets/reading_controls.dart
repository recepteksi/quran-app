import 'package:material_ui/material_ui.dart';
import 'package:quran_app/domain/quran/enums/reading_control_enum.dart';
import 'package:quran_app/domain/quran/enums/repeat_mode_enum.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_radii.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';
import 'package:quran_app/presentation/base/ui/widgets/buttons/app_icon_button.dart';

/// The one bar of the reading screen: the menu (reading, reader, voices,
/// settings: `ReaderMenuSheet`), previous ayah, play/pause, next ayah, and
/// the listening options (speed, repeat, volume): their icon shows the
/// [repeat] mode, gold while an ayah or range repeats. On a narrow phone the
/// row shrinks a little to fit. While the audio [loading], a gold ring turns
/// around play/pause. Over a photo ([boxed]) the bar sits on its own
/// see-through box.
class ReadingControls extends StatelessWidget {
  const ReadingControls({
    required this.playing,
    required this.loading,
    required this.repeat,
    required this.onControl,
    required this.onMenu,
    required this.onListening,
    super.key,
    this.boxed = false,
  });

  final bool playing;
  final bool loading;
  final RepeatModeEnum repeat;
  final ValueChanged<ReadingControlEnum> onControl;
  final VoidCallback onMenu;
  final VoidCallback onListening;
  final bool boxed;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations t = AppLocalizations.of(context);
    final Widget buttons = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AppIconButton(
          icon: Icons.menu,
          size: AppSizes.iconControl,
          tooltip: t.menu,
          onPressed: onMenu,
        ),
        const SizedBox(width: AppSpacing.m),
        AppIconButton(
          icon: Icons.skip_previous,
          size: AppSizes.iconStep,
          tooltip: t.previousAyah,
          onPressed: () => onControl(ReadingControlEnum.previousAyah),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              AppIconButton(
                icon: playing ? Icons.pause : Icons.play_arrow,
                tooltip: playing ? t.pause : t.play,
                prominent: true,
                onPressed: () => onControl(ReadingControlEnum.playPause),
              ),
              if (loading)
                IgnorePointer(
                  child: SizedBox.square(
                    dimension: AppSizes.play + AppSpacing.s,
                    child: CircularProgressIndicator(
                      strokeWidth: AppSizes.loadingStroke,
                      color: AppPalette.accent,
                      backgroundColor: AppPalette.line,
                    ),
                  ),
                ),
            ],
          ),
        ),
        AppIconButton(
          icon: Icons.skip_next,
          size: AppSizes.iconStep,
          tooltip: t.nextAyah,
          onPressed: () => onControl(ReadingControlEnum.nextAyah),
        ),
        const SizedBox(width: AppSpacing.m),
        AppIconButton(
          icon: repeat == RepeatModeEnum.ayah ? Icons.repeat_one : Icons.repeat,
          size: AppSizes.iconControl,
          tooltip: t.listening,
          color: repeat == RepeatModeEnum.ayah || repeat == RepeatModeEnum.range
              ? AppPalette.accent
              : repeat == RepeatModeEnum.off
              ? AppPalette.muted
              : null,
          onPressed: onListening,
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s,
        vertical: AppSpacing.xxs,
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: boxed
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppPalette.photoBox,
                    borderRadius: BorderRadius.circular(AppRadii.panel),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s,
                    ),
                    child: buttons,
                  ),
                )
              : buttons,
        ),
      ),
    );
  }
}
