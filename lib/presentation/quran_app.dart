import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/domain/settings/enums/app_language_enum.dart';
import 'package:quran_app/domain/settings/enums/reader_colors_enum.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_theme.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';
import 'package:quran_app/presentation/reader/pages/reader/reader_page.dart';

/// The app: the reading page first; the app's language and colour theme
/// follow the settings (rebuilt only when one of them changes).
class QuranApp extends StatelessWidget {
  const QuranApp({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocSelector<
        ReaderCubit,
        ReaderState,
        (AppLanguageEnum, ReaderColorsEnum)
      >(
        selector: (ReaderState s) => (
          s.language,
          s is ReaderReadyState ? s.settings.colors : ReaderColorsEnum.navyGold,
        ),
        builder:
            (BuildContext context, (AppLanguageEnum, ReaderColorsEnum) look) {
              final (AppLanguageEnum language, ReaderColorsEnum colors) = look;
              AppPalette.apply(colors);
              return MaterialApp(
                onGenerateTitle: (BuildContext c) =>
                    AppLocalizations.of(c).appTitle,
                debugShowCheckedModeBanner: false,
                theme: AppTheme.dark,
                locale: Locale(language.name),
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                  AppLocalizations.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                ],
                home: const ReaderPage(),
              );
            },
      );
}
