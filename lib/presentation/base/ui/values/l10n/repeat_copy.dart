import 'package:quran_app/domain/quran/enums/repeat_mode_enum.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';

/// A repeater mode's name.
String repeatCopy(AppLocalizations t, RepeatModeEnum mode) => switch (mode) {
  RepeatModeEnum.off => t.repeatOff,
  RepeatModeEnum.ayah => t.repeatAyah,
  RepeatModeEnum.range => t.repeatRange,
  RepeatModeEnum.all => t.repeatAll,
};
