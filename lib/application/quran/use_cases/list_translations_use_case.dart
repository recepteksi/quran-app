import 'package:injectable/injectable.dart';
import 'package:quran_app/core/constants/char_constants.dart';
import 'package:quran_app/domain/quran/interfaces/quran_session_interface.dart';
import 'package:quran_app/domain/quran/read_models/translation_option_read_model.dart';
import 'package:quran_sync/quran_sync.dart';

/// quran.com's translations in the app language only (Turkish ones when
/// the app is Turkish), sorted by name. Empty without internet.
@injectable
final class ListTranslationsUseCase {
  const ListTranslationsUseCase(this._quran);

  static const Map<QuranLang, String> _own = <QuranLang, String>{
    QuranLang.tr: 'turkish',
    QuranLang.en: 'english',
  };

  final QuranSessionInterface _quran;

  Future<List<TranslationOptionReadModel>> call() async {
    if (!_quran.available) return const <TranslationOptionReadModel>[];
    final String own = _own[_quran.lang] ?? CharConstants.empty;
    final List<TranslationInfo> all = await _quran.translations();
    return <TranslationOptionReadModel>[
      for (final TranslationInfo t
          in all.where((TranslationInfo t) => t.language == own).toList()..sort(
            (TranslationInfo a, TranslationInfo b) => a.name.compareTo(b.name),
          ))
        TranslationOptionReadModel(
          id: t.id,
          name: t.author.isEmpty || t.name.contains(t.author)
              ? t.name
              : '${t.name}${CharConstants.commaSpaced}${t.author}',
          language: t.language,
        ),
    ];
  }
}
