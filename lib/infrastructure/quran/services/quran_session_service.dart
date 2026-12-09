import 'package:quran_app/core/constants/char_constants.dart';
import 'package:quran_app/domain/quran/enums/repeat_mode_enum.dart';
import 'package:quran_app/domain/quran/interfaces/quran_session_interface.dart';
import 'package:quran_app/domain/quran/rules/quran_rules.dart';
import 'package:quran_app/domain/settings/enums/app_language_enum.dart';
import 'package:quran_app/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:quran_app/domain/settings/read_models/app_settings_read_model.dart';
import 'package:quran_app/domain/settings/rules/settings_rules.dart';
import 'package:quran_app/infrastructure/platform/device_bridge.dart';
import 'package:quran_app/infrastructure/platform/voice_files_interface.dart';
import 'package:quran_app/infrastructure/quran/services/voice_download_service.dart';
import 'package:quran_sync/quran_sync.dart';

/// quran_sync wired for the app: the text, the readers ([audioDir]
/// index.json), the player and the voice downloads; the choices live in the
/// settings.
///
/// The first reader (Altıkulaç, the default) reads what the chosen one
/// lacks. Browsers that play Opus fetch the Opus file into memory (Drive
/// refuses `<audio src>`); iPhone and Mac fetch it into a small cache (their
/// player cannot open a Drive link). Streaming waits for `isOnline`. In the whole
/// Quran each surah reached is saved, so the reading goes on from there
/// after a restart. Without the text (`AppModule` could not load it) the
/// session is not [available]. Juz starts come from [QuranDivisions] (none
/// when they could not be loaded); translations from quran.com through
/// [QuranTranslations] (the bundled meal when offline).
class QuranSessionService implements QuranSessionInterface {
  QuranSessionService(
    this._settings,
    this._text,
    this.catalog,
    VoiceFilesInterface? files,
    Future<bool> Function() isOnline, {
    QuranPlayer? player,
    this._divisions,
    QuranTranslations? translations,
  }) : player = player ?? QuranPlayer(catalog),
       voices = VoiceDownloadService(catalog, files),
       _translations = translations ?? QuranTranslations() {
    this.player
      ..localFile = voices.localFile
      ..fallbackReciterId = catalog.reciters.firstOrNull?.id
      ..canStream = isOnline
      ..silentWordCounts = _wordCounts
      ..setVolume(_s.volume);
    applyListening();
    if (DeviceBridge.fetchesWhole()) {
      this.player.resolveOnline = _inMemory;
    }
    this.player.rangeIndex.addListener(_saveProgress);
    if (available) applyTranslation();
  }

  static const String audioDir = 'assets/quran_audio';

  final SettingsRepositoryInterface _settings;
  final QuranText? _text;
  final QuranDivisions? _divisions;
  final QuranTranslations _translations;
  QuranSearch? _search;

  @override
  final AudioCatalog catalog;

  @override
  final QuranPlayer player;

  @override
  final VoiceDownloadService voices;

  final Map<String, List<Passage>> _passages = <String, List<Passage>>{};
  List<AyahRange> _queue = const <AyahRange>[];
  List<int> _owner = const <int>[];

  AppSettingsReadModel get _s => _settings.read();

  @override
  void applyListening() {
    final AppSettingsReadModel s = _s;
    player
      ..setSpeed(s.speed.factor)
      ..setRepeat(
        QuranRepeat(
          switch (s.repeat) {
            RepeatModeEnum.off => QuranRepeatMode.off,
            RepeatModeEnum.ayah => QuranRepeatMode.ayah,
            RepeatModeEnum.range => QuranRepeatMode.range,
            RepeatModeEnum.all => QuranRepeatMode.all,
          },
          surah: s.repeatSurah,
          from: s.repeatFrom,
          to: s.repeatTo,
          times: s.repeatTimes,
          gapMs: s.repeatGap * SettingsRules.msPerSecond,
        ),
      );
  }

  Future<List<int>> _wordCounts(AyahRange r) async => <int>[
    for (int a = r.from; a <= r.to; a++)
      (await text.ayah(r.surah, a)).words.length,
  ];

  static Future<String?> _inMemory(Clip c) async => c.url == null
      ? null
      : await DeviceBridge.audioBlobUrl(c.url!, bytes: c.bytes);

  @override
  bool get available => _text != null;

  @override
  QuranText get text => _text!;

  @override
  QuranLang get lang =>
      _s.language == AppLanguageEnum.en ? QuranLang.en : QuranLang.tr;

  @override
  Reciter? get reciter => catalog.reciter(_s.reciter ?? CharConstants.empty);

  @override
  List<Passage> get passages {
    final Reciter? r = reciter;
    return r == null ? const <Passage>[] : passagesOf(r);
  }

  @override
  List<Passage> passagesOf(Reciter reader) => _passages.putIfAbsent(
    reader.id,
    () => QuranRules.recordedPassages(reader.clips),
  );

  @override
  bool get whole => _s.whole || passages.isEmpty;

  int get _passageIndex => _s.passage.clamp(0, passages.length - 1);

  @override
  String surahName(int surah) => text.surah(surah).name(lang);

  @override
  String passageLabel(Passage passage) =>
      QuranRules.passageLabel(passage, surahName, text.ayahCount);

  @override
  String get choiceName => whole
      ? (_s.ayah > SettingsRules.firstAyah
            ? '${surahName(_s.surah)}${CharConstants.space}${_s.ayah}'
            : surahName(_s.surah))
      : passageLabel(passages[_passageIndex]);

  @override
  String titleOf(int index) => index >= _owner.length
      ? CharConstants.empty
      : whole
      ? surahName(_owner[index])
      : passageLabel(passages[_owner[index]]);

  @override
  Future<void> start({required bool paused}) async {
    final AppSettingsReadModel s = _s;
    final List<AyahRange> queue = <AyahRange>[];
    final List<int> owner = <int>[];
    int start = 0;
    if (whole) {
      final int first = s.surah.clamp(
        SettingsRules.firstSurah,
        QuranRules.surahCount,
      );
      final int ayah = s.ayah.clamp(
        SettingsRules.firstAyah,
        text.ayahCount(first),
      );
      for (final SurahInfo surah in text.surahs) {
        queue.add(
          AyahRange(
            surah.number,
            surah.number == first ? ayah : SettingsRules.firstAyah,
            surah.ayahCount,
          ),
        );
        owner.add(surah.number);
      }
      start = first - 1;
    } else {
      final int first = _passageIndex;
      for (int k = 0; k < passages.length; k++) {
        final int i = (first + k) % passages.length;
        for (final AyahRange r in passages[i].ranges) {
          queue.add(r);
          owner.add(i);
        }
      }
    }
    _queue = queue;
    _owner = owner;
    await player.play(
      queue,
      reciterId: reciter?.id ?? CharConstants.empty,
      start: start,
      paused: paused,
    );
  }

  @override
  Future<void> restart() async {
    int i = player.rangeIndex.value;
    if (i >= _owner.length) return;
    while (i > 0 && _owner[i - 1] == _owner[i]) {
      i--;
    }
    if (player.userPaused.value) player.togglePause();
    await player.jumpTo(i);
  }

  void _saveProgress() {
    final int i = player.rangeIndex.value;
    if (!whole || i >= _queue.length) return;
    final int surah = _queue[i].surah;
    if (surah != _s.surah) {
      _settings.write(_s.copyWith(surah: surah, ayah: SettingsRules.firstAyah));
    }
  }

  @override
  void chooseReciter(String id) {
    final AppSettingsReadModel s = _s;
    final Reciter? next = catalog.reciter(id);
    if (whole || next == null) {
      _settings.write(s.copyWith(reciter: id));
      return;
    }
    final Passage now = passages[_passageIndex];
    final int kept = passagesOf(next)
        .indexWhere((Passage p) => p.spec == now.spec);
    final AyahRange first = now.ranges.first;
    _settings.write(
      kept >= 0
          ? s.copyWith(reciter: id, passage: kept)
          : s.copyWith(
              reciter: id,
              passage: SettingsRules.wholeQuran,
              surah: first.surah,
              ayah: first.from,
            ),
    );
  }

  @override
  void choosePassage(int index) => _settings.write(_s.copyWith(passage: index));

  @override
  void chooseWhole(int surah, {required int ayah}) => _settings.write(
    _s.copyWith(passage: SettingsRules.wholeQuran, surah: surah, ayah: ayah),
  );

  @override
  int get juzCount => _divisions?.juzCount ?? QuranRules.noJuz;

  @override
  AyahRef juzStart(int juz) => _divisions!.juzStart(juz);

  @override
  Future<List<SearchHit>> search(String query) => (_search ??= QuranSearch(
    text,
  )).search(query, meals: <QuranLang>{lang}, limit: QuranRules.searchLimit);

  @override
  Future<List<TranslationInfo>> translations() =>
      _translations.list(language: lang.name);

  @override
  void applyTranslation() {
    final int id = _s.translation;
    text.translation = id == SettingsRules.bundledMeal
        ? null
        : (id: id, source: _translations);
  }
}
