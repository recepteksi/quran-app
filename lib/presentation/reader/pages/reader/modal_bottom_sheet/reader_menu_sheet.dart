import 'package:material_ui/material_ui.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';

/// The bottom bar's menu button: what is read ([title]) and by whom
/// ([reader]) on top, then the ways to choose the reading, the reader, the
/// voice downloads, back to the section's start, and the settings. Keeps the
/// reading screen free of them (the owner, 2026-12-14: "make it simple").
/// Each row closes the sheet, then runs its action.
class ReaderMenuSheet extends StatelessWidget {
  const ReaderMenuSheet({
    required this.title,
    required this.reader,
    required this.onPick,
    required this.onReaders,
    required this.onVoices,
    required this.onRestart,
    required this.onSettings,
    super.key,
  });

  final String title;
  final String reader;
  final VoidCallback onPick;
  final VoidCallback onReaders;
  final VoidCallback onVoices;
  final VoidCallback onRestart;
  final VoidCallback onSettings;

  static Future<void> show(BuildContext context, ReaderMenuSheet sheet) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => sheet,
      );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations t = AppLocalizations.of(context);
    Widget row(IconData icon, String label, VoidCallback action) => ListTile(
      minTileHeight: AppSizes.touch,
      leading: Icon(icon, color: AppPalette.accent),
      title: AppText(label),
      onTap: () {
        Navigator.of(context).pop();
        action();
      },
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * AppSizes.sheetMaxHeight,
      ),
      child: ListView(
        shrinkWrap: true,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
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
                  ),
                ),
                AppText(
                  reader,
                  maxLines: ValueConstants.one,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppPalette.muted),
                ),
              ],
            ),
          ),
          row(Icons.menu_book_outlined, t.chooseReading, onPick),
          row(Icons.record_voice_over_outlined, t.readers, onReaders),
          row(Icons.download_outlined, t.voices, onVoices),
          row(Icons.replay, t.restart, onRestart),
          row(Icons.settings_outlined, t.settings, onSettings),
        ],
      ),
    );
  }
}
