import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/domain/quran/enums/voice_action_enum.dart';
import 'package:quran_app/domain/quran/read_models/reader_option_read_model.dart';
import 'package:quran_app/domain/quran/read_models/voice_state_read_model.dart';
import 'package:quran_app/presentation/base/ui/values/app_button_kind_enum.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/failure_copy.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/size_copy.dart';
import 'package:quran_app/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';

/// One reader's files: how many are on the device and their size, the
/// progress while downloading, why a download stopped; download (when
/// nothing else downloads), stop, or delete after a confirmation.
class VoiceCard extends StatelessWidget {
  const VoiceCard({required this.reader, required this.busy, super.key});

  final ReaderOptionReadModel reader;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations t = AppLocalizations.of(context);
    final ReaderCubit cubit = context.read<ReaderCubit>();
    final VoiceStateReadModel v = reader.voice;
    const TextStyle muted = TextStyle(color: AppPalette.muted);
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.m),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AppText(
              reader.name,
              style: const TextStyle(fontSize: AppSizes.textName),
            ),
            const SizedBox(height: AppSpacing.xxs),
            AppText(
              v.downloading
                  ? t.downloading(
                      '${v.onDevice}',
                      '${v.total}',
                      sizeCopy(t, v.bytes + v.received),
                    )
                  : t.onDevice(
                      '${v.onDevice}',
                      '${v.total}',
                      sizeCopy(t, v.bytes),
                    ),
              style: muted,
            ),
            if (!v.complete && v.allBytes > ValueConstants.zero)
              AppText(t.downloadSize(sizeCopy(t, v.allBytes)), style: muted),
            if (v.downloading) ...<Widget>[
              const SizedBox(height: AppSpacing.s),
              LinearProgressIndicator(
                value: v.total == ValueConstants.zero
                    ? null
                    : v.onDevice / v.total,
                color: AppPalette.accent,
                backgroundColor: AppPalette.line,
              ),
            ],
            if (v.error case final String key)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s),
                child: AppText(
                  t.downloadFailed(failureCopy(t, key)),
                  style: TextStyle(color: AppPalette.accent),
                ),
              ),
            const SizedBox(height: AppSpacing.s),
            Wrap(
              spacing: AppSpacing.s,
              children: <Widget>[
                if (v.downloading)
                  AppButton(
                    label: t.stop,
                    kind: AppButtonKindEnum.outlined,
                    onPressed: () =>
                        cubit.voice(VoiceActionEnum.stop, reader.id),
                  )
                else if (!v.complete)
                  AppButton(
                    label: t.download,
                    onPressed: busy
                        ? null
                        : () =>
                              cubit.voice(VoiceActionEnum.download, reader.id),
                  ),
                if (v.onDevice > ValueConstants.zero)
                  AppButton(
                    label: t.delete,
                    kind: AppButtonKindEnum.text,
                    onPressed: () => _confirmDelete(context, cubit, t),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    ReaderCubit cubit,
    AppLocalizations t,
  ) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        content: AppText(t.deleteConfirm(reader.name)),
        actions: <Widget>[
          AppButton(
            label: t.cancel,
            kind: AppButtonKindEnum.text,
            onPressed: () => Navigator.pop(context, false),
          ),
          AppButton(
            label: t.delete,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    if (ok ?? false) await cubit.voice(VoiceActionEnum.delete, reader.id);
  }
}
