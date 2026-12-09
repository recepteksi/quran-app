import 'package:quran_app/domain/quran/enums/repeat_mode_enum.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';

/// What a repeater mode does, in one line under its name.
String repeatHintCopy(AppLocalizations t, RepeatModeEnum mode) =>
    switch (mode) {
      RepeatModeEnum.off => t.repeatOffHint,
      RepeatModeEnum.ayah => t.repeatAyahHint,
      RepeatModeEnum.range => t.repeatRangeHint,
      RepeatModeEnum.all => t.repeatAllHint,
    };
