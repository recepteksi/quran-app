import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/core/constants/char_constants.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/domain/quran/read_models/search_result_read_model.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';
import 'package:quran_app/presentation/base/ui/widgets/app_bar/app_app_bar.dart';
import 'package:quran_app/presentation/base/ui/widgets/scaffold/app_scaffold.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';
import 'package:quran_app/presentation/reader/pages/picker/widgets/ayah_dialog.dart';
import 'package:quran_app/presentation/reader/pages/picker/widgets/choice_grid.dart';
import 'package:quran_app/presentation/reader/pages/picker/widgets/search_field.dart';
import 'package:quran_app/presentation/reader/pages/picker/widgets/search_results.dart';
import 'package:quran_app/presentation/reader/pages/picker/widgets/section_title.dart';
import 'package:quran_sync/quran_sync.dart';

/// The reader's passages (or a note that there are none), then the surahs;
/// a surah asks which ayah to start at. A choice goes straight back to the
/// reading page; the reading starts there (it does not wait for the audio).
/// When the whole Quran is being read, the list opens with the chosen row in
/// the middle — the juz it was started at from the juz list, else the surah
/// being read — marked (the grid's columns worked out as `SliverGrid` does). A search box on
/// top finds ayahs by their words; while it holds text only the results
/// show, and a result reads from that ayah. The juz list starts the whole
/// Quran at a juz. Typing takes the list back to the top, where the
/// results start.
class PickerBody extends StatefulWidget {
  const PickerBody({required this.state, super.key});

  final ReaderReadyState state;

  @override
  State<PickerBody> createState() => _PickerBodyState();
}

class _PickerBodyState extends State<PickerBody> {
  final ScrollController _scroll = ScrollController();
  final GlobalKey _surahs = GlobalKey();
  final GlobalKey _juzs = GlobalKey();

  int get _juz =>
      widget.state.whole ? widget.state.settings.juz : ValueConstants.zero;

  @override
  void initState() {
    super.initState();
    final ReaderCubit cubit = context.read<ReaderCubit>();
    if (widget.state.searchQuery.isNotEmpty) {
      unawaited(cubit.search(CharConstants.empty));
    }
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
    final bool byJuz = _juz > ValueConstants.zero;
    final RenderObject? grid = (byJuz ? _juzs : _surahs).currentContext
        ?.findRenderObject();
    if (!_scroll.hasClients || grid is! RenderSliver) return;
    final SliverConstraints c = grid.constraints;
    final double inner = c.crossAxisExtent - AppSpacing.m * ValueConstants.two;
    final int columns = math.max(
      ValueConstants.one,
      (inner / (AppSizes.tileMaxWidth + AppSpacing.s)).ceil(),
    );
    final int row =
        ((byJuz ? _juz : widget.state.selectedSurah) - ValueConstants.one) ~/
        columns;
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
          SearchField(
            hint: t.searchHint,
            clear: t.clearSearch,
            onChanged: (String query) {
              if (_scroll.hasClients) {
                _scroll.jumpTo(ValueConstants.zeroDouble);
              }
              unawaited(cubit.search(query));
            },
          ),
          if (s.searchQuery.trim().isNotEmpty)
            SearchResults(
              results: s.results,
              searching: s.searching,
              empty: t.noResults,
              onTap: (SearchResultReadModel r) {
                unawaited(cubit.chooseWhole(r.surah, ayah: r.ayah));
                back();
              },
            )
          else ...<Widget>[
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
            if (s.juzStarts.isNotEmpty) ...<Widget>[
              SectionTitle(text: t.juzs),
              ChoiceGrid(
                key: _juzs,
                labels: <String>[
                  for (int j = ValueConstants.one; j <= s.juzStarts.length; j++)
                    t.juzLabel(j),
                ],
                selected: _juz - ValueConstants.one,
                onTap: (int i) {
                  final AyahRef at = s.juzStarts[i];
                  unawaited(
                    cubit.chooseWhole(
                      at.surah,
                      ayah: at.ayah,
                      juz: i + ValueConstants.one,
                    ),
                  );
                  back();
                },
              ),
            ],
            SectionTitle(text: t.surahs),
            ChoiceGrid(
              key: _surahs,
              labels: <String>[
                for (int i = ValueConstants.zero; i < s.surahNames.length; i++)
                  '${i + ValueConstants.one}${CharConstants.dot}${CharConstants.space}${s.surahNames[i]}',
              ],
              selected: s.whole && _juz == ValueConstants.zero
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
          ],
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.l)),
        ],
      ),
    );
  }
}
