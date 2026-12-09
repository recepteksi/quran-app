import 'package:material_ui/material_ui.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_radii.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';
import 'package:quran_app/presentation/base/ui/widgets/buttons/app_icon_button.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';

/// What is read ([title], tap to choose) and by whom ([reader]), then the
/// ways to the reader list, the voices and the settings.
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
          AppIconButton(
            icon: Icons.menu_book_outlined,
            tooltip: t.chooseReading,
            onPressed: onPick,
          ),
          AppIconButton(
            icon: Icons.record_voice_over_outlined,
            tooltip: t.readers,
            onPressed: onReaders,
          ),
          AppIconButton(
            icon: Icons.download_outlined,
            tooltip: t.voices,
            onPressed: onVoices,
          ),
          AppIconButton(
            icon: Icons.settings_outlined,
            tooltip: t.settings,
            onPressed: onSettings,
          ),
        ],
      ),
    );
  }
}
