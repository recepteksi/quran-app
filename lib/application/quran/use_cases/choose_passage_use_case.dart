import 'package:injectable/injectable.dart';
import 'package:quran_app/domain/quran/interfaces/quran_session_interface.dart';

/// Reads the reader's passage at `index` (then the next ones).
@injectable
final class ChoosePassageUseCase {
  const ChoosePassageUseCase(this._quran);

  final QuranSessionInterface _quran;

  Future<void> call(int index) async {
    if (!_quran.available) return;
    _quran.choosePassage(index);
    await _quran.start(paused: false);
  }
}
