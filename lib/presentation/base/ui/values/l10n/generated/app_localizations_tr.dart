// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Quran';

  @override
  String wholeFrom(String name) {
    return 'Tüm Kur\'an · $name';
  }

  @override
  String get wholeQuran => 'Tüm Kur\'an';

  @override
  String get chooseReading => 'Ne okunsun';

  @override
  String get passages => 'Okunacak bölümler';

  @override
  String passageCount(String count) {
    return '$count bölüm';
  }

  @override
  String noPassages(String reader) {
    return '$reader için bölüm kaydı yok. Aşağıdan bir sure seçin.';
  }

  @override
  String get surahs => 'Tüm Kur\'an, seçilen sureden';

  @override
  String chooseAyah(String surah) {
    return '$surah: hangi ayetten başlasın?';
  }

  @override
  String get readers => 'Okuyan';

  @override
  String get voices => 'Sesler';

  @override
  String get voicesHelp =>
      'İndirilen sesler internetsiz çalar. İndirilmeyenler internetten çalar.';

  @override
  String get webNoDownloads =>
      'Tarayıcı sesleri internetten çalar; indirme uygulamadadır.';

  @override
  String get download => 'İndir';

  @override
  String get stop => 'Durdur';

  @override
  String get delete => 'Sil';

  @override
  String deleteConfirm(String reader) {
    return '$reader ses dosyaları bu cihazdan silinsin mi?';
  }

  @override
  String get cancel => 'Vazgeç';

  @override
  String onDevice(String count, String total, String size) {
    return '$total dosyadan $count tanesi bu cihazda · $size';
  }

  @override
  String downloading(String count, String total, String size) {
    return 'İndiriliyor… $total dosyadan $count · $size';
  }

  @override
  String downloadSize(String size) {
    return 'Toplam yaklaşık $size';
  }

  @override
  String downloadFailed(String reason) {
    return 'İndirme durdu: $reason';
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
  String get settings => 'Ayarlar';

  @override
  String get menu => 'Menü';

  @override
  String get language => 'Dil';

  @override
  String get langTurkish => 'Türkçe';

  @override
  String get langEnglish => 'English';

  @override
  String get checkUpdate => 'Güncellemeyi denetle';

  @override
  String get checking => 'Denetleniyor…';

  @override
  String get updateNone => 'En yeni sürüm yüklü.';

  @override
  String updateInstalling(String version) {
    return '$version sürümü yükleniyor…';
  }

  @override
  String get updatePermission =>
      'Android ayarlarında Quran için \"Bilinmeyen uygulamaları yükle\" iznini verin, sonra tekrar deneyin.';

  @override
  String get updateBlocked => 'Bu cihaz uygulama güncellemesine izin vermiyor.';

  @override
  String updateError(String reason) {
    return 'Güncelleme denetlenemedi ($reason).';
  }

  @override
  String version(String version) {
    return 'Sürüm $version';
  }

  @override
  String get credits =>
      'Metin: Tanzil Projesi (tanzil.net), Osmanlı hattı, quran.com üzerinden. Türkçe meal: Diyanet İşleri, Kur\'an Yolu. İngilizce: Saheeh International. Yazı tipi: Amiri Quran (SIL OFL).';

  @override
  String get noticeLoading => 'Okuma yükleniyor…';

  @override
  String get noticeNoSound =>
      'Ses yok: internete bağlanın ya da sesleri indirin.';

  @override
  String get noticeTap => 'Sesi başlatmak için ▶ düğmesine dokunun.';

  @override
  String noticeStandIn(String reader) {
    return 'Bu bölümü $reader okuyor.';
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
  String get idle => 'Okumayı başlatmak için ▶ düğmesine basın.';

  @override
  String get noText => 'Kur\'an metni yüklenemedi.';

  @override
  String get play => 'Oynat';

  @override
  String get pause => 'Duraklat';

  @override
  String get previousAyah => 'Önceki ayet';

  @override
  String get nextAyah => 'Sonraki ayet';

  @override
  String get restart => 'Bölümün başından';

  @override
  String get volume => 'Ses düzeyi';

  @override
  String get speed => 'Okuma hızı';

  @override
  String get speedNormal => '1×';

  @override
  String get speedFast => '1,5×';

  @override
  String get failureNetwork =>
      'internet bağlantısı yok ya da sunucu yanıt vermedi';

  @override
  String get failureStorage => 'cihaz belleği kullanılamadı';

  @override
  String get failureUpdateNotConfigured => 'bu sürümde güncelleme ayarlı değil';

  @override
  String get failureUnexpected => 'beklenmeyen bir hata';

  @override
  String get speedHalf => '0,5×';

  @override
  String get speedSlow => '0,75×';

  @override
  String get speedTwice => '2×';

  @override
  String get speedBrisk => '1,25×';

  @override
  String get listening => 'Dinleme';

  @override
  String get repeat => 'Tekrar';

  @override
  String get repeatOff => 'Tekrar yok';

  @override
  String get repeatOffHint => 'Okuma sonunda durur.';

  @override
  String get repeatAyah => 'Bu ayet';

  @override
  String get repeatAyahHint =>
      'Her ayet seçilen sayı kadar okunur, sonra sonrakine geçilir.';

  @override
  String get repeatRange => 'Ayet aralığı';

  @override
  String get repeatRangeHint => 'Seçilen ayetler baştan tekrar okunur.';

  @override
  String get repeatAll => 'Tamamı';

  @override
  String get repeatAllHint => 'Seçilen bölüm ya da sure bitince baştan başlar.';

  @override
  String get repeatTimes => 'Kaç kez';

  @override
  String get repeatEndless => 'Sürekli';

  @override
  String repeatTimesValue(String count) {
    return '$count kez';
  }

  @override
  String get repeatGap => 'Tekrar öncesi sessizlik';

  @override
  String get repeatGapNone => 'Yok';

  @override
  String repeatGapValue(String seconds) {
    return '$seconds sn';
  }

  @override
  String repeatRangeValue(String from, String to) {
    return '$from–$to. ayetler';
  }

  @override
  String get repeatRangeIdle => 'Aralık seçmek için önce okumayı başlatın.';

  @override
  String get look => 'Görünüm';

  @override
  String get colorsTheme => 'Renk teması';

  @override
  String get colorsNavyGold => 'Lacivert ve altın';

  @override
  String get colorsEmerald => 'Zümrüt';

  @override
  String get colorsIznik => 'İznik turkuazı';

  @override
  String get colorsSilver => 'Gümüş';

  @override
  String get colorsRose => 'Gül kurusu';

  @override
  String get colorsEarth => 'Toprak';

  @override
  String get background => 'Zemin';

  @override
  String get backgroundPlain => 'Düz';

  @override
  String get backgroundSky => 'Saate göre gökyüzü';

  @override
  String get backgroundNight => 'Gece';

  @override
  String get backgroundDawn => 'Şafak';

  @override
  String get backgroundDay => 'Gündüz';

  @override
  String get backgroundDusk => 'Akşam';

  @override
  String get backgroundPattern => 'Desen';

  @override
  String get backgroundMihrab => 'Mihrap';

  @override
  String get textSize => 'Yazı boyutu';

  @override
  String get arabicSize => 'Arapça yazı boyutu';

  @override
  String get arabicSizeHint => 'Meal aynı kalır.';

  @override
  String get mealSize => 'Meal yazı boyutu';

  @override
  String get mealSizeHint =>
      'Arapça aynı kalır. Uzun ayetler küçülmek yerine sayfa sayfa gösterilir.';

  @override
  String get previewArabic => 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';

  @override
  String get car => 'Araç';

  @override
  String get autoStart => 'Araç çalışınca aç';

  @override
  String get autoStartHint =>
      'Araç ya da ekran açıldığında uygulama kendiliğinden açılır.';

  @override
  String get autoStartNotice => 'Araç çalışınca Kur\'an-ı Kerim\'i açar';

  @override
  String get autoStartNeedsPermission =>
      'Android\'in uygulamayı kendiliğinden açabilmesi için \"Diğer uygulamaların üzerinde göster\" iznini açın.';

  @override
  String get autoStartAllow => 'İzin ver';

  @override
  String get preview => 'Önizleme';

  @override
  String get previewMeal => 'Rahmân ve Rahîm olan Allah\'ın adıyla';

  @override
  String textSizeValue(String percent) {
    return '%$percent';
  }

  @override
  String get showMeal => 'Meali göster';

  @override
  String get showMealHint => 'Ayetin altında meali gösterir.';

  @override
  String get followWords => 'Kelime takibi';

  @override
  String get followWordsHint => 'Okunan kelimeyi vurgular.';

  @override
  String get rangeStartEarlier => 'Başlangıç: önceki ayet';

  @override
  String get rangeStartLater => 'Başlangıç: sonraki ayet';

  @override
  String get rangeEndEarlier => 'Bitiş: önceki ayet';

  @override
  String get rangeEndLater => 'Bitiş: sonraki ayet';

  @override
  String get close => 'Kapat';

  @override
  String get searchHint => 'Arapça ya da meal içinde ara';

  @override
  String get noResults => 'Bulunamadı';

  @override
  String get juzs => 'Cüzler';

  @override
  String juzLabel(int n) {
    return '$n. Cüz';
  }

  @override
  String get translation => 'Meal';

  @override
  String get builtInMeal =>
      'Diyanet İşleri · Kur\'an Yolu Meali (uygulamayla gelen)';

  @override
  String get translationsOffline => 'Diğer mealler için internet gerekli.';

  @override
  String get clearSearch => 'Temizle';

  @override
  String get photos => 'Fotoğraf';

  @override
  String get photosTitle => 'Fotoğraf zemin';

  @override
  String get photosHelp =>
      'Fotoğraflar bu sayfa açılınca bir kez indirilir (yaklaşık 40 MB), sonra internetsiz de açılır.';

  @override
  String get photoNone => 'Fotoğraf yok';

  @override
  String get photoMosques => 'Camiler';

  @override
  String get photoInteriors => 'Cami içleri';

  @override
  String get photoNature => 'Doğa';

  @override
  String get photoHaram => 'Kâbe ve Harem';

  @override
  String get photoOther => 'Diğer';

  @override
  String get photosLoading => 'Fotoğraflar yükleniyor…';

  @override
  String get photosOffline => 'Fotoğraf listesi için internet gerekli.';

  @override
  String get photosUpdate => 'Fotoğrafları güncelle';

  @override
  String photosDownloading(int done, int total) {
    return 'Fotoğraflar indiriliyor: $done / $total';
  }

  @override
  String photosReady(int total) {
    return '$total fotoğrafın hepsi bu cihazda; internetsiz de açılır.';
  }

  @override
  String photosPartly(int done, int total) {
    return '$done / $total fotoğraf bu cihazda. Kalanlar için internete bağlanıp \"Fotoğrafları güncelle\" seçin.';
  }

  @override
  String get photosClear => 'İndirilen zeminleri sil';

  @override
  String photoFailed(String name) {
    return '$name indirilemedi. İnternet bağlantısını kontrol edin.';
  }
}
