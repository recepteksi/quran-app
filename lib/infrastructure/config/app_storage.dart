import 'package:quran_app/infrastructure/platform/voice_files_interface.dart';

/// The device's storage, opened once before the app runs: the downloaded
/// [voices] (null on the web, which keeps none).
final class AppStorage {
  const AppStorage({required this.voices});

  final VoiceFilesInterface? voices;
}
