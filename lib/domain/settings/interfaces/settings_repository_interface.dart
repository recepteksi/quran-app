import 'package:either_dart/either.dart';
import 'package:quran_app/core/failure/failure.dart';
import 'package:quran_app/domain/settings/read_models/app_settings_read_model.dart';

/// The saved choices. [read] never fails: a missing or broken value falls
/// back to its default. [write] keeps them for the next start.
abstract interface class SettingsRepositoryInterface {
  AppSettingsReadModel read();

  Future<Either<Failure, AppSettingsReadModel>> write(
    AppSettingsReadModel settings,
  );
}
