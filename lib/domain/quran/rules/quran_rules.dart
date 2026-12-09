import 'package:quran_app/core/constants/char_constants.dart';
import 'package:quran_sync/quran_sync.dart';

/// The Quran feature's numbers and its passage rules.
///
/// [recordedPassages] is a reader's passage list: one passage per passage
/// recording (an aşr), its clips sharing the recording's name, in Mushaf
/// order; a reader without such recordings has none. [passageLabel] names a
/// passage as the pages show it: "Bakara 1-5", "İsrâ 31-40, 78-84",
/// "Fâtiha 5-7 · Bakara 1-20", "Cuma" (a whole surah by its name alone).
/// [downloadOrder] downloads from the surah being read to the end, then from
/// the start. [searchLimit] caps a search's results; [noJuz] is the juz
/// count when the divisions could not be loaded. [ownCopies] are the
/// quran.com recitations the app hosts itself (Alafasy, Husary, Minshawi as
/// downloads), so quran.com's are not listed twice.
abstract final class QuranRules {
  static const int surahCount = 114;

  static const int searchLimit = 100;

  static const int noJuz = 0;

  static const List<int> ownCopies = <int>[7, 6, 9];

  static const int nameWidth = 3;

  static List<Passage> recordedPassages(List<Clip> clips) {
    final Map<String, List<AyahRange>> byName = <String, List<AyahRange>>{};
    for (final Clip c in clips) {
      final String? name = c.passage;
      if (name == null) continue;
      (byName[name] ??= <AyahRange>[]).add(AyahRange(c.surah, c.from, c.to));
    }
    final List<Passage> out = <Passage>[
      for (final List<AyahRange> ranges in byName.values)
        Passage(ranges..sort(_order)),
    ];
    return out
      ..sort((Passage a, Passage b) => _order(a.ranges.first, b.ranges.first));
  }

  static int _order(AyahRange a, AyahRange b) => a.surah != b.surah
      ? a.surah.compareTo(b.surah)
      : a.from.compareTo(b.from);

  static String passageLabel(
    Passage passage,
    String Function(int surah) surahName,
    int Function(int surah) ayahCount,
  ) {
    final List<String> parts = <String>[];
    int? last;
    for (final AyahRange r in passage.ranges) {
      final bool whole = r.from == 1 && r.to == ayahCount(r.surah);
      final String span = r.from == r.to
          ? '${r.from}'
          : '${r.from}${CharConstants.dash}${r.to}';
      if (r.surah == last && parts.isNotEmpty) {
        parts[parts.length - 1] += '${CharConstants.commaSpaced}$span';
      } else {
        parts.add(
          whole
              ? surahName(r.surah)
              : '${surahName(r.surah)}${CharConstants.space}$span',
        );
      }
      last = r.surah;
    }
    return parts.join(CharConstants.middotSpaced);
  }

  static int downloadOrder(int surah, int first) =>
      surah >= first ? surah - first : surah + surahCount;
}
