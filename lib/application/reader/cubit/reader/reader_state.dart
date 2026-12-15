part of 'reader_cubit.dart';

/// What the app shows: nothing to read ([ReaderUnavailableState], the
/// Quran text could not be loaded) or the reading ([ReaderReadyState]).
/// Both carry the [language].
sealed class ReaderState extends Equatable {
  const ReaderState({required this.language});

  final AppLanguageEnum language;
}

/// The Quran text could not be loaded: only a message.
final class ReaderUnavailableState extends ReaderState {
  const ReaderUnavailableState({required super.language});

  @override
  List<Object?> get props => <Object?>[language];
}

/// The reading.
///
/// [text] and [position] feed the reader widget ([quranLang] picks the
/// meal). [title] names what is read now ([whole]: a surah of the whole
/// Quran), [readerName] who was chosen. [passages] are the chosen reader's
/// passage labels ([selectedPassage] the chosen one, -1 = the whole Quran
/// from [selectedSurah]); [surahNames] the 114 names. [notice] says what the
/// sound is doing ([standInName] reads a part the chosen one lacks).
/// [readers] lists every reader with their voices on this device. [update]
/// is the last update check ([checking] while one runs). [autoStart]: the
/// app opens by itself when the device starts ([autoStartSupported]: Android).
/// [photo] is the background photo in use (null: the built-in background);
/// [photoChoices] the site's photos, [photoSaving] the id being downloaded,
/// [photoFailed] the id whose download failed last, [photoListLoading] while
/// the list is fetched, [photoDownload] how many photos are on the device
/// (null until the download of them all began); the previews are on the
/// cubit (`ReaderCubit.photoPreviews`), so the state never holds their bytes.
/// [juzStarts] is where each juz begins (empty when unknown). [results] are
/// the ayahs found for [searchQuery] ([searching] while it runs);
/// [translations] quran.com's meals ([loadingTranslations] while fetched,
/// empty offline). [revision] changes
/// whenever the mutable player or downloads changed, so equal-looking states
/// still rebuild.
final class ReaderReadyState extends ReaderState {
  const ReaderReadyState({
    required super.language,
    required this.text,
    required this.position,
    required this.quranLang,
    required this.title,
    required this.whole,
    required this.readerId,
    required this.readerName,
    required this.passages,
    required this.selectedPassage,
    required this.selectedSurah,
    required this.surahNames,
    required this.playing,
    required this.volume,
    required this.settings,
    required this.range,
    required this.notice,
    required this.standInName,
    required this.readers,
    required this.voicesSupported,
    required this.downloadingId,
    required this.updateSupported,
    required this.checking,
    required this.autoStartSupported,
    required this.autoStart,
    required this.update,
    required this.juzStarts,
    required this.searchQuery,
    required this.searching,
    required this.results,
    required this.translations,
    required this.loadingTranslations,
    required this.revision,
    required this.photo,
    required this.photoChoices,
    required this.photoSaving,
    required this.photoFailed,
    required this.photoListLoading,
    required this.photoDownload,
  });

  final QuranText text;
  final ValueListenable<ReadingPosition?> position;
  final QuranLang quranLang;
  final String title;
  final bool whole;
  final String? readerId;
  final String readerName;
  final List<String> passages;
  final int selectedPassage;
  final int selectedSurah;
  final List<String> surahNames;
  final bool playing;
  final double volume;
  final AppSettingsReadModel settings;
  final AyahRange? range;
  final ReadingNoticeEnum notice;
  final String standInName;
  final List<ReaderOptionReadModel> readers;
  final bool voicesSupported;
  final String? downloadingId;
  final bool updateSupported;
  final bool checking;
  final bool autoStartSupported;
  final AutoStartReadModel autoStart;
  final UpdateCheckReadModel? update;
  final List<AyahRef> juzStarts;
  final String searchQuery;
  final bool searching;
  final List<SearchResultReadModel> results;
  final List<TranslationOptionReadModel> translations;
  final bool loadingTranslations;
  final int revision;
  final BackgroundImagesReadModel? photo;
  final List<BackgroundOptionReadModel> photoChoices;
  final String? photoSaving;
  final String? photoFailed;
  final bool photoListLoading;
  final BackgroundDownloadReadModel? photoDownload;

  int ayahCount(int surah) => text.ayahCount(surah);

  @override
  List<Object?> get props => <Object?>[
    language,
    title,
    whole,
    readerId,
    readerName,
    passages,
    selectedPassage,
    selectedSurah,
    playing,
    volume,
    settings,
    range,
    notice,
    standInName,
    readers,
    voicesSupported,
    downloadingId,
    updateSupported,
    checking,
    autoStartSupported,
    autoStart,
    update,
    juzStarts,
    searchQuery,
    searching,
    results,
    translations,
    loadingTranslations,
    revision,
    photo,
    photoChoices,
    photoSaving,
    photoFailed,
    photoListLoading,
    photoDownload,
  ];
}
