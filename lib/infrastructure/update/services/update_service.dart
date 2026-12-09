import 'package:either_dart/either.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:quran_app/core/base/base_service.dart';
import 'package:quran_app/core/constants/char_constants.dart';
import 'package:quran_app/core/constants/failure_message_key.dart';
import 'package:quran_app/core/failure/failure.dart';
import 'package:quran_app/domain/update/enums/update_result_enum.dart';
import 'package:quran_app/domain/update/interfaces/update_service_interface.dart';
import 'package:quran_app/domain/update/read_models/update_check_read_model.dart';

/// The Android self-update. [url] (set at build time, `--dart-define
/// UPDATE_URL=…`) is the Drive file naming the newest version; the Android
/// side (`Updater.kt`, channel [_channelName]) downloads, checks (SHA-256,
/// package, version) and installs it.
@LazySingleton(as: UpdateServiceInterface)
final class UpdateService extends BaseService
    implements UpdateServiceInterface {
  const UpdateService();

  static const String url = String.fromEnvironment('UPDATE_URL');
  static const String _channelName = 'quran_app/update';
  static const String _check = 'check';
  static const String _errorPrefix = 'error:';
  static const MethodChannel _channel = MethodChannel(_channelName);

  @override
  bool get supported =>
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android &&
      url.isNotEmpty;

  @override
  Future<Either<Failure, UpdateCheckReadModel>> check({
    required bool force,
  }) async {
    if (!supported) {
      return const Left<Failure, UpdateCheckReadModel>(
        UnavailableFailure(FailureMessageKey.updateNotConfigured),
      );
    }
    return guard(
      () async => _read(
        await _channel.invokeMethod<Map<Object?, Object?>>(
          _check,
          <String, Object>{'url': url, 'force': force},
        ),
      ),
      const NetworkFailure(FailureMessageKey.network),
    );
  }

  static UpdateCheckReadModel _read(Map<Object?, Object?>? m) {
    final String result = '${m?['result'] ?? _errorPrefix}';
    final UpdateResultEnum kind =
        UpdateResultEnum.values
            .where((UpdateResultEnum r) => r.name == result)
            .firstOrNull ??
        UpdateResultEnum.error;
    return UpdateCheckReadModel(
      result: kind,
      detail: kind == UpdateResultEnum.error
          ? result.replaceFirst(_errorPrefix, CharConstants.empty)
          : '${m?['version'] ?? CharConstants.empty}',
    );
  }
}
