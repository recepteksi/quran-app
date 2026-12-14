import 'package:material_ui/material_ui.dart';
import 'package:quran_app/domain/background/read_models/background_images_read_model.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';

/// The chosen [photo] behind [child], darkened so text stays readable: the
/// upright crop on a tall screen, the wide one otherwise, decoded at the
/// screen's size (never the full file in memory) and covering it.
class PhotoBackdrop extends StatelessWidget {
  const PhotoBackdrop({required this.photo, required this.child, super.key});

  final BackgroundImagesReadModel photo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final double ratio = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final bool upright = box.maxHeight > box.maxWidth;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: AppPalette.background,
            image: DecorationImage(
              image: ResizeImage(
                MemoryImage(upright ? photo.portrait : photo.landscape),
                width: (box.maxWidth * ratio).round(),
                policy: ResizeImagePolicy.fit,
              ),
              fit: BoxFit.cover,
            ),
          ),
          child: ColoredBox(color: AppPalette.photoShade, child: child),
        );
      },
    );
  }
}
