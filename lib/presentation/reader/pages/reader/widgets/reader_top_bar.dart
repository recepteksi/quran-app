import 'package:material_ui/material_ui.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_radii.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';
import 'package:quran_app/presentation/reader/pages/reader/widgets/bar_button.dart';

/// What is read ([title], tap to choose) and by whom ([reader]), then the
/// ways to the reader list, the voices and the settings: named buttons from
/// [AppSizes.wideFrom] wide, icons alone on a narrow phone.
class ReaderTopBar extends StatelessWidget {
  const ReaderTopBar({
    required this.title,
    required this.reader,
    required this.onPick,
    required this.onReaders,
    required this.onVoices,
    required this.onSettings,
    super.key,
  });

  final String title;
  final String reader;
  final VoidCallback onPick;
  final VoidCallback onReaders;
  final VoidCallback onVoices;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations t = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final bool labelled = box.maxWidth >= AppSizes.wideFrom;
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s,
            AppSpacing.xxs,
            AppSpacing.xxs,
            ValueConstants.zeroDouble,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: InkWell(
                  onTap: onPick,
                  borderRadius: BorderRadius.circular(AppRadii.tile),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s,
                      vertical: AppSpacing.xs,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        AppText(
                          title,
                          maxLines: ValueConstants.one,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppPalette.accent,
                            fontSize: AppSizes.textTitle,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        AppText(
                          reader,
                          maxLines: ValueConstants.one,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppPalette.muted,
                            fontSize: AppSizes.textBody,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              BarButton(
                icon: Icons.menu_book_outlined,
                label: t.barRead,
                tooltip: t.chooseReading,
                labelled: labelled,
                onPressed: onPick,
              ),
              BarButton(
                icon: Icons.record_voice_over_outlined,
                label: t.barReader,
                tooltip: t.readers,
                labelled: labelled,
                onPressed: onReaders,
              ),
              BarButton(
                icon: Icons.download_outlined,
                label: t.barDownloads,
                tooltip: t.voices,
                labelled: labelled,
                onPressed: onVoices,
              ),
              BarButton(
                icon: Icons.settings_outlined,
                label: t.barSettings,
                tooltip: t.settings,
                labelled: labelled,
                onPressed: onSettings,
              ),
            ],
          ),
        );
      },
    );
  }
}
