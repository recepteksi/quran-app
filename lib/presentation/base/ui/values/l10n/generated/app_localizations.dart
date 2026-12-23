import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In tr, this message translates to:
  /// **'Quran'**
  String get appTitle;

  /// No description provided for @wholeFrom.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Kur\'an · {name}'**
  String wholeFrom(String name);

  /// No description provided for @wholeQuran.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Kur\'an'**
  String get wholeQuran;

  /// No description provided for @chooseReading.
  ///
  /// In tr, this message translates to:
  /// **'Ne okunsun'**
  String get chooseReading;

  /// No description provided for @passages.
  ///
  /// In tr, this message translates to:
  /// **'Okunacak bölümler'**
  String get passages;

  /// No description provided for @passageCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} bölüm'**
  String passageCount(String count);

  /// No description provided for @noPassages.
  ///
  /// In tr, this message translates to:
  /// **'{reader} için bölüm kaydı yok. Aşağıdan bir sure seçin.'**
  String noPassages(String reader);

  /// No description provided for @surahs.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Kur\'an, seçilen sureden'**
  String get surahs;

  /// No description provided for @chooseAyah.
  ///
  /// In tr, this message translates to:
  /// **'{surah}: hangi ayetten başlasın?'**
  String chooseAyah(String surah);

  /// No description provided for @readers.
  ///
  /// In tr, this message translates to:
  /// **'Okuyan'**
  String get readers;

  /// No description provided for @voices.
  ///
  /// In tr, this message translates to:
  /// **'Sesler'**
  String get voices;

  /// No description provided for @voicesHelp.
  ///
  /// In tr, this message translates to:
  /// **'İndirilen sesler internetsiz çalar. İndirilmeyenler internetten çalar.'**
  String get voicesHelp;

  /// No description provided for @webNoDownloads.
  ///
  /// In tr, this message translates to:
  /// **'Tarayıcı sesleri internetten çalar; indirme uygulamadadır.'**
  String get webNoDownloads;

  /// No description provided for @download.
  ///
  /// In tr, this message translates to:
  /// **'İndir'**
  String get download;

  /// No description provided for @stop.
  ///
  /// In tr, this message translates to:
  /// **'Durdur'**
  String get stop;

  /// No description provided for @delete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get delete;

  /// No description provided for @deleteConfirm.
  ///
  /// In tr, this message translates to:
  /// **'{reader} ses dosyaları bu cihazdan silinsin mi?'**
  String deleteConfirm(String reader);

  /// No description provided for @cancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get cancel;

  /// No description provided for @onDevice.
  ///
  /// In tr, this message translates to:
  /// **'{total} dosyadan {count} tanesi bu cihazda · {size}'**
  String onDevice(String count, String total, String size);

  /// No description provided for @downloading.
  ///
  /// In tr, this message translates to:
  /// **'İndiriliyor… {total} dosyadan {count} · {size}'**
  String downloading(String count, String total, String size);

  /// No description provided for @downloadSize.
  ///
  /// In tr, this message translates to:
  /// **'Toplam yaklaşık {size}'**
  String downloadSize(String size);

  /// No description provided for @downloadFailed.
  ///
  /// In tr, this message translates to:
  /// **'İndirme durdu: {reason}'**
  String downloadFailed(String reason);

  /// No description provided for @megabytes.
  ///
  /// In tr, this message translates to:
  /// **'{value} MB'**
  String megabytes(String value);

  /// No description provided for @gigabytes.
  ///
  /// In tr, this message translates to:
  /// **'{value} GB'**
  String gigabytes(String value);

  /// No description provided for @settings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settings;

  /// No description provided for @menu.
  ///
  /// In tr, this message translates to:
  /// **'Menü'**
  String get menu;

  /// No description provided for @language.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get language;

  /// No description provided for @langTurkish.
  ///
  /// In tr, this message translates to:
  /// **'Türkçe'**
  String get langTurkish;

  /// No description provided for @langEnglish.
  ///
  /// In tr, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @checkUpdate.
  ///
  /// In tr, this message translates to:
  /// **'Güncellemeyi denetle'**
  String get checkUpdate;

  /// No description provided for @checking.
  ///
  /// In tr, this message translates to:
  /// **'Denetleniyor…'**
  String get checking;

  /// No description provided for @updateNone.
  ///
  /// In tr, this message translates to:
  /// **'En yeni sürüm yüklü.'**
  String get updateNone;

  /// No description provided for @updateInstalling.
  ///
  /// In tr, this message translates to:
  /// **'{version} sürümü yükleniyor…'**
  String updateInstalling(String version);

  /// No description provided for @updatePermission.
  ///
  /// In tr, this message translates to:
  /// **'Android ayarlarında Quran için \"Bilinmeyen uygulamaları yükle\" iznini verin, sonra tekrar deneyin.'**
  String get updatePermission;

  /// No description provided for @updateBlocked.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihaz uygulama güncellemesine izin vermiyor.'**
  String get updateBlocked;

  /// No description provided for @updateError.
  ///
  /// In tr, this message translates to:
  /// **'Güncelleme denetlenemedi ({reason}).'**
  String updateError(String reason);

  /// No description provided for @version.
  ///
  /// In tr, this message translates to:
  /// **'Sürüm {version}'**
  String version(String version);

  /// No description provided for @credits.
  ///
  /// In tr, this message translates to:
  /// **'Metin: Tanzil Projesi (tanzil.net), Osmanlı hattı, quran.com üzerinden. Türkçe meal: Diyanet İşleri, Kur\'an Yolu. İngilizce: Saheeh International. Yazı tipi: Amiri Quran (SIL OFL).'**
  String get credits;

  /// No description provided for @noticeLoading.
  ///
  /// In tr, this message translates to:
  /// **'Okuma yükleniyor…'**
  String get noticeLoading;

  /// No description provided for @noticeNoSound.
  ///
  /// In tr, this message translates to:
  /// **'Ses yok: internete bağlanın ya da sesleri indirin.'**
  String get noticeNoSound;

  /// No description provided for @noticeTap.
  ///
  /// In tr, this message translates to:
  /// **'Sesi başlatmak için ▶ düğmesine dokunun.'**
  String get noticeTap;

  /// No description provided for @noticeStandIn.
  ///
  /// In tr, this message translates to:
  /// **'Bu bölümü {reader} okuyor.'**
  String noticeStandIn(String reader);

  /// No description provided for @place.
  ///
  /// In tr, this message translates to:
  /// **'{surah} · {ayah}'**
  String place(String surah, int ayah);

  /// No description provided for @placePaged.
  ///
  /// In tr, this message translates to:
  /// **'{surah} · {ayah}  ({page}/{pages})'**
  String placePaged(String surah, int ayah, int page, int pages);

  /// No description provided for @idle.
  ///
  /// In tr, this message translates to:
  /// **'Okumayı başlatmak için ▶ düğmesine basın.'**
  String get idle;

  /// No description provided for @noText.
  ///
  /// In tr, this message translates to:
  /// **'Kur\'an metni yüklenemedi.'**
  String get noText;

  /// No description provided for @play.
  ///
  /// In tr, this message translates to:
  /// **'Oynat'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In tr, this message translates to:
  /// **'Duraklat'**
  String get pause;

  /// No description provided for @previousAyah.
  ///
  /// In tr, this message translates to:
  /// **'Önceki ayet'**
  String get previousAyah;

  /// No description provided for @nextAyah.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki ayet'**
  String get nextAyah;

  /// No description provided for @restart.
  ///
  /// In tr, this message translates to:
  /// **'Bölümün başından'**
  String get restart;

  /// No description provided for @volume.
  ///
  /// In tr, this message translates to:
  /// **'Ses düzeyi'**
  String get volume;

  /// No description provided for @speed.
  ///
  /// In tr, this message translates to:
  /// **'Okuma hızı'**
  String get speed;

  /// No description provided for @speedNormal.
  ///
  /// In tr, this message translates to:
  /// **'1×'**
  String get speedNormal;

  /// No description provided for @speedFast.
  ///
  /// In tr, this message translates to:
  /// **'1,5×'**
  String get speedFast;

  /// No description provided for @failureNetwork.
  ///
  /// In tr, this message translates to:
  /// **'internet bağlantısı yok ya da sunucu yanıt vermedi'**
  String get failureNetwork;

  /// No description provided for @failureStorage.
  ///
  /// In tr, this message translates to:
  /// **'cihaz belleği kullanılamadı'**
  String get failureStorage;

  /// No description provided for @failureUpdateNotConfigured.
  ///
  /// In tr, this message translates to:
  /// **'bu sürümde güncelleme ayarlı değil'**
  String get failureUpdateNotConfigured;

  /// No description provided for @failureUnexpected.
  ///
  /// In tr, this message translates to:
  /// **'beklenmeyen bir hata'**
  String get failureUnexpected;

  /// No description provided for @speedHalf.
  ///
  /// In tr, this message translates to:
  /// **'0,5×'**
  String get speedHalf;

  /// No description provided for @speedSlow.
  ///
  /// In tr, this message translates to:
  /// **'0,75×'**
  String get speedSlow;

  /// No description provided for @speedTwice.
  ///
  /// In tr, this message translates to:
  /// **'2×'**
  String get speedTwice;

  /// No description provided for @speedBrisk.
  ///
  /// In tr, this message translates to:
  /// **'1,25×'**
  String get speedBrisk;

  /// No description provided for @listening.
  ///
  /// In tr, this message translates to:
  /// **'Dinleme'**
  String get listening;

  /// No description provided for @repeat.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar'**
  String get repeat;

  /// No description provided for @repeatOff.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar yok'**
  String get repeatOff;

  /// No description provided for @repeatOffHint.
  ///
  /// In tr, this message translates to:
  /// **'Okuma sonunda durur.'**
  String get repeatOffHint;

  /// No description provided for @repeatAyah.
  ///
  /// In tr, this message translates to:
  /// **'Bu ayet'**
  String get repeatAyah;

  /// No description provided for @repeatAyahHint.
  ///
  /// In tr, this message translates to:
  /// **'Her ayet seçilen sayı kadar okunur, sonra sonrakine geçilir.'**
  String get repeatAyahHint;

  /// No description provided for @repeatRange.
  ///
  /// In tr, this message translates to:
  /// **'Ayet aralığı'**
  String get repeatRange;

  /// No description provided for @repeatRangeHint.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen ayetler baştan tekrar okunur.'**
  String get repeatRangeHint;

  /// No description provided for @repeatAll.
  ///
  /// In tr, this message translates to:
  /// **'Tamamı'**
  String get repeatAll;

  /// No description provided for @repeatAllHint.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen bölüm ya da sure bitince baştan başlar.'**
  String get repeatAllHint;

  /// No description provided for @repeatTimes.
  ///
  /// In tr, this message translates to:
  /// **'Kaç kez'**
  String get repeatTimes;

  /// No description provided for @repeatEndless.
  ///
  /// In tr, this message translates to:
  /// **'Sürekli'**
  String get repeatEndless;

  /// No description provided for @repeatTimesValue.
  ///
  /// In tr, this message translates to:
  /// **'{count} kez'**
  String repeatTimesValue(String count);

  /// No description provided for @repeatGap.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar öncesi sessizlik'**
  String get repeatGap;

  /// No description provided for @repeatGapNone.
  ///
  /// In tr, this message translates to:
  /// **'Yok'**
  String get repeatGapNone;

  /// No description provided for @repeatGapValue.
  ///
  /// In tr, this message translates to:
  /// **'{seconds} sn'**
  String repeatGapValue(String seconds);

  /// No description provided for @repeatRangeValue.
  ///
  /// In tr, this message translates to:
  /// **'{from}–{to}. ayetler'**
  String repeatRangeValue(String from, String to);

  /// No description provided for @repeatRangeIdle.
  ///
  /// In tr, this message translates to:
  /// **'Aralık seçmek için önce okumayı başlatın.'**
  String get repeatRangeIdle;

  /// No description provided for @look.
  ///
  /// In tr, this message translates to:
  /// **'Görünüm'**
  String get look;

  /// No description provided for @colorsTheme.
  ///
  /// In tr, this message translates to:
  /// **'Renk teması'**
  String get colorsTheme;

  /// No description provided for @colorsNavyGold.
  ///
  /// In tr, this message translates to:
  /// **'Lacivert ve altın'**
  String get colorsNavyGold;

  /// No description provided for @colorsEmerald.
  ///
  /// In tr, this message translates to:
  /// **'Zümrüt'**
  String get colorsEmerald;

  /// No description provided for @colorsIznik.
  ///
  /// In tr, this message translates to:
  /// **'İznik turkuazı'**
  String get colorsIznik;

  /// No description provided for @colorsSilver.
  ///
  /// In tr, this message translates to:
  /// **'Gümüş'**
  String get colorsSilver;

  /// No description provided for @colorsRose.
  ///
  /// In tr, this message translates to:
  /// **'Gül kurusu'**
  String get colorsRose;

  /// No description provided for @colorsEarth.
  ///
  /// In tr, this message translates to:
  /// **'Toprak'**
  String get colorsEarth;

  /// No description provided for @background.
  ///
  /// In tr, this message translates to:
  /// **'Zemin'**
  String get background;

  /// No description provided for @backgroundPlain.
  ///
  /// In tr, this message translates to:
  /// **'Düz'**
  String get backgroundPlain;

  /// No description provided for @backgroundSky.
  ///
  /// In tr, this message translates to:
  /// **'Saate göre gökyüzü'**
  String get backgroundSky;

  /// No description provided for @backgroundNight.
  ///
  /// In tr, this message translates to:
  /// **'Gece'**
  String get backgroundNight;

  /// No description provided for @backgroundDawn.
  ///
  /// In tr, this message translates to:
  /// **'Şafak'**
  String get backgroundDawn;

  /// No description provided for @backgroundDay.
  ///
  /// In tr, this message translates to:
  /// **'Gündüz'**
  String get backgroundDay;

  /// No description provided for @backgroundDusk.
  ///
  /// In tr, this message translates to:
  /// **'Akşam'**
  String get backgroundDusk;

  /// No description provided for @backgroundPattern.
  ///
  /// In tr, this message translates to:
  /// **'Desen'**
  String get backgroundPattern;

  /// No description provided for @backgroundMihrab.
  ///
  /// In tr, this message translates to:
  /// **'Mihrap'**
  String get backgroundMihrab;

  /// No description provided for @textSize.
  ///
  /// In tr, this message translates to:
  /// **'Yazı boyutu'**
  String get textSize;

  /// No description provided for @arabicSize.
  ///
  /// In tr, this message translates to:
  /// **'Arapça yazı boyutu'**
  String get arabicSize;

  /// No description provided for @arabicSizeHint.
  ///
  /// In tr, this message translates to:
  /// **'Meal aynı kalır.'**
  String get arabicSizeHint;

  /// No description provided for @mealSize.
  ///
  /// In tr, this message translates to:
  /// **'Meal yazı boyutu'**
  String get mealSize;

  /// No description provided for @mealSizeHint.
  ///
  /// In tr, this message translates to:
  /// **'Arapça aynı kalır. Uzun ayetler küçülmek yerine sayfa sayfa gösterilir.'**
  String get mealSizeHint;

  /// No description provided for @previewArabic.
  ///
  /// In tr, this message translates to:
  /// **'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ'**
  String get previewArabic;

  /// No description provided for @car.
  ///
  /// In tr, this message translates to:
  /// **'Araç'**
  String get car;

  /// No description provided for @autoStart.
  ///
  /// In tr, this message translates to:
  /// **'Araç çalışınca aç'**
  String get autoStart;

  /// No description provided for @autoStartHint.
  ///
  /// In tr, this message translates to:
  /// **'Araç ya da ekran açıldığında uygulama kendiliğinden açılır.'**
  String get autoStartHint;

  /// No description provided for @autoStartNotice.
  ///
  /// In tr, this message translates to:
  /// **'Araç çalışınca Kur\'an-ı Kerim\'i açar'**
  String get autoStartNotice;

  /// No description provided for @autoStartNeedsPermission.
  ///
  /// In tr, this message translates to:
  /// **'Android\'in uygulamayı kendiliğinden açabilmesi için \"Diğer uygulamaların üzerinde göster\" iznini açın.'**
  String get autoStartNeedsPermission;

  /// No description provided for @autoStartAllow.
  ///
  /// In tr, this message translates to:
  /// **'İzin ver'**
  String get autoStartAllow;

  /// No description provided for @preview.
  ///
  /// In tr, this message translates to:
  /// **'Önizleme'**
  String get preview;

  /// No description provided for @previewMeal.
  ///
  /// In tr, this message translates to:
  /// **'Rahmân ve Rahîm olan Allah\'ın adıyla'**
  String get previewMeal;

  /// No description provided for @textSizeValue.
  ///
  /// In tr, this message translates to:
  /// **'%{percent}'**
  String textSizeValue(String percent);

  /// No description provided for @showMeal.
  ///
  /// In tr, this message translates to:
  /// **'Meali göster'**
  String get showMeal;

  /// No description provided for @showMealHint.
  ///
  /// In tr, this message translates to:
  /// **'Ayetin altında meali gösterir.'**
  String get showMealHint;

  /// No description provided for @followWords.
  ///
  /// In tr, this message translates to:
  /// **'Kelime takibi'**
  String get followWords;

  /// No description provided for @followWordsHint.
  ///
  /// In tr, this message translates to:
  /// **'Okunan kelimeyi vurgular.'**
  String get followWordsHint;

  /// No description provided for @rangeStartEarlier.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç: önceki ayet'**
  String get rangeStartEarlier;

  /// No description provided for @rangeStartLater.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç: sonraki ayet'**
  String get rangeStartLater;

  /// No description provided for @rangeEndEarlier.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş: önceki ayet'**
  String get rangeEndEarlier;

  /// No description provided for @rangeEndLater.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş: sonraki ayet'**
  String get rangeEndLater;

  /// No description provided for @close.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get close;

  /// No description provided for @searchHint.
  ///
  /// In tr, this message translates to:
  /// **'Arapça ya da meal içinde ara'**
  String get searchHint;

  /// No description provided for @noResults.
  ///
  /// In tr, this message translates to:
  /// **'Bulunamadı'**
  String get noResults;

  /// No description provided for @juzs.
  ///
  /// In tr, this message translates to:
  /// **'Cüzler'**
  String get juzs;

  /// No description provided for @juzLabel.
  ///
  /// In tr, this message translates to:
  /// **'{n}. Cüz'**
  String juzLabel(int n);

  /// No description provided for @translation.
  ///
  /// In tr, this message translates to:
  /// **'Meal'**
  String get translation;

  /// No description provided for @builtInMeal.
  ///
  /// In tr, this message translates to:
  /// **'Diyanet İşleri · Kur\'an Yolu Meali (uygulamayla gelen)'**
  String get builtInMeal;

  /// No description provided for @translationsOffline.
  ///
  /// In tr, this message translates to:
  /// **'Diğer mealler için internet gerekli.'**
  String get translationsOffline;

  /// No description provided for @clearSearch.
  ///
  /// In tr, this message translates to:
  /// **'Temizle'**
  String get clearSearch;

  /// No description provided for @photos.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf'**
  String get photos;

  /// No description provided for @photosTitle.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf zemin'**
  String get photosTitle;

  /// No description provided for @photosHelp.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraflar bu sayfa açılınca bir kez indirilir (yaklaşık 40 MB), sonra internetsiz de açılır.'**
  String get photosHelp;

  /// No description provided for @photoNone.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf yok'**
  String get photoNone;

  /// No description provided for @photoMosques.
  ///
  /// In tr, this message translates to:
  /// **'Camiler'**
  String get photoMosques;

  /// No description provided for @photoInteriors.
  ///
  /// In tr, this message translates to:
  /// **'Cami içleri'**
  String get photoInteriors;

  /// No description provided for @photoNature.
  ///
  /// In tr, this message translates to:
  /// **'Doğa'**
  String get photoNature;

  /// No description provided for @photoHaram.
  ///
  /// In tr, this message translates to:
  /// **'Kâbe ve Harem'**
  String get photoHaram;

  /// No description provided for @photoOther.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get photoOther;

  /// No description provided for @photosLoading.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraflar yükleniyor…'**
  String get photosLoading;

  /// No description provided for @photosOffline.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf listesi için internet gerekli.'**
  String get photosOffline;

  /// No description provided for @photosUpdate.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafları güncelle'**
  String get photosUpdate;

  /// No description provided for @photosDownloading.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraflar indiriliyor: {done} / {total}'**
  String photosDownloading(int done, int total);

  /// No description provided for @photosReady.
  ///
  /// In tr, this message translates to:
  /// **'{total} fotoğrafın hepsi bu cihazda; internetsiz de açılır.'**
  String photosReady(int total);

  /// No description provided for @photosPartly.
  ///
  /// In tr, this message translates to:
  /// **'{done} / {total} fotoğraf bu cihazda. Kalanlar için internete bağlanıp \"Fotoğrafları güncelle\" seçin.'**
  String photosPartly(int done, int total);

  /// No description provided for @photosClear.
  ///
  /// In tr, this message translates to:
  /// **'İndirilen zeminleri sil'**
  String get photosClear;

  /// No description provided for @photoFailed.
  ///
  /// In tr, this message translates to:
  /// **'{name} indirilemedi. İnternet bağlantısını kontrol edin.'**
  String photoFailed(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
