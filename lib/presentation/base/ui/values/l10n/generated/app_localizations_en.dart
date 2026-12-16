// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Quran';

  @override
  String wholeFrom(String name) {
    return 'Whole Quran · $name';
  }

  @override
  String get wholeQuran => 'Whole Quran';

  @override
  String get chooseReading => 'What to read';

  @override
  String get passages => 'Passages';

  @override
  String passageCount(String count) {
    return '$count passages';
  }

  @override
  String noPassages(String reader) {
    return '$reader has no passage recordings. Choose a surah below.';
  }

  @override
  String get surahs => 'Whole Quran, from the chosen surah';

  @override
  String chooseAyah(String surah) {
    return '$surah: start at which ayah?';
  }

  @override
  String get readers => 'Reader';

  @override
  String get voices => 'Voices';

  @override
  String get voicesHelp =>
      'Downloaded voices play without the internet. Not downloaded: they play from the internet.';

  @override
  String get webNoDownloads =>
      'The browser plays the voices from the internet; downloads are in the app.';

  @override
  String get download => 'Download';

  @override
  String get stop => 'Stop';

  @override
  String get delete => 'Delete';

  @override
  String deleteConfirm(String reader) {
    return 'Delete $reader\'s voice files from this device?';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String onDevice(String count, String total, String size) {
    return '$count of $total files on this device · $size';
  }

  @override
  String downloading(String count, String total, String size) {
    return 'Downloading… $count of $total · $size';
  }

  @override
  String downloadSize(String size) {
    return 'About $size in all';
  }

  @override
  String downloadFailed(String reason) {
    return 'Download stopped: $reason';
  }

  @override
  String megabytes(String value) {
    return '$value MB';
  }

  @override
  String gigabytes(String value) {
    return '$value GB';
  }

  @override
  String get settings => 'Settings';

  @override
  String get menu => 'Menu';

  @override
  String get language => 'Language';

  @override
  String get langTurkish => 'Türkçe';

  @override
  String get langEnglish => 'English';

  @override
  String get checkUpdate => 'Check for update';

  @override
  String get checking => 'Checking…';

  @override
  String get updateNone => 'You have the newest version.';

  @override
  String updateInstalling(String version) {
    return 'Installing version $version…';
  }

  @override
  String get updatePermission =>
      'Allow \"Install unknown apps\" for Quran in the Android settings, then try again.';

  @override
  String get updateBlocked => 'This device does not allow app updates.';

  @override
  String updateError(String reason) {
    return 'Could not check for an update ($reason).';
  }

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get credits =>
      'Text: Tanzil Project (tanzil.net), Uthmani, via quran.com. Turkish meal: Diyanet İşleri, Kur\'an Yolu. English: Saheeh International. Font: Amiri Quran (SIL OFL).';

  @override
  String get noticeLoading => 'Loading the recitation…';

  @override
  String get noticeNoSound =>
      'No sound: connect to the internet or download the voices.';

  @override
  String get noticeTap => 'Tap ▶ to start the sound.';

  @override
  String noticeStandIn(String reader) {
    return '$reader reads this part.';
  }

  @override
  String place(String surah, int ayah) {
    return '$surah · $ayah';
  }

  @override
  String placePaged(String surah, int ayah, int page, int pages) {
    return '$surah · $ayah  ($page/$pages)';
  }

  @override
  String get idle => 'Press ▶ to start reading.';

  @override
  String get noText => 'The Quran text could not be loaded.';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get previousAyah => 'Previous ayah';

  @override
  String get nextAyah => 'Next ayah';

  @override
  String get restart => 'From the start of the section';

  @override
  String get volume => 'Volume';

  @override
  String get speed => 'Reading speed';

  @override
  String get speedNormal => '1×';

  @override
  String get speedFast => '1.5×';

  @override
  String get failureNetwork =>
      'no internet connection or the server did not answer';

  @override
  String get failureStorage => 'the device storage could not be used';

  @override
  String get failureUpdateNotConfigured =>
      'updates are not set up in this build';

  @override
  String get failureUnexpected => 'an unexpected error';

  @override
  String get speedHalf => '0.5×';

  @override
  String get speedSlow => '0.75×';

  @override
  String get speedTwice => '2×';

  @override
  String get speedBrisk => '1.25×';

  @override
  String get listening => 'Listening';

  @override
  String get repeat => 'Repeat';

  @override
  String get repeatOff => 'No repeat';

  @override
  String get repeatOffHint => 'Stops at the end of the reading.';

  @override
  String get repeatAyah => 'This ayah';

  @override
  String get repeatAyahHint =>
      'Each ayah is read the chosen number of times, then the next one.';

  @override
  String get repeatRange => 'A range of ayahs';

  @override
  String get repeatRangeHint =>
      'The chosen ayahs are read again from the start.';

  @override
  String get repeatAll => 'All of it';

  @override
  String get repeatAllHint => 'Starts again when the passage or surah ends.';

  @override
  String get repeatTimes => 'How many times';

  @override
  String get repeatEndless => 'Endless';

  @override
  String repeatTimesValue(String count) {
    return '$count times';
  }

  @override
  String get repeatGap => 'Silence before a repeat';

  @override
  String get repeatGapNone => 'None';

  @override
  String repeatGapValue(String seconds) {
    return '$seconds s';
  }

  @override
  String repeatRangeValue(String from, String to) {
    return 'Ayahs $from–$to';
  }

  @override
  String get repeatRangeIdle => 'Start the reading to choose a range.';

  @override
  String get look => 'Appearance';

  @override
  String get colorsTheme => 'Colour theme';

  @override
  String get colorsNavyGold => 'Navy and gold';

  @override
  String get colorsEmerald => 'Emerald';

  @override
  String get colorsIznik => 'Iznik turquoise';

  @override
  String get colorsSilver => 'Silver';

  @override
  String get colorsRose => 'Dusty rose';

  @override
  String get colorsEarth => 'Earth';

  @override
  String get background => 'Background';

  @override
  String get backgroundPlain => 'Plain';

  @override
  String get backgroundSky => 'Sky of the hour';

  @override
  String get backgroundNight => 'Night';

  @override
  String get backgroundDawn => 'Dawn';

  @override
  String get backgroundDay => 'Day';

  @override
  String get backgroundDusk => 'Dusk';

  @override
  String get backgroundPattern => 'Pattern';

  @override
  String get backgroundMihrab => 'Mihrab';

  @override
  String get textSize => 'Text size';

  @override
  String get arabicSize => 'Arabic text size';

  @override
  String get arabicSizeHint => 'The translation stays the same.';

  @override
  String get mealSize => 'Translation text size';

  @override
  String get mealSizeHint =>
      'The Arabic stays the same. Long ayahs are shown page by page instead of shrinking.';

  @override
  String get previewArabic => 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';

  @override
  String get car => 'Car';

  @override
  String get autoStart => 'Open when the car starts';

  @override
  String get autoStartHint =>
      'The app opens by itself when the car or the screen turns on.';

  @override
  String get autoStartNotice => 'Opens the Quran when the car starts';

  @override
  String get autoStartNeedsPermission =>
      'For Android to let the app open by itself, turn on \"Display over other apps\".';

  @override
  String get autoStartAllow => 'Allow';

  @override
  String get preview => 'Preview';

  @override
  String get previewMeal =>
      'In the name of Allah, the Entirely Merciful, the Especially Merciful.';

  @override
  String textSizeValue(String percent) {
    return '$percent%';
  }

  @override
  String get showMeal => 'Show the meal';

  @override
  String get showMealHint => 'Shows the translation under the ayah.';

  @override
  String get followWords => 'Follow the words';

  @override
  String get followWordsHint => 'Highlights the word being recited.';

  @override
  String get rangeStartEarlier => 'Start: previous ayah';

  @override
  String get rangeStartLater => 'Start: next ayah';

  @override
  String get rangeEndEarlier => 'End: previous ayah';

  @override
  String get rangeEndLater => 'End: next ayah';

  @override
  String get close => 'Close';

  @override
  String get searchHint => 'Search the Arabic or the translation';

  @override
  String get noResults => 'Nothing found';

  @override
  String get juzs => 'Juz';

  @override
  String juzLabel(int n) {
    return 'Juz $n';
  }

  @override
  String get translation => 'Translation';

  @override
  String get builtInMeal => 'Saheeh International (built in)';

  @override
  String get translationsOffline => 'Other translations need the internet.';

  @override
  String get clearSearch => 'Clear';

  @override
  String get photos => 'Photo';

  @override
  String get photosTitle => 'Photo background';

  @override
  String get photosHelp =>
      'Photos are downloaded once when this page opens (about 40 MB), then open without the internet.';

  @override
  String get photoNone => 'No photo';

  @override
  String get photoMosques => 'Mosques';

  @override
  String get photoInteriors => 'Mosque interiors';

  @override
  String get photoNature => 'Nature';

  @override
  String get photoHaram => 'Kaaba and Haram';

  @override
  String get photoOther => 'Other';

  @override
  String get photosLoading => 'Loading photos…';

  @override
  String get photosOffline => 'The photo list needs the internet.';

  @override
  String get photosUpdate => 'Update photos';

  @override
  String photosDownloading(int done, int total) {
    return 'Downloading photos: $done / $total';
  }

  @override
  String photosReady(int total) {
    return 'All $total photos are on this device; they open without the internet.';
  }

  @override
  String photosPartly(int done, int total) {
    return '$done / $total photos are on this device. Connect to the internet and choose \"Update photos\" for the rest.';
  }

  @override
  String get photosClear => 'Delete downloaded backgrounds';

  @override
  String photoFailed(String name) {
    return 'Could not download $name. Check the internet connection.';
  }
}
