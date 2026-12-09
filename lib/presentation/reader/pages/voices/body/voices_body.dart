import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/domain/quran/read_models/reader_option_read_model.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';
import 'package:quran_app/presentation/base/ui/widgets/app_bar/app_app_bar.dart';
import 'package:quran_app/presentation/base/ui/widgets/scaffold/app_scaffold.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';
import 'package:quran_app/presentation/reader/pages/voices/widgets/voice_card.dart';

/// What downloading is for, then one card per reader with files to download
/// (none on the web; quran.com readers are online only).
class VoicesBody extends StatelessWidget {
  const VoicesBody({required this.state, super.key});

  final ReaderReadyState state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations t = AppLocalizations.of(context);
    return AppScaffold(
      appBar: AppAppBar(title: t.voices),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.l),
        children: <Widget>[
          AppText(
            state.voicesSupported ? t.voicesHelp : t.webNoDownloads,
            style: const TextStyle(color: AppPalette.muted),
          ),
          const SizedBox(height: AppSpacing.m),
          if (state.voicesSupported)
            for (final ReaderOptionReadModel r in state.readers)
              if (r.voice.total > ValueConstants.zero)
                VoiceCard(reader: r, busy: state.downloadingId != null),
        ],
      ),
    );
  }
}
