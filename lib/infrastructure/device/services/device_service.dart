import 'package:injectable/injectable.dart';
import 'package:quran_app/core/base/base_service.dart';
import 'package:quran_app/core/constants/failure_message_key.dart';
import 'package:quran_app/core/failure/failure.dart';
import 'package:quran_app/domain/device/interfaces/device_interface.dart';
import 'package:quran_app/infrastructure/platform/device_bridge.dart';

/// [DeviceInterface] through the platform's bridge; a failed lookup means
/// offline.
@LazySingleton(as: DeviceInterface)
final class DeviceService extends BaseService implements DeviceInterface {
  const DeviceService();

  @override
  Future<bool> isOnline() async => (await guard(
    DeviceBridge.online,
    const NetworkFailure(FailureMessageKey.network),
  )).fold((Failure _) => false, (bool online) => online);
}
