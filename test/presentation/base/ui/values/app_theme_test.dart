import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/domain/settings/enums/app_language_enum.dart';
import 'package:quran_app/domain/settings/enums/reader_background_enum.dart';
import 'package:quran_app/domain/settings/read_models/app_settings_read_model.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_theme.dart';

void main() {
  // A user's photo (2026-12-24): a black slab behind the ayah on the night sky.
  test('no dark box behind the text on a drawn background', () {
    for (final ReaderBackgroundEnum b in ReaderBackgroundEnum.values) {
      final AppSettingsReadModel s = AppSettingsReadModel(
        language: AppLanguageEnum.en,
        background: b,
      );
      expect(AppTheme.reader(s).partBox, isNull, reason: b.name);
    }
  });

  test('over a photo the text keeps its box', () {
    const AppSettingsReadModel s = AppSettingsReadModel(
      language: AppLanguageEnum.en,
      photo: 'blue',
    );
    expect(AppTheme.reader(s).partBox, AppPalette.photoBox);
  });
}
