import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/presentation/reader/pages/settings/body/settings_body.dart';

/// Language, update check (Android), version and credits.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<ReaderCubit, ReaderState>(
    builder: (BuildContext context, ReaderState state) =>
        state is ReaderReadyState
        ? SettingsBody(state: state)
        : const SizedBox.shrink(),
  );
}
