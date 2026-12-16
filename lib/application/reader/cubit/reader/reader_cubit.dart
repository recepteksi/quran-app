import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:quran_app/application/background/use_cases/choose_background_use_case.dart';
import 'package:quran_app/application/background/use_cases/clear_backgrounds_use_case.dart';
import 'package:quran_app/application/background/use_cases/download_backgrounds_use_case.dart';
import 'package:quran_app/application/background/use_cases/list_backgrounds_use_case.dart';
import 'package:quran_app/application/background/use_cases/load_background_preview_use_case.dart';
import 'package:quran_app/application/background/use_cases/read_background_use_case.dart';
import 'package:quran_app/application/background/use_cases/update_backgrounds_use_case.dart';
import 'package:quran_app/application/device/use_cases/open_auto_start_permission_use_case.dart';
import 'package:quran_app/application/device/use_cases/read_auto_start_use_case.dart';
import 'package:quran_app/application/device/use_cases/set_auto_start_use_case.dart';
import 'package:quran_app/application/quran/use_cases/choose_passage_use_case.dart';
import 'package:quran_app/application/quran/use_cases/choose_reciter_use_case.dart';
import 'package:quran_app/application/quran/use_cases/choose_translation_use_case.dart';
import 'package:quran_app/application/quran/use_cases/choose_whole_use_case.dart';
import 'package:quran_app/application/quran/use_cases/control_reading_use_case.dart';
import 'package:quran_app/application/quran/use_cases/list_translations_use_case.dart';
import 'package:quran_app/application/quran/use_cases/manage_voice_use_case.dart';
import 'package:quran_app/application/quran/use_cases/search_quran_use_case.dart';
import 'package:quran_app/application/quran/use_cases/set_repeat_use_case.dart';
import 'package:quran_app/application/quran/use_cases/set_speed_use_case.dart';
import 'package:quran_app/application/quran/use_cases/set_volume_use_case.dart';
import 'package:quran_app/application/quran/use_cases/start_reading_use_case.dart';
import 'package:quran_app/application/settings/use_cases/choose_language_use_case.dart';
import 'package:quran_app/application/settings/use_cases/read_settings_use_case.dart';
import 'package:quran_app/application/settings/use_cases/set_look_use_case.dart';
import 'package:quran_app/application/update/use_cases/check_update_use_case.dart';
import 'package:quran_app/core/constants/char_constants.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/core/failure/failure.dart';
import 'package:quran_app/domain/background/read_models/background_download_read_model.dart';
import 'package:quran_app/domain/background/read_models/background_images_read_model.dart';
import 'package:quran_app/domain/background/read_models/background_option_read_model.dart';
import 'package:quran_app/domain/device/read_models/auto_start_read_model.dart';
import 'package:quran_app/domain/quran/enums/reading_control_enum.dart';
import 'package:quran_app/domain/quran/enums/reading_notice_enum.dart';
import 'package:quran_app/domain/quran/enums/reading_speed_enum.dart';
import 'package:quran_app/domain/quran/enums/repeat_mode_enum.dart';
import 'package:quran_app/domain/quran/enums/voice_action_enum.dart';
import 'package:quran_app/domain/quran/interfaces/quran_session_interface.dart';
import 'package:quran_app/domain/quran/read_models/reader_option_read_model.dart';
import 'package:quran_app/domain/quran/read_models/search_result_read_model.dart';
import 'package:quran_app/domain/quran/read_models/translation_option_read_model.dart';
import 'package:quran_app/domain/settings/enums/app_language_enum.dart';
import 'package:quran_app/domain/settings/enums/reader_background_enum.dart';
import 'package:quran_app/domain/settings/enums/reader_colors_enum.dart';
import 'package:quran_app/domain/settings/read_models/app_settings_read_model.dart';
import 'package:quran_app/domain/update/enums/update_result_enum.dart';
import 'package:quran_app/domain/update/read_models/update_check_read_model.dart';
import 'package:quran_sync/quran_sync.dart';

part 'reader_state.dart';

/// The app's state and its only timer.
///
/// The timer is a one-shot re-armed at the next moment the highlighted word
/// may change (the player's `tick`), or after [_idle] when nothing is read.
/// Every change of the player or the downloads emits a new
/// [ReaderReadyState] (its revision moves). [start] shows the chosen
/// reading's first ayah, paused, checks for an update once and reads the
/// open-by-itself choice (Android); [refreshAutoStart] reads that again when
/// the user comes back from Android's permission page.
/// [setSpeed], [setRepeat] and [setLook] keep the listening and look
/// choices; the state carries them all in `settings`. [search] finds ayahs
/// (a newer query wins over a slower older one); [loadTranslations] fetches
/// quran.com's list once, [chooseTranslation] shows one in place of the
/// bundled meal. [openPhotos] reads the site's background photos and fetches
/// their previews ([photoPreviews]), then downloads every photo at full size,
/// all kept on the device (it goes on when the page closes); [updatePhotos]
/// reads the list again, drops the photos the site took away and downloads
/// the new ones; [choosePhoto] shows one behind the reading (null: none);
/// [clearPhotos] deletes every downloaded preview and photo but the one in
/// use.
@injectable
class ReaderCubit extends Cubit<ReaderState> {
  ReaderCubit(
    this._quran,
    this._readSettings,
    this._startReading,
    this._control,
    this._chooseReciter,
    this._choosePassage,
    this._chooseWhole,
    this._manageVoice,
    this._setVolume,
    this._setSpeed,
    this._setRepeat,
    this._setLook,
    this._chooseLanguage,
    this._checkUpdate,
    this._readAutoStart,
    this._setAutoStart,
    this._openAutoStartPermission,
    this._searchQuran,
    this._listTranslations,
    this._chooseTranslation,
    this._listBackgrounds,
    this._loadPreview,
    this._chooseBackground,
    this._readBackground,
    this._clearBackgrounds,
    this._downloadBackgrounds,
    this._updateBackgrounds,
  ) : super(ReaderUnavailableState(language: _readSettings().language));

  static const Duration _idle = Duration(seconds: 1);

  final QuranSessionInterface _quran;
  final ReadSettingsUseCase _readSettings;
  final StartReadingUseCase _startReading;
  final ControlReadingUseCase _control;
  final ChooseReciterUseCase _chooseReciter;
  final ChoosePassageUseCase _choosePassage;
  final ChooseWholeUseCase _chooseWhole;
  final ManageVoiceUseCase _manageVoice;
  final SetVolumeUseCase _setVolume;
  final SetSpeedUseCase _setSpeed;
  final SetRepeatUseCase _setRepeat;
  final SetLookUseCase _setLook;
  final ChooseLanguageUseCase _chooseLanguage;
  final CheckUpdateUseCase _checkUpdate;
  final ReadAutoStartUseCase _readAutoStart;
  final SetAutoStartUseCase _setAutoStart;
  final OpenAutoStartPermissionUseCase _openAutoStartPermission;
  final SearchQuranUseCase _searchQuran;
  final ListTranslationsUseCase _listTranslations;
  final ChooseTranslationUseCase _chooseTranslation;
  final ListBackgroundsUseCase _listBackgrounds;
  final LoadBackgroundPreviewUseCase _loadPreview;
  final ChooseBackgroundUseCase _chooseBackground;
  final ReadBackgroundUseCase _readBackground;
  final ClearBackgroundsUseCase _clearBackgrounds;
  final DownloadBackgroundsUseCase _downloadBackgrounds;
  final UpdateBackgroundsUseCase _updateBackgrounds;

  Timer? _timer;
  StreamSubscription<void>? _voices;
  Listenable? _player;
  int _revision = ValueConstants.zero;
  bool _checking = false;
  UpdateCheckReadModel? _update;
  AutoStartReadModel _autoStart = AutoStartReadModel.off;
  String _query = CharConstants.empty;
  bool _searching = false;
  List<SearchResultReadModel> _results = const <SearchResultReadModel>[];
  List<TranslationOptionReadModel> _translations =
      const <TranslationOptionReadModel>[];
  bool _loadingTranslations = false;
  BackgroundImagesReadModel? _photo;
  List<BackgroundOptionReadModel> _photoChoices =
      const <BackgroundOptionReadModel>[];
  final Map<String, Uint8List> _photoPreviews = <String, Uint8List>{};
  String? _photoSaving;
  String? _photoFailed;
  bool _photoListLoading = false;
  BackgroundDownloadReadModel? _photoDownload;
  StreamSubscription<void>? _photoDownloads;
  int _photoRound = 0;

  Map<String, Uint8List> get photoPreviews => _photoPreviews;

  Future<void> start() async {
    if (!_quran.available) {
      emit(ReaderUnavailableState(language: _readSettings().language));
      return;
    }
    final QuranPlayer p = _quran.player;
    _player = Listenable.merge(<Listenable>[
      p.rangeIndex,
      p.userPaused,
      p.loading,
      p.source,
      p.needsGesture,
      p.hasAudio,
      p.playingReciter,
      p.volume,
      p.speed,
      p.repeat,
    ])..addListener(_refresh);
    _voices = _quran.voices.changes.listen((_) => _refresh());
    _photo = await _readBackground();
    if (isClosed) return;
    _refresh();
    _tick();
    await _startReading(paused: true);
    await refreshAutoStart();
    if (_checkUpdate.supported) await _check(force: false);
  }

  void _tick() {
    if (isClosed) return;
    _timer?.cancel();
    _timer = Timer(_quran.player.tick() ?? _idle, _tick);
  }

  Future<void> control(ReadingControlEnum c) async {
    await _control(c);
    _refresh();
  }

  Future<void> chooseReciter(String id) async {
    await _chooseReciter(id);
    _refresh();
  }

  Future<void> choosePassage(int index) async {
    await _choosePassage(index);
    _refresh();
  }

  Future<void> chooseWhole(
    int surah, {
    required int ayah,
    int juz = ValueConstants.zero,
  }) async {
    await _chooseWhole(surah, ayah: ayah, juz: juz);
    _refresh();
  }

  Future<void> setVolume(double volume) async {
    await _setVolume(volume);
    _refresh();
  }

  Future<void> setSpeed(ReadingSpeedEnum speed) async {
    await _setSpeed(speed);
    _refresh();
  }

  Future<void> setRepeat({
    RepeatModeEnum? mode,
    int? times,
    int? gap,
    int? from,
    int? to,
  }) async {
    await _setRepeat(mode: mode, times: times, gap: gap, from: from, to: to);
    _refresh();
  }

  Future<void> setLook({
    ReaderColorsEnum? colors,
    ReaderBackgroundEnum? background,
    double? mealScale,
    double? arabicScale,
    bool? showMeal,
    bool? followWords,
  }) async {
    await _setLook(
      colors: colors,
      background: background,
      mealScale: mealScale,
      arabicScale: arabicScale,
      showMeal: showMeal,
      followWords: followWords,
    );
    _refresh();
  }

  Future<void> chooseLanguage(AppLanguageEnum language) async {
    await _chooseLanguage(language);
    _refresh();
  }

  Future<void> voice(VoiceActionEnum action, String readerId) async {
    final Future<void> done = _manageVoice(action, readerId);
    _refresh();
    await done;
    _refresh();
  }

  Future<void> search(String query) async {
    _query = query;
    _searching = true;
    _refresh();
    final List<SearchResultReadModel> found = await _searchQuran(query);
    if (query != _query) return;
    _results = found;
    _searching = false;
    _refresh();
  }

  Future<void> loadTranslations() async {
    if (_loadingTranslations || _translations.isNotEmpty) return;
    _loadingTranslations = true;
    _refresh();
    _translations = await _listTranslations();
    _loadingTranslations = false;
    _refresh();
  }

  Future<void> chooseTranslation(int id, {required String name}) async {
    await _chooseTranslation(id, name: name);
    _refresh();
  }

  Future<void> checkUpdate() => _check(force: true);

  Future<void> refreshAutoStart() async {
    if (!_readAutoStart.supported) return;
    _autoStart = await _readAutoStart();
    _refresh();
  }

  Future<void> setAutoStart({
    required bool enabled,
    required String channel,
    required String notice,
  }) async {
    _autoStart = await _setAutoStart(
      enabled: enabled,
      channel: channel,
      notice: notice,
    );
    _refresh();
  }

  Future<void> openAutoStartPermission() => _openAutoStartPermission();

  Future<void> _check({required bool force}) async {
    _checking = true;
    _refresh();
    final result = await _checkUpdate(force: force);
    _checking = false;
    _update = result.fold(
      (Failure f) => UpdateCheckReadModel(
        result: UpdateResultEnum.error,
        detail: f.messageKey,
      ),
      (UpdateCheckReadModel ok) => ok,
    );
    _refresh();
  }

  void _refresh() {
    if (isClosed || !_quran.available) return;
    final AppSettingsReadModel s = _readSettings();
    final QuranPlayer p = _quran.player;
    final Reciter? chosen = _quran.reciter;
    final Reciter? heard = p.playingReciter.value;
    final bool whole = _quran.whole;
    _revision++;
    emit(
      ReaderReadyState(
        language: s.language,
        text: _quran.text,
        position: p.position,
        quranLang: _quran.lang,
        title: p.isActive
            ? _quran.titleOf(p.rangeIndex.value)
            : _quran.choiceName,
        whole: whole,
        readerId: chosen?.id,
        readerName: chosen?.name(_quran.lang) ?? CharConstants.empty,
        passages: <String>[
          for (final Passage x in _quran.passages) _quran.passageLabel(x),
        ],
        selectedPassage: whole ? ValueConstants.minusOne : s.passage,
        selectedSurah: s.surah,
        surahNames: <String>[
          for (final SurahInfo x in _quran.text.surahs)
            _quran.surahName(x.number),
        ],
        playing: p.isActive && !p.userPaused.value && !p.needsGesture.value,
        volume: p.volume.value,
        settings: s,
        range: _quran.currentRange,
        notice: _notice(p, chosen, heard),
        standInName: heard?.name(_quran.lang) ?? CharConstants.empty,
        readers: <ReaderOptionReadModel>[
          for (final Reciter r in _quran.catalog.reciters)
            ReaderOptionReadModel(
              id: r.id,
              name: r.name(_quran.lang),
              passageCount: _quran.passagesOf(r).length,
              voice: _quran.voices.stateOf(r.id),
            ),
        ],
        voicesSupported: _quran.voices.supported,
        downloadingId: _quran.voices.downloadingId,
        updateSupported: _checkUpdate.supported,
        checking: _checking,
        autoStartSupported: _readAutoStart.supported,
        autoStart: _autoStart,
        update: _update,
        juzStarts: <AyahRef>[
          for (int j = ValueConstants.one; j <= _quran.juzCount; j++)
            _quran.juzStart(j),
        ],
        searchQuery: _query,
        searching: _searching,
        results: _results,
        translations: _translations,
        loadingTranslations: _loadingTranslations,
        revision: _revision,
        photo: s.photo.isEmpty ? null : _photo,
        photoChoices: _photoChoices,
        photoSaving: _photoSaving,
        photoFailed: _photoFailed,
        photoListLoading: _photoListLoading,
        photoDownload: _photoDownload,
      ),
    );
  }

  Future<void> openPhotos() => _fetchPhotos(_listBackgrounds.call);

  Future<void> updatePhotos() async {
    if (_photoSaving != null) return;
    _photoRound++;
    _photoFailed = null;
    await _stopPhotoDownload();
    if (isClosed) return;
    await _fetchPhotos(_updateBackgrounds.call);
  }

  Future<void> _fetchPhotos(
    Future<List<BackgroundOptionReadModel>> Function() read,
  ) async {
    final int round = ++_photoRound;
    _photoListLoading = true;
    _photoDownload = null;
    _refresh();
    final List<BackgroundOptionReadModel> list = await read();
    if (isClosed || round != _photoRound) return;
    _photoChoices = list;
    _photoListLoading = false;
    _refresh();
    for (final BackgroundOptionReadModel o in list) {
      if (_photoPreviews.containsKey(o.id)) continue;
      final Uint8List? bytes = await _loadPreview(o);
      if (isClosed || round != _photoRound) return;
      if (bytes != null) {
        _photoPreviews[o.id] = bytes;
        _refresh();
      }
    }
    await _stopPhotoDownload();
    if (isClosed || round != _photoRound || list.isEmpty) return;
    _photoDownloads = _downloadBackgrounds(list)
        .listen((BackgroundDownloadReadModel d) {
          _photoDownload = d;
          _refresh();
        });
  }

  Future<void> _stopPhotoDownload() async => _photoDownloads?.cancel();

  Future<void> choosePhoto(BackgroundOptionReadModel? option) async {
    if (_photoSaving != null) return;
    _photoFailed = null;
    _photoSaving = option?.id;
    _refresh();
    final BackgroundImagesReadModel? images = await _chooseBackground(option);
    _photoSaving = null;
    if (option != null && images == null) _photoFailed = option.id;
    _photo = images;
    _refresh();
  }

  Future<void> clearPhotos() async {
    if (_photoSaving != null) return;
    _photoRound++;
    await _stopPhotoDownload();
    if (isClosed) return;
    _photoListLoading = false;
    _photoDownload = null;
    _photoFailed = null;
    _clearBackgrounds();
    final String kept = _readSettings().photo;
    _photoPreviews.removeWhere((String id, _) => id != kept);
    _refresh();
  }

  static ReadingNoticeEnum _notice(
    QuranPlayer p,
    Reciter? chosen,
    Reciter? heard,
  ) {
    if (!p.isActive) return ReadingNoticeEnum.none;
    if (p.needsGesture.value) return ReadingNoticeEnum.tapToStart;
    if (p.loading.value) return ReadingNoticeEnum.loading;
    if (!p.userPaused.value && p.source.value == QuranAudioSource.none) {
      return ReadingNoticeEnum.noSound;
    }
    if (heard != null && chosen != null && heard.id != chosen.id) {
      return ReadingNoticeEnum.standIn;
    }
    return ReadingNoticeEnum.none;
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    _player?.removeListener(_refresh);
    await _voices?.cancel();
    unawaited(_stopPhotoDownload());
    await _quran.player.stop();
    return super.close();
  }
}
