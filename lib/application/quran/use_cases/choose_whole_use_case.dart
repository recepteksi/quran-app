import 'package:injectable/injectable.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/domain/quran/interfaces/quran_session_interface.dart';
import 'package:quran_app/domain/settings/interfaces/settings_repository_interface.dart';

/// Reads the whole Quran from `surah`:`ayah` on, and remembers whether it
/// was started from the juz list (`juz`, 1–30; 0 = from a surah, an ayah or
/// a search result), so the picker marks the right choice next time.
@injectable
final class ChooseWholeUseCase {
  const ChooseWholeUseCase(this._quran, this._settings);

  final QuranSessionInterface _quran;
  final SettingsRepositoryInterface _settings;

  Future<void> call(
    int surah, {
    required int ayah,
    int juz = ValueConstants.zero,
  }) async {
    if (!_quran.available) return;
    _quran.chooseWhole(surah, ayah: ayah);
    await _settings.write(_settings.read().copyWith(juz: juz));
    await _quran.start(paused: false);
  }
}
