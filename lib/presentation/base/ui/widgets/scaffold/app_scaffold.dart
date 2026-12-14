import 'package:material_ui/material_ui.dart';
import 'package:quran_app/domain/background/read_models/background_images_read_model.dart';
import 'package:quran_app/domain/settings/enums/reader_background_enum.dart';
import 'package:quran_app/presentation/base/ui/widgets/canvas/app_background.dart';
import 'package:quran_app/presentation/base/ui/widgets/canvas/photo_backdrop.dart';

/// A page: an optional [appBar] and the [body] inside the safe area. With a
/// [background] the chosen sky or colour fills the whole screen behind it
/// (under notches and system bars too); a [photo] takes its place when one
/// is chosen. The body stays in the safe area.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.body,
    super.key,
    this.appBar,
    this.background,
    this.photo,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final ReaderBackgroundEnum? background;
  final BackgroundImagesReadModel? photo;

  @override
  Widget build(BuildContext context) {
    final Widget safe = SafeArea(child: body);
    final ReaderBackgroundEnum? b = background;
    final BackgroundImagesReadModel? p = photo;
    return Scaffold(
      appBar: appBar,
      body: p != null
          ? PhotoBackdrop(photo: p, child: safe)
          : b == null
          ? safe
          : AppBackground(background: b, child: safe),
    );
  }
}
