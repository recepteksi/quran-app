import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/domain/quran/enums/reading_speed_enum.dart';
import 'package:quran_app/domain/quran/enums/repeat_mode_enum.dart';
import 'package:quran_app/domain/settings/read_models/app_settings_read_model.dart';
import 'package:quran_app/domain/settings/rules/settings_rules.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/repeat_copy.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/repeat_hint_copy.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/speed_copy.dart';
import 'package:quran_app/presentation/base/ui/widgets/buttons/app_icon_button.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';
import 'package:quran_app/presentation/base/ui/widgets/tiles/app_choice_tile.dart';
import 'package:quran_sync/quran_sync.dart';

/// Volume, speed and the repeater, in one sheet. The repeater loops nothing, this
/// ayah (N times each, then the next: for memorising), a range of the
/// surah or passage being read (slider and one-ayah steps for long
/// surahs), or all of it; with a count and a silence before each repeat.
/// A new range starts at the ayah being read and takes a few more.
/// Width-capped by the theme, scrolls when the window is short.
class ListeningSheet extends StatefulWidget {
  const ListeningSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => BlocProvider<ReaderCubit>.value(
      value: context.read<ReaderCubit>(),
      child: const ListeningSheet(),
    ),
  );

  @override
  State<ListeningSheet> createState() => _ListeningSheetState();
}

class _ListeningSheetState extends State<ListeningSheet> {
  RangeValues? _drag;

  @override
  Widget build(BuildContext context) => BlocBuilder<ReaderCubit, ReaderState>(
    builder: (BuildContext context, ReaderState state) {
      if (state is! ReaderReadyState) return const SizedBox.shrink();
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight:
              MediaQuery.sizeOf(context).height * AppSizes.sheetMaxHeight,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: _content(context, state),
        ),
      );
    },
  );

  Widget _content(BuildContext context, ReaderReadyState state) {
    final AppLocalizations t = AppLocalizations.of(context);
    final ReaderCubit cubit = context.read<ReaderCubit>();
    final AppSettingsReadModel s = state.settings;
    final RepeatModeEnum mode = s.repeat;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: AppText(
                t.listening,
                style: const TextStyle(
                  color: AppPalette.ink,
                  fontSize: AppSizes.textTitle,
                ),
              ),
            ),
            AppIconButton(
              icon: Icons.close,
              tooltip: t.close,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        _title(t.volume),
        Row(
          children: <Widget>[
            Icon(
              state.volume == ValueConstants.zeroDouble
                  ? Icons.volume_off
                  : Icons.volume_up,
              size: AppSizes.iconControl,
              color: AppPalette.muted,
            ),
            Expanded(
              child: Semantics(
                label: t.volume,
                child: Slider(value: state.volume, onChanged: cubit.setVolume),
              ),
            ),
          ],
        ),
        _title(t.speed),
        Row(
          children: <Widget>[
            for (final ReadingSpeedEnum v in ReadingSpeedEnum.values)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxs,
                  ),
                  child: SizedBox(
                    height: AppSizes.touch,
                    child: AppChoiceTile(
                      label: speedCopy(t, v),
                      selected: v == s.speed,
                      centered: true,
                      onTap: () => cubit.setSpeed(v),
                    ),
                  ),
                ),
              ),
          ],
        ),
        _title(t.repeat),
        for (final RepeatModeEnum m in RepeatModeEnum.values)
          ListTile(
            minTileHeight: AppSizes.touch,
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              m == mode ? Icons.radio_button_checked : Icons.radio_button_off,
              color: m == mode ? AppPalette.accent : AppPalette.muted,
            ),
            title: AppText(repeatCopy(t, m)),
            subtitle: AppText(
              repeatHintCopy(t, m),
              style: const TextStyle(color: AppPalette.muted),
            ),
            onTap: () => _choose(cubit, state, m),
          ),
        if (mode == RepeatModeEnum.range) _range(context, state),
        if (mode != RepeatModeEnum.off) ...<Widget>[
          _title(t.repeatTimes),
          _options<int>(
            SettingsRules.repeatTimes,
            s.repeatTimes,
            (int n) => n == SettingsRules.endless
                ? t.repeatEndless
                : t.repeatTimesValue('$n'),
            (int n) => cubit.setRepeat(times: n),
          ),
        ],
        if (mode == RepeatModeEnum.ayah ||
            mode == RepeatModeEnum.range) ...<Widget>[
          _title(t.repeatGap),
          _options<int>(
            SettingsRules.repeatGaps,
            s.repeatGap,
            (int n) => n == SettingsRules.noGap
                ? t.repeatGapNone
                : t.repeatGapValue('$n'),
            (int n) => cubit.setRepeat(gap: n),
          ),
        ],
      ],
    );
  }

  void _choose(ReaderCubit cubit, ReaderReadyState state, RepeatModeEnum m) {
    final AyahRange? r = state.range;
    if (m != RepeatModeEnum.range || r == null) {
      cubit.setRepeat(mode: m);
      return;
    }
    final int from = (state.position.value?.ayah ?? r.from).clamp(r.from, r.to);
    cubit.setRepeat(
      mode: m,
      from: from,
      to: math.min(from + SettingsRules.rangeExtra, r.to),
    );
  }

  Widget _range(BuildContext context, ReaderReadyState state) {
    final AppLocalizations t = AppLocalizations.of(context);
    final ReaderCubit cubit = context.read<ReaderCubit>();
    final AyahRange? r = state.range;
    if (r == null || r.from == r.to) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
        child: AppText(
          t.repeatRangeIdle,
          style: const TextStyle(color: AppPalette.muted),
        ),
      );
    }
    final AppSettingsReadModel s = state.settings;
    final bool here = s.repeatSurah == r.surah;
    final int from = here ? s.repeatFrom.clamp(r.from, r.to) : r.from;
    final int to = here ? s.repeatTo.clamp(from, r.to) : from;
    final RangeValues v = _drag ?? RangeValues(from.toDouble(), to.toDouble());
    void set(int a, int b) {
      final int start = a.clamp(r.from, r.to);
      cubit.setRepeat(from: start, to: b.clamp(start, r.to));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppText(
          t.repeatRangeValue('${v.start.round()}', '${v.end.round()}'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppPalette.accent,
            fontSize: AppSizes.textBody,
          ),
        ),
        RangeSlider(
          min: r.from.toDouble(),
          max: r.to.toDouble(),
          divisions: r.to - r.from,
          values: v,
          onChanged: (RangeValues x) => setState(() => _drag = x),
          onChangeEnd: (RangeValues x) {
            setState(() => _drag = null);
            set(x.start.round(), x.end.round());
          },
        ),
        Row(
          children: <Widget>[
            AppIconButton(
              icon: Icons.remove,
              tooltip: t.rangeStartEarlier,
              onPressed: () => set(from - ValueConstants.one, to),
            ),
            AppIconButton(
              icon: Icons.add,
              tooltip: t.rangeStartLater,
              onPressed: () => set(from + ValueConstants.one, to),
            ),
            const Spacer(),
            AppIconButton(
              icon: Icons.remove,
              tooltip: t.rangeEndEarlier,
              onPressed: () => set(from, to - ValueConstants.one),
            ),
            AppIconButton(
              icon: Icons.add,
              tooltip: t.rangeEndLater,
              onPressed: () => set(from, to + ValueConstants.one),
            ),
          ],
        ),
      ],
    );
  }

  static Widget _title(String text) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.l, bottom: AppSpacing.s),
    child: AppText(
      text,
      style: TextStyle(color: AppPalette.accent, fontSize: AppSizes.textBody),
    ),
  );

  static Widget _options<T>(
    List<T> values,
    T selected,
    String Function(T) label,
    ValueChanged<T> onTap,
  ) => Wrap(
    spacing: AppSpacing.s,
    runSpacing: AppSpacing.s,
    children: <Widget>[
      for (final T v in values)
        SizedBox(
          width: AppSizes.optionWidth,
          height: AppSizes.touch,
          child: AppChoiceTile(
            label: label(v),
            selected: v == selected,
            centered: true,
            onTap: () => onTap(v),
          ),
        ),
    ],
  );
}
