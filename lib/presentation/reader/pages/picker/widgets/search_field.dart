import 'package:material_ui/material_ui.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_radii.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/widgets/buttons/app_icon_button.dart';

/// The search box at the top of the choice page: [hint] while empty,
/// [onChanged] on every letter, a clear button ([clear] its tooltip) once
/// something is typed.
class SearchField extends StatefulWidget {
  const SearchField({
    required this.hint,
    required this.clear,
    required this.onChanged,
    super.key,
  });

  final String hint;
  final String clear;
  final ValueChanged<String> onChanged;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _clear() {
    _text.clear();
    widget.onChanged(_text.text);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.m,
      AppSpacing.m,
      AppSpacing.m,
      AppSpacing.xxs,
    ),
    sliver: SliverToBoxAdapter(
      child: TextField(
        controller: _text,
        textInputAction: TextInputAction.search,
        onChanged: (String v) {
          widget.onChanged(v);
          setState(() {});
        },
        decoration: InputDecoration(
          hintText: widget.hint,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _text.text.isEmpty
              ? null
              : AppIconButton(
                  icon: Icons.close,
                  tooltip: widget.clear,
                  onPressed: _clear,
                ),
          filled: true,
          fillColor: AppPalette.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadii.tile),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    ),
  );
}
