import 'package:injectable/injectable.dart';
import 'package:quran_app/domain/quran/interfaces/quran_session_interface.dart';
import 'package:quran_app/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:quran_app/domain/settings/rules/settings_rules.dart';

/// Sets the recitation's own volume (on top of the device's) and keeps it.
@injectable
final class SetVolumeUseCase {
  const SetVolumeUseCase(this._quran, this._settings);

  final QuranSessionInterface _quran;
  final SettingsRepositoryInterface _settings;

  Future<void> call(double volume) async {
    final double v = volume.clamp(
      SettingsRules.silent,
      SettingsRules.fullVolume,
    );
    if (_quran.available) _quran.player.setVolume(v);
    await _settings.write(_settings.read().copyWith(volume: v));
  }
}
