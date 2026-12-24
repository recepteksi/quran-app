import 'package:either_dart/either.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:quran_app/core/base/base_service.dart';
import 'package:quran_app/core/constants/failure_message_key.dart';
import 'package:quran_app/core/failure/failure.dart';
import 'package:quran_app/domain/update/enums/update_result_enum.dart';
import 'package:quran_app/domain/update/interfaces/update_service_interface.dart';
import 'package:quran_app/domain/update/read_models/update_check_read_model.dart';
import 'package:self_update/self_update.dart';

/// The Android self-update. [url] (set at build time, `--dart-define
/// UPDATE_URL=…`) is the Drive file naming the newest version; the
/// `self_update` plugin downloads, checks (SHA-256, package, version) and
/// installs it. A copy from Google Play is left to Play, without a request.
@LazySingleton(as: UpdateServiceInterface)
final class UpdateService extends BaseService
    implements UpdateServiceInterface {
  const UpdateService();

  static const String url = String.fromEnvironment('UPDATE_URL');
  static const String _userAgent = 'QuranApp';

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
        await SelfUpdate.check(
          Uri.parse(url),
          force: force,
          askStore: false,
          userAgent: _userAgent,
        ),
      ),
      const NetworkFailure(FailureMessageKey.network),
    );
  }

  static UpdateCheckReadModel _read(UpdateAnswer a) {
    final UpdateResultEnum kind = switch (a.result) {
      UpdateResult.none || UpdateResult.inStore => UpdateResultEnum.none,
      UpdateResult.installing => UpdateResultEnum.installing,
      UpdateResult.needsPermission => UpdateResultEnum.needsPermission,
      UpdateResult.blocked => UpdateResultEnum.blocked,
      UpdateResult.error || UpdateResult.unsupported => UpdateResultEnum.error,
    };
    return UpdateCheckReadModel(
      result: kind,
      detail: kind == UpdateResultEnum.error ? a.why : a.version,
    );
  }
}
