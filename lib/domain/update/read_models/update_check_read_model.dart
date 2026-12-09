import 'package:quran_app/core/base/base_read_model.dart';
import 'package:quran_app/domain/update/enums/update_result_enum.dart';

/// One update check: its [result] and a [detail] (the newer version, or why
/// it failed).
final class UpdateCheckReadModel extends BaseReadModel {
  const UpdateCheckReadModel({required this.result, required this.detail});

  final UpdateResultEnum result;
  final String detail;

  @override
  List<Object?> get props => <Object?>[result, detail];
}
