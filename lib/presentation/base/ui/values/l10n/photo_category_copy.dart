import 'package:quran_app/domain/background/enums/background_category_enum.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';

/// A group of photos' heading.
String photoCategoryCopy(AppLocalizations t, BackgroundCategoryEnum c) =>
    switch (c) {
      BackgroundCategoryEnum.mosque => t.photoMosques,
      BackgroundCategoryEnum.interior => t.photoInteriors,
      BackgroundCategoryEnum.nature => t.photoNature,
      BackgroundCategoryEnum.haram => t.photoHaram,
      BackgroundCategoryEnum.other => t.photoOther,
    };
