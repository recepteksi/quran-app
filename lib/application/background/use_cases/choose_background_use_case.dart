import 'package:injectable/injectable.dart';
import 'package:quran_app/core/constants/char_constants.dart';
import 'package:quran_app/domain/background/interfaces/background_repository_interface.dart';
import 'package:quran_app/domain/background/read_models/background_images_read_model.dart';
import 'package:quran_app/domain/background/read_models/background_option_read_model.dart';
import 'package:quran_app/domain/settings/interfaces/settings_repository_interface.dart';

/// Puts a photo behind the reading: takes its full-size crops from the
/// device, or downloads them, then
/// remembers it. Null `option` takes the photo away (the chosen built-in
/// background shows again; the previews stay). Gives the crops, or null
/// when the download failed (the setting then stays as it was).
@injectable
final class ChooseBackgroundUseCase {
  const ChooseBackgroundUseCase(this._backgrounds, this._settings);

  final BackgroundRepositoryInterface _backgrounds;
  final SettingsRepositoryInterface _settings;

  Future<BackgroundImagesReadModel?> call(
    BackgroundOptionReadModel? option,
  ) async {
    if (option == null) {
      await _settings.write(
        _settings.read().copyWith(photo: CharConstants.empty),
      );
      return null;
    }
    if (!await _backgrounds.save(option)) return null;
    final BackgroundImagesReadModel? images = await _backgrounds.saved(
      option.id,
    );
    if (images != null) {
      await _settings.write(_settings.read().copyWith(photo: option.id));
    }
    return images;
  }
}
