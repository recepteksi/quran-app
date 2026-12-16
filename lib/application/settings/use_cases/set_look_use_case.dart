import 'package:injectable/injectable.dart';
import 'package:quran_app/core/constants/char_constants.dart';
import 'package:quran_app/domain/settings/enums/reader_background_enum.dart';
import 'package:quran_app/domain/settings/enums/reader_colors_enum.dart';
import 'package:quran_app/domain/settings/interfaces/settings_repository_interface.dart';

/// Keeps how the reading looks: the colour theme, the background, the text
/// sizes (the Arabic's and the meal's), the meal and the word highlight. Only
/// what is given changes; a chosen built-in background replaces a photo.
@injectable
final class SetLookUseCase {
  const SetLookUseCase(this._settings);

  final SettingsRepositoryInterface _settings;

  Future<void> call({
    ReaderColorsEnum? colors,
    ReaderBackgroundEnum? background,
    double? mealScale,
    double? arabicScale,
    bool? showMeal,
    bool? followWords,
  }) => _settings.write(
    _settings.read().copyWith(
      colors: colors,
      background: background,
      photo: background == null ? null : CharConstants.empty,
      mealScale: mealScale,
      arabicScale: arabicScale,
      showMeal: showMeal,
      followWords: followWords,
    ),
  );
}
