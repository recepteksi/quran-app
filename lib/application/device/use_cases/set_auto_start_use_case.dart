import 'package:injectable/injectable.dart';
import 'package:quran_app/core/failure/failure.dart';
import 'package:quran_app/domain/device/interfaces/auto_start_interface.dart';
import 'package:quran_app/domain/device/read_models/auto_start_read_model.dart';

/// Turns opening by itself on or off (`channel` and `notice` are the
/// Android notification's words, in the user's language); answers the new
/// state, or `AutoStartReadModel.off` when Android refused.
@injectable
final class SetAutoStartUseCase {
  const SetAutoStartUseCase(this._autoStart);

  final AutoStartInterface _autoStart;

  Future<AutoStartReadModel> call({
    required bool enabled,
    required String channel,
    required String notice,
  }) async => (await _autoStart.set(
    enabled: enabled,
    channel: channel,
    notice: notice,
  )).fold((Failure _) => AutoStartReadModel.off, (AutoStartReadModel m) => m);
}
