import 'package:quran_app/core/base/base_read_model.dart';

/// Opening the app by itself when the device starts (a car's head unit:
/// the ignition). [enabled]: the user's choice (off until turned on).
/// [canOpen]: Android lets the app open from the background (from Android
/// 10, only with "display over other apps").
final class AutoStartReadModel extends BaseReadModel {
  const AutoStartReadModel({required this.enabled, required this.canOpen});

  static const AutoStartReadModel off = AutoStartReadModel(
    enabled: false,
    canOpen: false,
  );

  final bool enabled;
  final bool canOpen;

  @override
  List<Object?> get props => <Object?>[enabled, canOpen];
}
