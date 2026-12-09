import 'package:injectable/injectable.dart';
import 'package:quran_app/core/failure/failure.dart';
import 'package:quran_app/domain/device/interfaces/auto_start_interface.dart';
import 'package:quran_app/domain/device/read_models/auto_start_read_model.dart';

/// Whether the app opens by itself when the device starts, and whether
/// Android allows it; off where it is not [supported] or cannot be read.
@injectable
final class ReadAutoStartUseCase {
  const ReadAutoStartUseCase(this._autoStart);

  final AutoStartInterface _autoStart;

  bool get supported => _autoStart.supported;

  Future<AutoStartReadModel> call() async => supported
      ? (await _autoStart.read()).fold(
          (Failure _) => AutoStartReadModel.off,
          (AutoStartReadModel m) => m,
        )
      : AutoStartReadModel.off;
}
