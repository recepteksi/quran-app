import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/core/constants/char_constants.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';
import 'package:quran_app/presentation/base/ui/widgets/app_bar/app_app_bar.dart';
import 'package:quran_app/presentation/base/ui/widgets/scaffold/app_scaffold.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';
import 'package:quran_app/presentation/reader/pages/picker/widgets/ayah_dialog.dart';
import 'package:quran_app/presentation/reader/pages/picker/widgets/choice_grid.dart';
import 'package:quran_app/presentation/reader/pages/picker/widgets/section_title.dart';

/// The reader's passages (or a note that there are none), then the surahs;
/// a surah asks which ayah to start at. A choice goes straight back to the
/// reading page; the reading starts there (it does not wait for the audio).
/// When a surah is being read, the list opens with its row in the middle
/// (the grid's columns worked out as `SliverGrid` does).
class PickerBody extends StatefulWidget {
  const PickerBody({required this.state, super.key});

  final ReaderReadyState state;

  @override
  State<PickerBody> createState() => _PickerBodyState();
}

class _PickerBodyState extends State<PickerBody> {
  final ScrollController _scroll = ScrollController();
  final GlobalKey _surahs = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.state.whole) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showCurrent());
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _showCurrent() {
    final RenderObject? grid = _surahs.currentContext?.findRenderObject();
    if (!_scroll.hasClients || grid is! RenderSliver) return;
    final SliverConstraints c = grid.constraints;
    final double inner = c.crossAxisExtent - AppSpacing.m * ValueConstants.two;
    final int columns = math.max(
      ValueConstants.one,
      (inner / (AppSizes.tileMaxWidth + AppSpacing.s)).ceil(),
    );
    final int row =
        (widget.state.selectedSurah - ValueConstants.one) ~/ columns;
    final ScrollPosition p = _scroll.position;
    final double top =
        c.precedingScrollExtent +
        row * (AppSizes.touch + AppSpacing.s) -
        (p.viewportDimension - AppSizes.touch) / ValueConstants.two;
    _scroll.jumpTo(top.clamp(p.minScrollExtent, p.maxScrollExtent));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations t = AppLocalizations.of(context);
    final ReaderCubit cubit = context.read<ReaderCubit>();
    final ReaderReadyState s = widget.state;
    void back() => Navigator.of(context).pop();
    return AppScaffold(
      appBar: AppAppBar(title: t.chooseReading),
      body: CustomScrollView(
        controller: _scroll,
        slivers: <Widget>[
          SectionTitle(text: t.passages),
          if (s.passages.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
              sliver: SliverToBoxAdapter(
                child: AppText(
                  t.noPassages(s.readerName),
                  style: const TextStyle(color: AppPalette.muted),
                ),
              ),
            )
          else
            ChoiceGrid(
              labels: s.passages,
              selected: s.selectedPassage,
              onTap: (int i) {
                unawaited(cubit.choosePassage(i));
                back();
              },
            ),
          SectionTitle(text: t.surahs),
          ChoiceGrid(
            key: _surahs,
            labels: <String>[
              for (int i = ValueConstants.zero; i < s.surahNames.length; i++)
                '${i + ValueConstants.one}${CharConstants.dot}${CharConstants.space}${s.surahNames[i]}',
            ],
            selected: s.whole
                ? s.selectedSurah - ValueConstants.one
                : ValueConstants.minusOne,
            onTap: (int i) async {
              final int surah = i + ValueConstants.one;
              final int? ayah = await AyahDialog.show(
                context,
                title: t.chooseAyah(s.surahNames[i]),
                count: s.ayahCount(surah),
              );
              if (ayah == null || !context.mounted) return;
              unawaited(cubit.chooseWhole(surah, ayah: ayah));
              back();
            },
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.l)),
        ],
      ),
    );
  }
}
