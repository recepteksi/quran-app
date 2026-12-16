import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_radii.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';
import 'package:quran_sync/quran_sync.dart';

/// Where the reading is, at one end of the bar: the surah and ayah (with
/// the [page] of a long ayah) at the start, or the surah's [arabic] name at the
/// end. Over a photo on its own see-through box, like the bar.
class ReadingPlace extends StatelessWidget {
  const ReadingPlace({
    required this.state,
    required this.page,
    super.key,
    this.arabic = false,
  });

  final ReaderReadyState state;
  final ValueNotifier<(int, int)> page;
  final bool arabic;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge(<Listenable>[state.position, page]),
    builder: (BuildContext context, _) {
      final ReadingPosition? at = state.position.value;
      if (at == null) return const SizedBox.shrink();
      final AppLocalizations t = AppLocalizations.of(context);
      final SurahInfo surah = state.text.surah(at.surah);
      final String name = surah.name(state.quranLang);
      final (int shown, int pages) = page.value;
      final Widget label = AppText(
        arabic
            ? surah.arabic
            : at.basmala
            ? name
            : pages > ValueConstants.one
            ? t.placePaged(name, at.ayah, shown, pages)
            : t.place(name, at.ayah),
        maxLines: ValueConstants.one,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: arabic ? AppPalette.muted : AppPalette.accent,
          fontSize: AppSizes.textTitle,
        ),
      );
      return Align(
        alignment: arabic
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: state.photo == null
            ? label
            : DecoratedBox(
                decoration: BoxDecoration(
                  color: AppPalette.photoBox,
                  borderRadius: BorderRadius.circular(AppRadii.panel),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.m,
                    vertical: AppSpacing.xs,
                  ),
                  child: label,
                ),
              ),
      );
    },
  );
}
