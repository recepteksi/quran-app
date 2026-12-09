import 'package:injectable/injectable.dart';
import 'package:quran_app/domain/settings/enums/app_language_enum.dart';
import 'package:quran_app/domain/settings/interfaces/settings_repository_interface.dart';

/// Switches the app's texts, the surah names and the meal.
@injectable
final class ChooseLanguageUseCase {
  const ChooseLanguageUseCase(this._settings);

  final SettingsRepositoryInterface _settings;

  Future<void> call(AppLanguageEnum language) async {
    await _settings.write(_settings.read().copyWith(language: language));
  }
}
