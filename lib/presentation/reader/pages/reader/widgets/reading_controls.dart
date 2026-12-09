import 'package:material_ui/material_ui.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/domain/quran/enums/reading_control_enum.dart';
import 'package:quran_app/domain/quran/enums/reading_speed_enum.dart';
import 'package:quran_app/domain/quran/enums/repeat_mode_enum.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';
import 'package:quran_app/presentation/base/ui/widgets/buttons/app_icon_button.dart';
import 'package:quran_app/presentation/reader/pages/reader/widgets/speed_button.dart';

/// From the start, previous ayah, play/pause, next ayah, the [speed] (shown
/// as "1×", gold when not 1×; a tap opens the speeds to choose from), and the
/// listening options: their icon shows the [repeat] mode, gold while an
/// ayah or range repeats. On a narrow phone the row shrinks a little to fit.
/// While the audio [loading], a gold ring turns around play/pause.
/// On a wide screen (from [AppSizes.wideFrom]) the volume is beside them.
class ReadingControls extends StatelessWidget {
  const ReadingControls({
    required this.playing,
    required this.loading,
    required this.volume,
    required this.speed,
    required this.repeat,
    required this.onControl,
    required this.onVolume,
    required this.onSpeed,
    required this.onListening,
    super.key,
  });

  final bool playing;
  final bool loading;
  final double volume;
  final ReadingSpeedEnum speed;
  final RepeatModeEnum repeat;
  final ValueChanged<ReadingControlEnum> onControl;
  final ValueChanged<double> onVolume;
  final ValueChanged<ReadingSpeedEnum> onSpeed;
  final VoidCallback onListening;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations t = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final bool wide = box.maxWidth >= AppSizes.wideFrom;
        final Widget buttons = Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppIconButton(
              icon: Icons.replay,
              size: AppSizes.iconControl,
              tooltip: t.restart,
              onPressed: () => onControl(ReadingControlEnum.restart),
            ),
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
            SpeedButton(speed: speed, onSpeed: onSpeed),
            AppIconButton(
              icon: repeat == RepeatModeEnum.ayah
                  ? Icons.repeat_one
                  : Icons.repeat,
              size: AppSizes.iconControl,
              tooltip: t.listening,
              color:
                  repeat == RepeatModeEnum.ayah ||
                      repeat == RepeatModeEnum.range
                  ? AppPalette.accent
                  : repeat == RepeatModeEnum.off
                  ? AppPalette.muted
                  : null,
              onPressed: onListening,
            ),
          ],
        );
        return DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppPalette.line)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s,
              vertical: AppSpacing.xs,
            ),
            child: wide
                ? Row(
                    children: <Widget>[
                      const Spacer(),
                      buttons,
                      Expanded(
                        child: Row(
                          children: <Widget>[
                            const SizedBox(width: AppSpacing.l),
                            Icon(
                              volume == ValueConstants.zeroDouble
                                  ? Icons.volume_off
                                  : Icons.volume_up,
                              size: AppSizes.iconControl,
                              color: AppPalette.muted,
                            ),
                            Expanded(
                              child: Semantics(
                                label: t.volume,
                                child: Slider(
                                  value: volume,
                                  onChanged: onVolume,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Center(
                    child: FittedBox(fit: BoxFit.scaleDown, child: buttons),
                  ),
          ),
        );
      },
    );
  }
}
