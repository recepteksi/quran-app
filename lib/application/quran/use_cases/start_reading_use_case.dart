import 'package:injectable/injectable.dart';
import 'package:quran_app/domain/quran/interfaces/quran_session_interface.dart';

/// Reads the chosen passage or the whole Quran; `paused` shows the first
/// ayah and waits for play.
@injectable
final class StartReadingUseCase {
  const StartReadingUseCase(this._quran);

  final QuranSessionInterface _quran;

  Future<void> call({required bool paused}) async {
    if (!_quran.available) return;
    await _quran.start(paused: paused);
  }
}
