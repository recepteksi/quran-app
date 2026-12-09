import 'package:quran_app/infrastructure/platform/voice_files_interface.dart';

/// The browser keeps no voice files: it plays from the internet.
abstract final class PlatformVoiceFiles {
  static Future<VoiceFilesInterface?> open() async => null;
}
