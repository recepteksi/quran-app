import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/domain/quran/enums/reading_control_enum.dart';
import 'package:quran_app/domain/quran/enums/reading_notice_enum.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_radii.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/values/app_theme.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/notice_copy.dart';
import 'package:quran_app/presentation/base/ui/widgets/scaffold/app_scaffold.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';
import 'package:quran_app/presentation/reader/pages/picker/picker_page.dart';
import 'package:quran_app/presentation/reader/pages/reader/modal_bottom_sheet/listening_sheet.dart';
import 'package:quran_app/presentation/reader/pages/reader/modal_bottom_sheet/reader_menu_sheet.dart';
import 'package:quran_app/presentation/reader/pages/reader/modal_bottom_sheet/readers_sheet.dart';
import 'package:quran_app/presentation/reader/pages/reader/widgets/notice_line.dart';
import 'package:quran_app/presentation/reader/pages/reader/widgets/reading_controls.dart';
import 'package:quran_app/presentation/reader/pages/settings/settings_page.dart';
import 'package:quran_app/presentation/reader/pages/voices/voices_page.dart';
import 'package:quran_sync/quran_sync.dart';

/// The reading page's content: a notice line, the reader, and one bar at
/// the bottom (`ReadingControls`; everything else is behind its menu
/// button, the owner's "simple app", 2026-12-14). Keys: space or the media key = play/pause,
/// ← → = previous / next ayah. The chosen background fills the screen
/// behind it. Without the Quran text: a message only.
class ReaderBody extends StatelessWidget {
  const ReaderBody({required this.state, super.key});

  final ReaderState state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations t = AppLocalizations.of(context);
    final ReaderState s = state;
    if (s is! ReaderReadyState) {
      return AppScaffold(body: Center(child: AppText(t.noText)));
    }
    final ReaderCubit cubit = context.read<ReaderCubit>();
    void control(ReadingControlEnum c) => cubit.control(c);
    void open(Widget page) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page));
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.space): () =>
            control(ReadingControlEnum.playPause),
        const SingleActivator(LogicalKeyboardKey.mediaPlayPause): () =>
            control(ReadingControlEnum.playPause),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            control(ReadingControlEnum.previousAyah),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            control(ReadingControlEnum.nextAyah),
      },
      child: Focus(
        autofocus: true,
        child: AppScaffold(
          background: s.settings.background,
          photo: s.photo,
          body: Column(
            children: <Widget>[
              NoticeLine(text: noticeCopy(t, s.notice, s.standInName)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                  child: QuranReaderView(
                    text: s.text,
                    position: s.position,
                    lang: s.quranLang,
                    style: AppTheme.reader(s.settings, photo: s.photo != null),
                    idle: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: s.photo == null
                              ? AppPalette.none
                              : AppPalette.photoBox,
                          borderRadius: BorderRadius.circular(AppRadii.panel),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.m,
                            vertical: AppSpacing.s,
                          ),
                          child: AppText(
                            t.idle,
                            style: const TextStyle(color: AppPalette.muted),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              ReadingControls(
                boxed: s.photo != null,
                playing: s.playing,
                loading: s.notice == ReadingNoticeEnum.loading,
                repeat: s.settings.repeat,
                onControl: control,
                onMenu: () => ReaderMenuSheet.show(
                  context,
                  ReaderMenuSheet(
                    title: s.whole ? t.wholeFrom(s.title) : s.title,
                    reader: s.readerName,
                    onPick: () => open(const PickerPage()),
                    onReaders: () => ReadersSheet.show(context),
                    onVoices: () => open(const VoicesPage()),
                    onRestart: () => control(ReadingControlEnum.restart),
                    onSettings: () => open(const SettingsPage()),
                  ),
                ),
                onListening: () => ListeningSheet.show(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
