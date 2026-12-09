import 'package:injectable/injectable.dart';
import 'package:quran_app/domain/quran/enums/reading_speed_enum.dart';
import 'package:quran_app/domain/quran/interfaces/quran_session_interface.dart';
import 'package:quran_app/domain/settings/interfaces/settings_repository_interface.dart';

/// Sets the recitation speed (the highlight keeps to the sound) and keeps it.
@injectable
final class SetSpeedUseCase {
  const SetSpeedUseCase(this._quran, this._settings);

  final QuranSessionInterface _quran;
  final SettingsRepositoryInterface _settings;

  Future<void> call(ReadingSpeedEnum speed) async {
    await _settings.write(_settings.read().copyWith(speed: speed));
    if (_quran.available) _quran.applyListening();
  }
}
