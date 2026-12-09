import 'package:injectable/injectable.dart';
import 'package:quran_app/domain/device/interfaces/auto_start_interface.dart';

/// Opens Android's "display over other apps" page for this app, which
/// Android 10+ needs before the app may open itself.
@injectable
final class OpenAutoStartPermissionUseCase {
  const OpenAutoStartPermissionUseCase(this._autoStart);

  final AutoStartInterface _autoStart;

  Future<void> call() async {
    await _autoStart.openPermission();
  }
}
