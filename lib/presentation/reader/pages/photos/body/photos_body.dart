import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/domain/background/enums/background_category_enum.dart';
import 'package:quran_app/domain/background/read_models/background_download_read_model.dart';
import 'package:quran_app/domain/background/read_models/background_option_read_model.dart';
import 'package:quran_app/domain/settings/enums/app_language_enum.dart';
import 'package:quran_app/presentation/base/ui/values/app_button_kind_enum.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/photo_category_copy.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/photo_download_copy.dart';
import 'package:quran_app/presentation/base/ui/widgets/app_bar/app_app_bar.dart';
import 'package:quran_app/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:quran_app/presentation/base/ui/widgets/scaffold/app_scaffold.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';
import 'package:quran_app/presentation/reader/pages/photos/widgets/photo_grid.dart';
import 'package:quran_app/presentation/reader/pages/photos/widgets/photo_section_title.dart';
import 'package:quran_app/presentation/reader/pages/photos/widgets/photo_tile.dart';

/// What the photos are and how many are on the device, "No photo", then the site's photos grouped by
/// subject (a note while the list loads or when it needs the internet), a
/// line when the last download failed, "Update photos" and "Delete downloaded
/// backgrounds". The page shows the chosen photo behind it.
class PhotosBody extends StatelessWidget {
  const PhotosBody({required this.state, super.key});

  final ReaderReadyState state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations t = AppLocalizations.of(context);
    final ReaderCubit cubit = context.read<ReaderCubit>();
    final Map<String, Uint8List> previews = cubit.photoPreviews;
    final String inUse = state.settings.photo;
    final bool busy = state.photoSaving != null;
    final bool tr = state.language == AppLanguageEnum.tr;
    const TextStyle muted = TextStyle(color: AppPalette.muted);
    final List<BackgroundOptionReadModel> all = state.photoChoices;
    String name(BackgroundOptionReadModel o) => tr ? o.nameTr : o.nameEn;
    final String? failed = state.photoFailed;
    final List<BackgroundOptionReadModel> failedOne =
        <BackgroundOptionReadModel>[
          for (final BackgroundOptionReadModel o in all)
            if (o.id == failed) o,
        ];
    return AppScaffold(
      appBar: AppAppBar(title: t.photosTitle),
      background: state.settings.background,
      photo: state.photo,
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.contentMaxWidth),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.l),
            children: <Widget>[
              AppText(t.photosHelp, style: muted),
              if (state.photoDownload case final BackgroundDownloadReadModel d)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s),
                  child: AppText(
                    photoDownloadCopy(t, d),
                    style: TextStyle(color: AppPalette.accent),
                  ),
                ),
              const SizedBox(height: AppSpacing.m),
              PhotoGrid(
                tiles: <Widget>[
                  PhotoTile(
                    preview: null,
                    label: t.photoNone,
                    selected: inUse.isEmpty,
                    busy: false,
                    onTap: busy ? null : () => cubit.choosePhoto(null),
                  ),
                ],
              ),
              if (all.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.l),
                  child: AppText(
                    state.photoListLoading ? t.photosLoading : t.photosOffline,
                    style: muted,
                  ),
                ),
              for (final BackgroundCategoryEnum c
                  in BackgroundCategoryEnum.values)
                if (all.any(
                  (BackgroundOptionReadModel o) => o.category == c,
                )) ...<Widget>[
                  PhotoSectionTitle(text: photoCategoryCopy(t, c)),
                  PhotoGrid(
                    tiles: <Widget>[
                      for (final BackgroundOptionReadModel o in all)
                        if (o.category == c)
                          PhotoTile(
                            preview: previews[o.id],
                            label: name(o),
                            selected: o.id == inUse,
                            busy: o.id == state.photoSaving,
                            onTap: busy ? null : () => cubit.choosePhoto(o),
                          ),
                    ],
                  ),
                ],
              for (final BackgroundOptionReadModel o in failedOne)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.m),
                  child: AppText(
                    t.photoFailed(name(o)),
                    style: TextStyle(color: AppPalette.accent),
                  ),
                ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: t.photosUpdate,
                kind: AppButtonKindEnum.tonal,
                onPressed: busy || state.photoListLoading
                    ? null
                    : cubit.updatePhotos,
              ),
              const SizedBox(height: AppSpacing.s),
              AppButton(
                label: t.photosClear,
                kind: AppButtonKindEnum.tonal,
                onPressed: busy ? null : cubit.clearPhotos,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
