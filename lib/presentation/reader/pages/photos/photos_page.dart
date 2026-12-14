import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/presentation/reader/pages/photos/body/photos_body.dart';

/// Photo backgrounds: the site's photos to choose from, "no photo", and
/// deleting what was downloaded. Opening it fetches the list and previews.
class PhotosPage extends StatefulWidget {
  const PhotosPage({super.key});

  @override
  State<PhotosPage> createState() => _PhotosPageState();
}

class _PhotosPageState extends State<PhotosPage> {
  @override
  void initState() {
    super.initState();
    context.read<ReaderCubit>().openPhotos();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<ReaderCubit, ReaderState>(
    builder: (BuildContext context, ReaderState state) =>
        state is ReaderReadyState
        ? PhotosBody(state: state)
        : const SizedBox.shrink(),
  );
}
