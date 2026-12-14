import 'package:quran_app/infrastructure/platform/photo_files_interface.dart';
import 'package:quran_app/infrastructure/platform/voice_files_interface.dart';

/// The device's storage, opened once before the app runs: the downloaded
/// [voices] (null on the web, which keeps none) and background [photos]
/// (null where no folder could be opened).
final class AppStorage {
  const AppStorage({required this.voices, this.photos});

  final VoiceFilesInterface? voices;
  final PhotoFilesInterface? photos;
}
