import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/presentation/reader/pages/picker/body/picker_body.dart';

/// What to read: the reader's passages, then the 114 surahs.
class PickerPage extends StatelessWidget {
  const PickerPage({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<ReaderCubit, ReaderState>(
    builder: (BuildContext context, ReaderState state) =>
        state is ReaderReadyState
        ? PickerBody(state: state)
        : const SizedBox.shrink(),
  );
}
