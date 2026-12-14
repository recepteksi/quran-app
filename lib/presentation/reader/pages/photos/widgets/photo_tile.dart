import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/widgets/tiles/app_picture_tile.dart';

/// One photo to choose: its [preview] (a plain surface until it has come),
/// its [label]; a spinner while [busy] downloading, the check while
/// [selected].
class PhotoTile extends StatelessWidget {
  const PhotoTile({
    required this.preview,
    required this.label,
    required this.selected,
    required this.busy,
    required this.onTap,
    super.key,
  });

  final Uint8List? preview;
  final String label;
  final bool selected;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Uint8List? bytes = preview;
    return AppPictureTile(
      picture: bytes == null
          ? ColoredBox(color: AppPalette.background)
          : Image.memory(
              bytes,
              fit: BoxFit.cover,
              cacheWidth: AppSizes.previewCacheWidth,
              gaplessPlayback: true,
            ),
      label: label,
      selected: selected,
      busy: busy,
      onTap: onTap,
    );
  }
}
