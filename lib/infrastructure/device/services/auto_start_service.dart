import 'package:either_dart/either.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:open_on_wake/open_on_wake.dart';
import 'package:quran_app/core/base/base_service.dart';
import 'package:quran_app/core/constants/failure_message_key.dart';
import 'package:quran_app/core/failure/failure.dart';
import 'package:quran_app/domain/device/interfaces/auto_start_interface.dart';
import 'package:quran_app/domain/device/read_models/auto_start_read_model.dart';

/// [AutoStartInterface] through the `open_on_wake` plugin (a boot receiver and
/// a screen-on watcher).
@LazySingleton(as: AutoStartInterface)
final class AutoStartService extends BaseService implements AutoStartInterface {
  const AutoStartService();

  static const Failure _failure = UnavailableFailure(
    FailureMessageKey.unexpected,
  );

  @override
  bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<Either<Failure, AutoStartReadModel>> read() => guard(_ask, _failure);

  @override
  Future<Either<Failure, AutoStartReadModel>> set({
    required bool enabled,
    required String channel,
    required String notice,
  }) => guard(() async {
    if (enabled) {
      await OpenOnWake.enable(text: notice, channelName: channel);
    } else {
      await OpenOnWake.disable();
    }
    return _ask();
  }, _failure);

  @override
  Future<Either<Failure, bool>> openPermission() =>
      guard(OpenOnWake.requestPermission, _failure);

  static Future<AutoStartReadModel> _ask() async {
    final OpenOnWakeStatus s = await OpenOnWake.status();
    return AutoStartReadModel(enabled: s.enabled, canOpen: s.allowed);
  }
}
