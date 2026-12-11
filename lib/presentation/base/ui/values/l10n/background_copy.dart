import 'package:quran_app/domain/settings/enums/reader_background_enum.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';

/// A background's name.
String backgroundCopy(AppLocalizations t, ReaderBackgroundEnum background) =>
    switch (background) {
      ReaderBackgroundEnum.plain => t.backgroundPlain,
      ReaderBackgroundEnum.sky => t.backgroundSky,
      ReaderBackgroundEnum.night => t.backgroundNight,
      ReaderBackgroundEnum.dawn => t.backgroundDawn,
      ReaderBackgroundEnum.day => t.backgroundDay,
      ReaderBackgroundEnum.dusk => t.backgroundDusk,
      ReaderBackgroundEnum.pattern => t.backgroundPattern,
      ReaderBackgroundEnum.mihrab => t.backgroundMihrab,
    };
