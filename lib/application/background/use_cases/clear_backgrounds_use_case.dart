import 'package:injectable/injectable.dart';
import 'package:quran_app/core/constants/char_constants.dart';
import 'package:quran_app/domain/background/interfaces/background_repository_interface.dart';
import 'package:quran_app/domain/settings/interfaces/settings_repository_interface.dart';

/// "Delete downloaded backgrounds": every preview and photo leaves the
/// device, and the chosen built-in background shows again.
@injectable
final class ClearBackgroundsUseCase {
  const ClearBackgroundsUseCase(this._backgrounds, this._settings);

  final BackgroundRepositoryInterface _backgrounds;
  final SettingsRepositoryInterface _settings;

  Future<void> call() async {
    _backgrounds.clear();
    await _settings.write(
      _settings.read().copyWith(photo: CharConstants.empty),
    );
  }
}
