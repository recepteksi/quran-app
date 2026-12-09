import 'package:either_dart/either.dart';
import 'package:injectable/injectable.dart';
import 'package:quran_app/core/failure/failure.dart';
import 'package:quran_app/domain/update/interfaces/update_service_interface.dart';
import 'package:quran_app/domain/update/read_models/update_check_read_model.dart';

/// Looks for a newer version and installs it (Android). [supported] is
/// false where the app cannot update itself.
@injectable
final class CheckUpdateUseCase {
  const CheckUpdateUseCase(this._update);

  final UpdateServiceInterface _update;

  bool get supported => _update.supported;

  Future<Either<Failure, UpdateCheckReadModel>> call({required bool force}) =>
      _update.check(force: force);
}
