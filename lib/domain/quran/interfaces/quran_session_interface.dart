import 'package:quran_app/domain/quran/interfaces/voice_downloads_interface.dart';
import 'package:quran_sync/quran_sync.dart';

/// The app's reading: the text, the readers, the player, the voices, and
/// what is chosen (kept in the settings). [available] is false when the
/// Quran text could not be loaded; nothing else may be used then.
///
/// [passages] are the chosen reader's own passage recordings; [whole] is
/// true when the whole Quran is read (chosen, or the reader has no
/// passages). [start] reads the chosen passage (then the next ones) or the
/// whole Quran from the ayah last reached; `paused` shows it and waits.
/// [restart] goes back to the start of the current passage or surah,
/// [previousAyah] one ayah. [currentRange] is the surah or passage part being
/// read, whole, also when the reading started inside it.
/// [titleOf] names what queue entry `index` belongs to; [choiceName] names
/// the current choice. Choosing another reader keeps the passage when they
/// recorded it too; else the whole Quran is read from where it starts.
/// [applyListening] gives the player the saved speed and repeater.
/// [juzStart] is where juz `n` (1–[juzCount]) begins. [search] finds ayahs
/// by their words (Arabic or meal). [translations] lists quran.com's
/// translations (empty offline); [applyTranslation] shows the saved one in
/// place of the bundled meal.
abstract interface class QuranSessionInterface {
  bool get available;

  QuranText get text;

  AudioCatalog get catalog;

  QuranPlayer get player;

  VoiceDownloadsInterface get voices;

  QuranLang get lang;

  Reciter? get reciter;

  List<Passage> get passages;

  List<Passage> passagesOf(Reciter reader);

  bool get whole;

  String get choiceName;

  String titleOf(int index);

  String surahName(int surah);

  String passageLabel(Passage passage);

  Future<void> start({required bool paused});

  Future<void> restart();

  Future<void> previousAyah();

  AyahRange? get currentRange;

  void chooseReciter(String id);

  void choosePassage(int index);

  void chooseWhole(int surah, {required int ayah});

  void applyListening();

  int get juzCount;

  AyahRef juzStart(int juz);

  Future<List<SearchHit>> search(String query);

  Future<List<TranslationInfo>> translations();

  void applyTranslation();
}
