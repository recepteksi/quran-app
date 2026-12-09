import 'package:either_dart/either.dart';
import 'package:quran_app/core/failure/failure.dart';
import 'package:quran_app/domain/update/read_models/update_check_read_model.dart';

/// The app updating itself (Android: a small JSON file on Google Drive names
/// the newest APK). [supported] is false elsewhere: the web is always the
/// newest, desktop and iOS builds are installed by hand. `force` = asked for
/// by the user: try the install even when Android says the permission is
/// missing (some firmware reports it wrongly).
abstract interface class UpdateServiceInterface {
  bool get supported;

  Future<Either<Failure, UpdateCheckReadModel>> check({required bool force});
}
