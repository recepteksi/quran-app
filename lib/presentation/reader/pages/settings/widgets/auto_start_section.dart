import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/domain/device/read_models/auto_start_read_model.dart';
import 'package:quran_app/presentation/base/ui/values/app_button_kind_enum.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';
import 'package:quran_app/presentation/base/ui/widgets/buttons/app_button.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';

/// "Open when the car starts" (off until turned on). While it is on but
/// Android does not let the app open itself, a line says why and a button
/// opens the permission page; coming back to the app reads the state again.
class AutoStartSection extends StatefulWidget {
  const AutoStartSection({required this.autoStart, super.key});

  final AutoStartReadModel autoStart;

  @override
  State<AutoStartSection> createState() => _AutoStartSectionState();
}

class _AutoStartSectionState extends State<AutoStartSection> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => context.read<ReaderCubit>().refreshAutoStart(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations t = AppLocalizations.of(context);
    final ReaderCubit cubit = context.read<ReaderCubit>();
    final AutoStartReadModel a = widget.autoStart;
    const TextStyle muted = TextStyle(color: AppPalette.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: AppText(t.autoStart),
          subtitle: AppText(t.autoStartHint, style: muted),
          value: a.enabled,
          onChanged: (bool v) => cubit.setAutoStart(
            enabled: v,
            channel: t.autoStart,
            notice: t.autoStartNotice,
          ),
        ),
        if (a.enabled && !a.canOpen) ...<Widget>[
          AppText(t.autoStartNeedsPermission, style: muted),
          const SizedBox(height: AppSpacing.s),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(
              label: t.autoStartAllow,
              kind: AppButtonKindEnum.tonal,
              onPressed: cubit.openAutoStartPermission,
            ),
          ),
        ],
      ],
    );
  }
}
