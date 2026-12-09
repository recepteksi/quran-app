import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/domain/quran/read_models/translation_option_read_model.dart';
import 'package:quran_app/domain/settings/rules/settings_rules.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';

/// Picks the meal: the bundled one first, then quran.com's translations
/// (the app language's own on top), fetched when the sheet opens. Offline
/// it says the list needs the internet. Scrolls; never taller than the
/// window.
class TranslationSheet extends StatelessWidget {
  const TranslationSheet({super.key});

  static Future<void> show(BuildContext context) {
    final ReaderCubit cubit = context.read<ReaderCubit>();
    unawaited(cubit.loadTranslations());
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider<ReaderCubit>.value(
        value: cubit,
        child: const TranslationSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<ReaderCubit, ReaderState>(
    builder: (BuildContext context, ReaderState state) {
      final AppLocalizations t = AppLocalizations.of(context);
      final ReaderCubit cubit = context.read<ReaderCubit>();
      if (state is! ReaderReadyState) return const SizedBox.shrink();
      final int chosen = state.settings.translation;
      const TextStyle muted = TextStyle(color: AppPalette.muted);
      void choose(int id, String name) {
        unawaited(cubit.chooseTranslation(id, name: name));
        Navigator.of(context).pop();
      }

      Widget tile(int id, String name, String? detail) => ListTile(
        minTileHeight: AppSizes.touch,
        title: AppText(name),
        subtitle: detail == null ? null : AppText(detail, style: muted),
        trailing: id == chosen
            ? Icon(Icons.check, color: AppPalette.accent)
            : null,
        onTap: () => choose(id, name),
      );

      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight:
              MediaQuery.sizeOf(context).height * AppSizes.sheetMaxHeight,
        ),
        child: ListView(
          shrinkWrap: true,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(AppSpacing.l),
              child: AppText(
                t.translation,
                style: TextStyle(
                  color: AppPalette.accent,
                  fontSize: AppSizes.textBody,
                ),
              ),
            ),
            tile(SettingsRules.bundledMeal, t.builtInMeal, null),
            if (state.loadingTranslations)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.l),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (state.translations.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: AppText(t.translationsOffline, style: muted),
              )
            else
              for (final TranslationOptionReadModel o in state.translations)
                tile(o.id, o.name, o.language),
          ],
        ),
      );
    },
  );
}
