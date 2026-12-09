import 'package:injectable/injectable.dart';
import 'package:quran_app/domain/quran/interfaces/quran_session_interface.dart';

/// Chooses the reader by id and reads at once with them.
@injectable
final class ChooseReciterUseCase {
  const ChooseReciterUseCase(this._quran);

  final QuranSessionInterface _quran;

  Future<void> call(String readerId) async {
    if (!_quran.available) return;
    _quran.chooseReciter(readerId);
    await _quran.start(paused: false);
  }
}
