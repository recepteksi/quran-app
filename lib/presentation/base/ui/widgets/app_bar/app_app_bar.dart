import 'package:material_ui/material_ui.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';

/// A page's top bar: its [title] and the way back.
class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppAppBar({required this.title, super.key});

  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(title: AppText(title));
}
