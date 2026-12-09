import 'package:material_ui/material_ui.dart';
import 'package:quran_app/presentation/base/ui/values/app_button_kind_enum.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';

/// A labelled button in one of the [AppButtonKindEnum] strengths, at least
/// [AppSizes.touch] tall; [color] tints its label, [fontSize] enlarges it. A null [onPressed] shows
/// it disabled.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.kind = AppButtonKindEnum.filled,
    this.color,
    this.fontSize,
  });

  static const ButtonStyle _style = ButtonStyle(
    minimumSize: WidgetStatePropertyAll<Size>(
      Size(AppSizes.touch, AppSizes.touch),
    ),
    textStyle: WidgetStatePropertyAll<TextStyle>(
      TextStyle(fontSize: AppSizes.textBody),
    ),
  );

  final String label;
  final VoidCallback? onPressed;
  final AppButtonKindEnum kind;
  final Color? color;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final Widget child = AppText(label);
    final Color? c = color;
    final double? f = fontSize;
    ButtonStyle style = c == null
        ? _style
        : _style.copyWith(foregroundColor: WidgetStatePropertyAll<Color>(c));
    if (f != null) {
      style = style.copyWith(
        textStyle: WidgetStatePropertyAll<TextStyle>(TextStyle(fontSize: f)),
      );
    }
    return switch (kind) {
      AppButtonKindEnum.filled => FilledButton(
        onPressed: onPressed,
        style: style,
        child: child,
      ),
      AppButtonKindEnum.tonal => FilledButton.tonal(
        onPressed: onPressed,
        style: style,
        child: child,
      ),
      AppButtonKindEnum.outlined => OutlinedButton(
        onPressed: onPressed,
        style: style,
        child: child,
      ),
      AppButtonKindEnum.text => TextButton(
        onPressed: onPressed,
        style: style,
        child: child,
      ),
    };
  }
}
