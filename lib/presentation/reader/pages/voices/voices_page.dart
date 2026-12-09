import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/presentation/reader/pages/voices/body/voices_body.dart';

/// Each reader's voices on this device: download, stop, delete.
class VoicesPage extends StatelessWidget {
  const VoicesPage({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<ReaderCubit, ReaderState>(
    builder: (BuildContext context, ReaderState state) =>
        state is ReaderReadyState
        ? VoicesBody(state: state)
        : const SizedBox.shrink(),
  );
}
