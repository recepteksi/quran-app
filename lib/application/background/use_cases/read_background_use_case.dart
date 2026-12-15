import 'package:injectable/injectable.dart';
import 'package:quran_app/domain/background/interfaces/background_repository_interface.dart';
import 'package:quran_app/domain/background/read_models/background_images_read_model.dart';
import 'package:quran_app/domain/settings/interfaces/settings_repository_interface.dart';

/// The photo in use, read from the device; null when there is none or its
/// files are gone (the chosen built-in background then shows).
@injectable
final class ReadBackgroundUseCase {
  const ReadBackgroundUseCase(this._backgrounds, this._settings);

  final BackgroundRepositoryInterface _backgrounds;
  final SettingsRepositoryInterface _settings;

  Future<BackgroundImagesReadModel?> call() async {
    final String id = _settings.read().photo;
    return id.isEmpty ? null : _backgrounds.saved(id);
  }
}
