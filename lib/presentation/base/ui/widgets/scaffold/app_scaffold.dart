import 'package:material_ui/material_ui.dart';
import 'package:quran_app/domain/settings/enums/reader_background_enum.dart';
import 'package:quran_app/presentation/base/ui/widgets/canvas/app_background.dart';

/// A page: an optional [appBar] and the [body] inside the safe area. With a
/// [background] the chosen sky or colour fills the whole screen behind it
/// (under notches and system bars too); the body stays in the safe area.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.body,
    super.key,
    this.appBar,
    this.background,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final ReaderBackgroundEnum? background;

  @override
  Widget build(BuildContext context) {
    final Widget safe = SafeArea(child: body);
    final ReaderBackgroundEnum? b = background;
    return Scaffold(
      appBar: appBar,
      body: b == null ? safe : AppBackground(background: b, child: safe),
    );
  }
}
