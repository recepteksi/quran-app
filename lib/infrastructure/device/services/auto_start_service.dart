import 'package:either_dart/either.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:quran_app/core/base/base_service.dart';
import 'package:quran_app/core/constants/failure_message_key.dart';
import 'package:quran_app/core/failure/failure.dart';
import 'package:quran_app/domain/device/interfaces/auto_start_interface.dart';
import 'package:quran_app/domain/device/read_models/auto_start_read_model.dart';

/// [AutoStartInterface] through the Android channel [_channelName]
/// (`AutoStart.kt`: the boot receiver and the screen-on watcher).
@LazySingleton(as: AutoStartInterface)
final class AutoStartService extends BaseService implements AutoStartInterface {
  const AutoStartService();

  static const String _channelName = 'quran_app/autostart';
  static const String _read = 'read';
  static const String _set = 'set';
  static const String _openPermission = 'openPermission';
  static const MethodChannel _channel = MethodChannel(_channelName);
  static const Failure _failure = UnavailableFailure(
    FailureMessageKey.unexpected,
  );

  @override
  bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<Either<Failure, AutoStartReadModel>> read() => guard(
    () async =>
        _model(await _channel.invokeMethod<Map<Object?, Object?>>(_read)),
    _failure,
  );

  @override
  Future<Either<Failure, AutoStartReadModel>> set({
    required bool enabled,
    required String channel,
    required String notice,
  }) => guard(
    () async => _model(
      await _channel.invokeMethod<Map<Object?, Object?>>(_set, <String, Object>{
        'enabled': enabled,
        'channel': channel,
        'notice': notice,
      }),
    ),
    _failure,
  );

  @override
  Future<Either<Failure, bool>> openPermission() => guard(
    () async => await _channel.invokeMethod<bool>(_openPermission) ?? false,
    _failure,
  );

  static AutoStartReadModel _model(Map<Object?, Object?>? m) =>
      AutoStartReadModel(
        enabled: m?['enabled'] == true,
        canOpen: m?['canOpen'] == true,
      );
}
