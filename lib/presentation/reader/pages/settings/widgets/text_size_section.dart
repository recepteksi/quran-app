import 'package:material_ui/material_ui.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/domain/settings/rules/settings_rules.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_radii.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';

/// The reading sizes: a preview (the basmala and its meal at the chosen
/// sizes), the [textScale] of all reading text and the [arabicScale] of the
/// Arabic beside the meal, each a slider over `SettingsRules.textScales`.
/// The preview's meal is drawn at the reader's share of the Arabic size, so
/// the two read about as large; the gap between them grows with the Arabic
/// (Amiri's marks reach far below the line).
class TextSizeSection extends StatelessWidget {
  const TextSizeSection({
    required this.textScale,
    required this.arabicScale,
    required this.onTextScale,
    required this.onArabicScale,
    super.key,
  });

  static const double _mealShare = .72;

  static const double _gapShare = .45;

  final double textScale;
  final double arabicScale;
  final ValueChanged<double> onTextScale;
  final ValueChanged<double> onArabicScale;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations t = AppLocalizations.of(context);
    final double size = AppSizes.previewArabic * textScale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppPalette.surface,
            borderRadius: BorderRadius.circular(AppRadii.tile),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AppText(
                  t.preview,
                  style: const TextStyle(
                    color: AppPalette.muted,
                    fontSize: AppSizes.textCaption,
                  ),
                ),
                const SizedBox(height: AppSpacing.s),
                AppText(
                  t.previewArabic,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppSizes.arabicFont,
                    package: AppSizes.arabicFontPackage,
                    fontSize: size * arabicScale,
                    height: AppSizes.arabicLineHeight,
                    color: AppPalette.ink,
                  ),
                ),
                SizedBox(height: size * arabicScale * _gapShare),
                AppText(
                  t.previewMeal,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: size * _mealShare,
                    color: AppPalette.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
        _slider(context, t.textSize, t.textSizeHint, textScale, onTextScale),
        _slider(
          context,
          t.arabicSize,
          t.arabicSizeHint,
          arabicScale,
          onArabicScale,
        ),
      ],
    );
  }

  static Widget _slider(
    BuildContext context,
    String title,
    String hint,
    double value,
    ValueChanged<double> onChanged,
  ) {
    final AppLocalizations t = AppLocalizations.of(context);
    const List<double> scales = SettingsRules.textScales;
    final int at = scales.indexOf(value);
    final String percent = t.textSizeValue(
      '${(value * SettingsRules.percent).round()}',
    );
    const TextStyle muted = TextStyle(color: AppPalette.muted);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: AppText(title)),
              AppText(percent, style: muted),
            ],
          ),
          AppText(
            hint,
            style: const TextStyle(
              color: AppPalette.muted,
              fontSize: AppSizes.textCaption,
            ),
          ),
          Slider(
            max: (scales.length - ValueConstants.one).toDouble(),
            divisions: scales.length - ValueConstants.one,
            value:
                (at < ValueConstants.zero
                        ? scales.indexOf(SettingsRules.normalTextScale)
                        : at)
                    .toDouble(),
            label: percent,
            onChanged: (double v) => onChanged(scales[v.round()]),
          ),
        ],
      ),
    );
  }
}
