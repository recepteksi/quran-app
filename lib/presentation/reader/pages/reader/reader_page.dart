import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/presentation/reader/pages/reader/body/reader_body.dart';

/// The reading page: what is read and by whom, the ayah with the word being
/// recited, the controls. Rebuilt on every [ReaderState].
class ReaderPage extends StatelessWidget {
  const ReaderPage({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<ReaderCubit, ReaderState>(
    builder: (BuildContext context, ReaderState state) =>
        ReaderBody(state: state),
  );
}
