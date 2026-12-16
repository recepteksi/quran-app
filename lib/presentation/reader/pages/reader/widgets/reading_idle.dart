import 'package:material_ui/material_ui.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_radii.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';

/// The hint shown while nothing is being read; over a photo on its own
/// see-through box ([boxed]).
class ReadingIdle extends StatelessWidget {
  const ReadingIdle({required this.boxed, super.key});

  final bool boxed;

  @override
  Widget build(BuildContext context) => Center(
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: boxed ? AppPalette.photoBox : AppPalette.none,
        borderRadius: BorderRadius.circular(AppRadii.panel),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s,
        ),
        child: AppText(
          AppLocalizations.of(context).idle,
          style: const TextStyle(color: AppPalette.muted),
        ),
      ),
    ),
  );
}
