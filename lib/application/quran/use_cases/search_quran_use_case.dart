import 'package:injectable/injectable.dart';
import 'package:quran_app/core/constants/char_constants.dart';
import 'package:quran_app/domain/quran/interfaces/quran_session_interface.dart';
import 'package:quran_app/domain/quran/read_models/search_result_read_model.dart';
import 'package:quran_sync/quran_sync.dart';

/// Finds the ayahs whose Arabic or meal (in the app's language) holds every
/// word of the query; whole phrases first. Each result carries the text that
/// matched, so the list shows why it was found.
@injectable
final class SearchQuranUseCase {
  const SearchQuranUseCase(this._quran);

  final QuranSessionInterface _quran;

  Future<List<SearchResultReadModel>> call(String query) async {
    if (!_quran.available || query.trim().isEmpty) {
      return const <SearchResultReadModel>[];
    }
    final List<SearchHit> hits = await _quran.search(query);
    return <SearchResultReadModel>[
      for (final SearchHit h in hits)
        await _result(h, await _quran.text.ayah(h.surah, h.ayah)),
    ];
  }

  Future<SearchResultReadModel> _result(SearchHit h, Ayah a) async =>
      SearchResultReadModel(
        surah: h.surah,
        ayah: h.ayah,
        place: '${_quran.surahName(h.surah)}${CharConstants.space}${h.ayah}',
        text: h.inArabic
            ? a.words.join(CharConstants.space)
            : a.shownMeal(_quran.lang),
        arabic: h.inArabic,
      );
}
