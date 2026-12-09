import 'package:injectable/injectable.dart';
import 'package:quran_app/domain/quran/enums/voice_action_enum.dart';
import 'package:quran_app/domain/quran/interfaces/quran_session_interface.dart';
import 'package:quran_app/domain/quran/interfaces/voice_downloads_interface.dart';
import 'package:quran_app/domain/settings/interfaces/settings_repository_interface.dart';

/// Downloads, stops or deletes a reader's files. A download starts at the
/// surah being read, so what is heard next is on the device first.
@injectable
final class ManageVoiceUseCase {
  const ManageVoiceUseCase(this._quran, this._settings);

  final QuranSessionInterface _quran;
  final SettingsRepositoryInterface _settings;

  Future<void> call(VoiceActionEnum action, String readerId) async {
    if (!_quran.available) return;
    final VoiceDownloadsInterface voices = _quran.voices;
    switch (action) {
      case VoiceActionEnum.download:
        await voices.download(
          readerId,
          first: _quran.player.position.value?.surah ?? _settings.read().surah,
        );
      case VoiceActionEnum.stop:
        voices.stop();
      case VoiceActionEnum.delete:
        voices.delete(readerId);
    }
  }
}
