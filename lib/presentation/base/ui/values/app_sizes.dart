/// The app's measurements. [touch] is the smallest thing a finger presses
/// (big enough for a car screen); [play] the round play button, ringed by
/// a [loadingStroke] line while the audio loads. Controls
/// get the volume slider beside them from [wideFrom] logical pixels.
/// Forms, lists and sheets are never wider than [contentMaxWidth]; grids of
/// choices take tiles up to [swatchMaxWidth] wide ([previewTile] tall when
/// they show a picture), small options
/// [optionWidth]; a sheet takes at most [sheetMaxHeight] of the window. Width classes (Material 3,
/// see docs/RESPONSIVE.md): compact below [medium], then [expanded],
/// [large], [extraLarge].
abstract final class AppSizes {
  static const double touch = 56;
  static const double play = 72;
  static const double iconPlay = 40;
  static const double loadingStroke = 3;
  static const double icon = 30;
  static const double iconControl = 32;
  static const double iconStep = 40;
  static const double textControl = 20;
  static const double sliderTrack = 6;
  static const double noticeHeight = 24;
  static const double wideFrom = 640;
  static const double medium = 600;
  static const double expanded = 840;
  static const double large = 1200;
  static const double extraLarge = 1600;
  static const double contentMaxWidth = 720;
  static const double swatchMaxWidth = 200;
  static const double swatch = 28;
  static const double previewTile = 120;
  static const int previewCacheWidth = 480;
  static const double iconSmall = 20;
  static const double badgeText = 11;
  static const double optionWidth = 104;
  static const double sheetMaxHeight = .9;
  static const double tileMaxWidth = 260;
  static const double ayahTileMaxWidth = 64;
  static const double ayahDialogWidth = 520;
  static const double textTitle = 20;
  static const double textName = 18;
  static const double textBody = 16;
  static const double textSmall = 14;
  static const double textCaption = 13;
  static const double previewArabic = 28;
  static const double arabicLineHeight = 1.75;
  static const String arabicFont = 'AmiriQuran';
  static const String arabicFontPackage = 'quran_sync';
}
