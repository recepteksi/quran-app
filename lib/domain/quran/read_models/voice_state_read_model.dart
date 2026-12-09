import 'package:quran_app/core/base/base_read_model.dart';
import 'package:quran_app/core/constants/value_constants.dart';

/// One reader's voices on this device.
///
/// [total] files can be downloaded, [onDevice] of them are, taking [bytes];
/// [allBytes] is the size of all of them; [received] counts the bytes of the
/// file being downloaded; [error] is why the last download stopped (a
/// `FailureMessageKey`).
final class VoiceStateReadModel extends BaseReadModel {
  const VoiceStateReadModel({
    required this.total,
    required this.onDevice,
    required this.bytes,
    this.allBytes = ValueConstants.zero,
    this.downloading = false,
    this.received = ValueConstants.zero,
    this.error,
  });

  static const VoiceStateReadModel none = VoiceStateReadModel(
    total: ValueConstants.zero,
    onDevice: ValueConstants.zero,
    bytes: ValueConstants.zero,
  );

  final int total;
  final int onDevice;
  final int bytes;
  final int allBytes;
  final bool downloading;
  final int received;
  final String? error;

  bool get complete => total > ValueConstants.zero && onDevice >= total;

  @override
  List<Object?> get props => <Object?>[
    total,
    onDevice,
    bytes,
    allBytes,
    downloading,
    received,
    error,
  ];
}
