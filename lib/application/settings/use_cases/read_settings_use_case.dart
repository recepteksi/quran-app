import 'package:injectable/injectable.dart';
import 'package:quran_app/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:quran_app/domain/settings/read_models/app_settings_read_model.dart';

/// The saved choices as they are now (read live, never from a snapshot).
@injectable
final class ReadSettingsUseCase {
  const ReadSettingsUseCase(this._settings);

  final SettingsRepositoryInterface _settings;

  AppSettingsReadModel call() => _settings.read();
}
