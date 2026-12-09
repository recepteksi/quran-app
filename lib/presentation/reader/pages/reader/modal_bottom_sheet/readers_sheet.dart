import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/core/constants/char_constants.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/domain/quran/read_models/reader_option_read_model.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';

/// Picks the reader; each row says whether they recorded passages.
class ReadersSheet extends StatelessWidget {
  const ReadersSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    builder: (_) => BlocProvider<ReaderCubit>.value(
      value: context.read<ReaderCubit>(),
      child: const ReadersSheet(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations t = AppLocalizations.of(context);
    final ReaderCubit cubit = context.read<ReaderCubit>();
    final ReaderState s = cubit.state;
    if (s is! ReaderReadyState) return const SizedBox.shrink();
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: AppText(
              t.readers,
              style: TextStyle(
                color: AppPalette.accent,
                fontSize: AppSizes.textBody,
              ),
            ),
          ),
          for (final ReaderOptionReadModel r in s.readers)
            ListTile(
              minTileHeight: AppSizes.touch,
              title: AppText(r.name),
              subtitle: AppText(
                r.passageCount == ValueConstants.zero
                    ? t.wholeQuran
                    : '${t.wholeQuran}${CharConstants.middotSpaced}${t.passageCount('${r.passageCount}')}',
                style: const TextStyle(color: AppPalette.muted),
              ),
              trailing: r.id == s.readerId
                  ? Icon(Icons.check, color: AppPalette.accent)
                  : null,
              onTap: () {
                cubit.chooseReciter(r.id);
                Navigator.of(context).pop();
              },
            ),
        ],
      ),
    );
  }
}
