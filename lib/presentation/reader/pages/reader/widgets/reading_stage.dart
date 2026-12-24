import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/domain/quran/enums/reading_control_enum.dart';
import 'package:quran_app/domain/quran/enums/reading_notice_enum.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/values/app_theme.dart';
import 'package:quran_app/presentation/reader/pages/reader/widgets/reading_controls.dart';
import 'package:quran_app/presentation/reader/pages/reader/widgets/reading_idle.dart';
import 'package:quran_app/presentation/reader/pages/reader/widgets/reading_place.dart';
import 'package:quran_sync/quran_sync.dart';

/// The reader over the one bar. The text gets all the height there is: in a
/// wide window (the car, a phone on its side) the surah and its Arabic name
/// stand in the bar's free ends; in a narrow one the reader draws them as a
/// line under the text. Without a photo's box, which has its own margin, the
/// text stands further from the edges.
class ReadingStage extends StatefulWidget {
  const ReadingStage({
    required this.state,
    required this.onMenu,
    required this.onListening,
    super.key,
  });

  final ReaderReadyState state;
  final VoidCallback onMenu;
  final VoidCallback onListening;

  @override
  State<ReadingStage> createState() => _ReadingStageState();
}

class _ReadingStageState extends State<ReadingStage> {
  final ValueNotifier<(int, int)> _page = ValueNotifier<(int, int)>((
    ValueConstants.one,
    ValueConstants.one,
  ));

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ReaderReadyState s = widget.state;
    final bool wide = MediaQuery.sizeOf(context).width >= AppSizes.expanded;
    final bool photo = s.photo != null;
    final Widget controls = ReadingControls(
      boxed: photo,
      playing: s.playing,
      loading: s.notice == ReadingNoticeEnum.loading,
      repeat: s.settings.repeat,
      onControl: (ReadingControlEnum c) =>
          context.read<ReaderCubit>().control(c),
      onMenu: widget.onMenu,
      onListening: widget.onListening,
    );
    return Column(
      children: <Widget>[
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: photo ? AppSpacing.l : AppSpacing.xl,
            ),
            child: QuranReaderView(
              text: s.text,
              position: s.position,
              lang: s.quranLang,
              style: AppTheme.reader(s.settings, header: !wide),
              page: _page,
              idle: ReadingIdle(boxed: photo),
            ),
          ),
        ),
        if (wide)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: ReadingPlace(state: s, page: _page),
                ),
                controls,
                Expanded(
                  child: ReadingPlace(state: s, page: _page, arabic: true),
                ),
              ],
            ),
          )
        else
          controls,
      ],
    );
  }
}
