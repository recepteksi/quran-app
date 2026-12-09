import 'package:quran_app/domain/quran/enums/reading_speed_enum.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';

/// A speed as the listener reads it ("1,5×").
String speedCopy(AppLocalizations t, ReadingSpeedEnum speed) => switch (speed) {
  ReadingSpeedEnum.half => t.speedHalf,
  ReadingSpeedEnum.slow => t.speedSlow,
  ReadingSpeedEnum.normal => t.speedNormal,
  ReadingSpeedEnum.brisk => t.speedBrisk,
  ReadingSpeedEnum.fast => t.speedFast,
  ReadingSpeedEnum.twice => t.speedTwice,
};
