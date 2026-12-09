import 'package:either_dart/either.dart';
import 'package:quran_app/core/failure/failure.dart';
import 'package:quran_app/domain/device/read_models/auto_start_read_model.dart';

/// The app opening itself when the device starts or wakes (Android only:
/// [supported] is false elsewhere). [set] turns it on or off; `notice` is
/// the line the Android notification shows while it waits for the device
/// to wake. [openPermission] opens the system page for "display over other
/// apps", which Android 10+ needs before an app may open itself.
abstract interface class AutoStartInterface {
  bool get supported;

  Future<Either<Failure, AutoStartReadModel>> read();

  Future<Either<Failure, AutoStartReadModel>> set({
    required bool enabled,
    required String channel,
    required String notice,
  });

  Future<Either<Failure, bool>> openPermission();
}
