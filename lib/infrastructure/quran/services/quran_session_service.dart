import 'dart:async';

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
/// player cannot open a Drive link). Streaming waits for `isOnline`. Without the text (`AppModule` could not load it) the
/// session is not [available]. Juz starts come from [QuranDivisions] (none
/// when they could not be loaded); translations from quran.com through
/// [QuranTranslations] (the bundled meal when offline).
///
/// Every ayah reached is saved (whole Quran and passages), so the reading goes
/// on from there after the app is closed or the power goes. [start] trims the
/// queue entry it begins in to that ayah ([_entire] = the untrimmed one, put
/// back when the reading leaves it); [previousAyah] and [restart] reach the
/// ayahs before it. Between a choice and [start] nothing is saved
/// ([_following]): the old reading may still move. A range repeat
/// begins at its first ayah.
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
    this.player.rangeIndex.addListener(_onRange);
    this.player.position.addListener(_savePlace);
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
  int _trimmed = 0;
  AyahRange? _entire;
  bool _following = false;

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
    final AyahRange? entire = _entire;
    final int i = player.rangeIndex.value;
    if (entire != null &&
        i == _trimmed &&
        s.repeat == RepeatModeEnum.range &&
        s.repeatSurah == entire.surah &&
        s.repeatFrom < _queue[i].from) {
      _untrim();
      _startAt(i, s.repeatFrom);
      unawaited(player.jumpTo(i));
    }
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
    int from = SettingsRules.firstAyah;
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
          AyahRange(surah.number, SettingsRules.firstAyah, surah.ayahCount),
        );
        owner.add(surah.number);
      }
      start = first - 1;
      from = ayah;
    } else {
      final int first = _passageIndex;
      for (int k = 0; k < passages.length; k++) {
        final int i = (first + k) % passages.length;
        for (final AyahRange r in passages[i].ranges) {
          queue.add(r);
          owner.add(i);
        }
      }
      final int at = passages[first].ranges.indexWhere(
        (AyahRange r) => r.contains(s.surah, s.ayah),
      );
      if (at >= 0) {
        start = at;
        from = s.ayah;
      }
    }
    if (s.repeat == RepeatModeEnum.range &&
        s.repeatSurah == queue[start].surah &&
        from >= s.repeatFrom &&
        from <= s.repeatTo) {
      from = s.repeatFrom;
    }
    _queue = queue;
    _owner = owner;
    _startAt(start, from);
    _following = true;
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
    if (i == _trimmed) _untrim();
    await player.jumpTo(i);
  }

  @override
  AyahRange? get currentRange => player.rangeIndex.value == _trimmed
      ? (player.isActive ? _entire : null) ?? player.currentRange
      : player.currentRange;

  void _startAt(int index, int ayah) {
    final AyahRange r = _queue[index];
    _trimmed = index;
    _entire = ayah > r.from && ayah <= r.to ? r : null;
    if (_entire != null) _queue[index] = AyahRange(r.surah, ayah, r.to);
  }

  void _onRange() {
    if (player.rangeIndex.value != _trimmed) _untrim();
    _savePlace();
  }

  void _untrim() {
    final AyahRange? entire = _entire;
    if (entire == null) return;
    _queue[_trimmed] = entire;
    _entire = null;
  }

  void _savePlace() {
    final ReadingPosition? p = player.position.value;
    final int i = player.rangeIndex.value;
    if (!_following || p == null || i >= _queue.length) return;
    if (!_queue[i].contains(p.surah, p.ayah)) return;
    final AppSettingsReadModel s = _s;
    final int passage = whole ? s.passage : _owner[i];
    if (s.surah == p.surah && s.ayah == p.ayah && s.passage == passage) {
      return;
    }
    _settings.write(s.copyWith(passage: passage, surah: p.surah, ayah: p.ayah));
  }

  @override
  Future<void> previousAyah() async {
    final ReadingPosition? p = player.position.value;
    final int i = player.rangeIndex.value;
    if (p == null ||
        _entire == null ||
        i != _trimmed ||
        p.ayah > _queue[i].from) {
      player.previousAyah();
      return;
    }
    _untrim();
    _startAt(i, p.ayah - 1);
    await player.jumpTo(i);
  }

  @override
  void chooseReciter(String id) {
    _following = false;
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
  void choosePassage(int index) {
    _following = false;
    final AyahRange first = passages[index].ranges.first;
    _settings.write(
      _s.copyWith(passage: index, surah: first.surah, ayah: first.from),
    );
  }

  @override
  void chooseWhole(int surah, {required int ayah}) {
    _following = false;
    _settings.write(
      _s.copyWith(passage: SettingsRules.wholeQuran, surah: surah, ayah: ayah),
    );
  }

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
