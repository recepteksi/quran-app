import 'package:injectable/injectable.dart';
import 'package:quran_app/domain/quran/enums/repeat_mode_enum.dart';
import 'package:quran_app/domain/quran/interfaces/quran_session_interface.dart';
import 'package:quran_app/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:quran_app/domain/settings/read_models/app_settings_read_model.dart';

/// Sets the repeater and keeps it: the `mode`, how many `times`, the `gap`
/// in seconds, and for a range its ayahs `from`..`to` in the surah being
/// read now. Only what is given changes.
@injectable
final class SetRepeatUseCase {
  const SetRepeatUseCase(this._quran, this._settings);

  final QuranSessionInterface _quran;
  final SettingsRepositoryInterface _settings;

  Future<void> call({
    RepeatModeEnum? mode,
    int? times,
    int? gap,
    int? from,
    int? to,
  }) async {
    final AppSettingsReadModel s = _settings.read();
    final int? surah = _quran.available
        ? _quran.player.currentRange?.surah
        : null;
    await _settings.write(
      s.copyWith(
        repeat: mode,
        repeatTimes: times,
        repeatGap: gap,
        repeatSurah: from == null ? null : surah,
        repeatFrom: from,
        repeatTo: to,
      ),
    );
    if (_quran.available) _quran.applyListening();
  }
}
