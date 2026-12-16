import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/core/constants/app_version.dart';
import 'package:quran_app/domain/background/read_models/background_images_read_model.dart';
import 'package:quran_app/domain/settings/enums/app_language_enum.dart';
import 'package:quran_app/domain/settings/enums/reader_background_enum.dart';
import 'package:quran_app/domain/settings/enums/reader_colors_enum.dart';
import 'package:quran_app/domain/settings/read_models/app_settings_read_model.dart';
import 'package:quran_app/domain/settings/rules/settings_rules.dart';
import 'package:quran_app/domain/update/read_models/update_check_read_model.dart';
import 'package:quran_app/presentation/base/ui/values/app_button_kind_enum.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/background_copy.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/colors_copy.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/update_copy.dart';
import 'package:quran_app/presentation/base/ui/widgets/app_bar/app_app_bar.dart';
import 'package:quran_app/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:quran_app/presentation/base/ui/widgets/canvas/app_background.dart';
import 'package:quran_app/presentation/base/ui/widgets/canvas/photo_backdrop.dart';
import 'package:quran_app/presentation/base/ui/widgets/scaffold/app_scaffold.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';
import 'package:quran_app/presentation/base/ui/widgets/tiles/app_picture_tile.dart';
import 'package:quran_app/presentation/reader/pages/photos/photos_page.dart';
import 'package:quran_app/presentation/reader/pages/settings/modal_bottom_sheet/translation_sheet.dart';
import 'package:quran_app/presentation/reader/pages/settings/widgets/auto_start_section.dart';
import 'package:quran_app/presentation/reader/pages/settings/widgets/text_size_section.dart';
import 'package:quran_app/presentation/reader/pages/settings/widgets/theme_tile.dart';

/// The language (texts, surah names, meal); the look (colour theme as on
/// Prayer Times TV, background with a picture of each, the last one a photo
/// from the site (its own page), text sizes with a preview, meal and which
/// translation it is (a sheet of quran.com's), word highlight); the
/// on Android, opening by itself when the car starts (off by default); the
/// update check where the app can update itself; the version and credits.
/// Never wider than `AppSizes.contentMaxWidth`; choice grids take as many
/// columns as the width allows.
class SettingsBody extends StatelessWidget {
  const SettingsBody({required this.state, super.key});

  final ReaderReadyState state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations t = AppLocalizations.of(context);
    final ReaderCubit cubit = context.read<ReaderCubit>();
    final AppSettingsReadModel s = state.settings;
    const TextStyle muted = TextStyle(color: AppPalette.muted);
    return AppScaffold(
      appBar: AppAppBar(title: t.settings),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.contentMaxWidth),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.l),
            children: <Widget>[
              _title(t.language),
              SegmentedButton<AppLanguageEnum>(
                segments: <ButtonSegment<AppLanguageEnum>>[
                  ButtonSegment<AppLanguageEnum>(
                    value: AppLanguageEnum.tr,
                    label: AppText(t.langTurkish),
                  ),
                  ButtonSegment<AppLanguageEnum>(
                    value: AppLanguageEnum.en,
                    label: AppText(t.langEnglish),
                  ),
                ],
                selected: <AppLanguageEnum>{state.language},
                onSelectionChanged: (Set<AppLanguageEnum> v) =>
                    cubit.chooseLanguage(v.first),
              ),
              _title(t.colorsTheme),
              _grid(<Widget>[
                for (final ReaderColorsEnum c in ReaderColorsEnum.values)
                  ThemeTile(
                    label: colorsCopy(t, c),
                    accent: AppPalette.themes[c]!.$1,
                    ground: AppPalette.groundOf(c),
                    selected: c == s.colors,
                    onTap: () => cubit.setLook(colors: c),
                  ),
              ]),
              _title(t.background),
              _grid(height: AppSizes.previewTile, <Widget>[
                for (final ReaderBackgroundEnum b
                    in ReaderBackgroundEnum.values)
                  AppPictureTile(
                    picture: AppBackground(
                      background: b,
                      child: const SizedBox.expand(),
                    ),
                    label: backgroundCopy(t, b),
                    selected: b == s.background && !s.hasPhoto,
                    onTap: () => cubit.setLook(background: b),
                  ),
                AppPictureTile(
                  picture: switch (state.photo) {
                    final BackgroundImagesReadModel p => PhotoBackdrop(
                      photo: p,
                      child: const SizedBox.expand(),
                    ),
                    null => const ColoredBox(
                      color: AppPalette.photoShade,
                      child: Center(child: Icon(Icons.photo_outlined)),
                    ),
                  },
                  label: t.photos,
                  selected: s.hasPhoto,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const PhotosPage()),
                  ),
                ),
              ]),
              _title(t.textSize),
              TextSizeSection(
                mealScale: s.mealScale,
                arabicScale: s.arabicScale,
                onMealScale: (double v) => cubit.setLook(mealScale: v),
                onArabicScale: (double v) => cubit.setLook(arabicScale: v),
              ),
              const SizedBox(height: AppSpacing.s),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: AppText(t.showMeal),
                subtitle: AppText(t.showMealHint, style: muted),
                value: s.showMeal,
                onChanged: (bool v) => cubit.setLook(showMeal: v),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                minTileHeight: AppSizes.touch,
                enabled: s.showMeal,
                title: AppText(t.translation),
                subtitle: AppText(
                  s.translation == SettingsRules.bundledMeal ||
                          s.translationName.isEmpty
                      ? t.builtInMeal
                      : s.translationName,
                  style: muted,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => TranslationSheet.show(context),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: AppText(t.followWords),
                subtitle: AppText(t.followWordsHint, style: muted),
                value: s.followWords,
                onChanged: (bool v) => cubit.setLook(followWords: v),
              ),
              if (state.autoStartSupported) ...<Widget>[
                _title(t.car),
                AutoStartSection(autoStart: state.autoStart),
              ],
              if (state.updateSupported) ...<Widget>[
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: state.checking ? t.checking : t.checkUpdate,
                  kind: AppButtonKindEnum.tonal,
                  onPressed: state.checking ? null : cubit.checkUpdate,
                ),
                if (state.update case final UpdateCheckReadModel u)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s),
                    child: AppText(updateCopy(t, u), style: muted),
                  ),
              ],
              const SizedBox(height: AppSpacing.xl),
              AppText(t.version(appVersion), style: muted),
              const SizedBox(height: AppSpacing.s),
              AppText(
                t.credits,
                style: const TextStyle(
                  color: AppPalette.muted,
                  fontSize: AppSizes.textCaption,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _title(String text) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xl, bottom: AppSpacing.s),
    child: AppText(text, style: TextStyle(color: AppPalette.accent)),
  );

  static Widget _grid(List<Widget> tiles, {double height = AppSizes.touch}) =>
      GridView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: AppSizes.swatchMaxWidth,
          mainAxisExtent: height,
          crossAxisSpacing: AppSpacing.s,
          mainAxisSpacing: AppSpacing.s,
        ),
        children: tiles,
      );
}
