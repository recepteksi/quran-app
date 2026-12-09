import 'package:injectable/injectable.dart';
import 'package:quran_app/domain/quran/interfaces/quran_session_interface.dart';
import 'package:quran_app/domain/settings/interfaces/settings_repository_interface.dart';

/// Shows quran.com translation `id` (named `name`) in place of the bundled
/// meal; `SettingsRules.bundledMeal` goes back to the bundled one.
@injectable
final class ChooseTranslationUseCase {
  const ChooseTranslationUseCase(this._quran, this._settings);

  final QuranSessionInterface _quran;
  final SettingsRepositoryInterface _settings;

  Future<void> call(int id, {required String name}) async {
    await _settings.write(
      _settings.read().copyWith(translation: id, translationName: name),
    );
    if (_quran.available) _quran.applyTranslation();
  }
}
