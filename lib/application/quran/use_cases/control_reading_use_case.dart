import 'package:injectable/injectable.dart';
import 'package:quran_app/domain/quran/enums/reading_control_enum.dart';
import 'package:quran_app/domain/quran/interfaces/quran_session_interface.dart';
import 'package:quran_sync/quran_sync.dart';

/// Applies a [ReadingControlEnum]. Play with nothing loaded starts the
/// chosen reading; play while a browser holds the sound back starts it.
@injectable
final class ControlReadingUseCase {
  const ControlReadingUseCase(this._quran);

  final QuranSessionInterface _quran;

  Future<void> call(ReadingControlEnum control) async {
    if (!_quran.available) return;
    final QuranPlayer p = _quran.player;
    switch (control) {
      case ReadingControlEnum.playPause:
        if (!p.isActive) {
          await _quran.start(paused: false);
        } else if (p.needsGesture.value) {
          p.resume();
        } else {
          p.togglePause();
        }
      case ReadingControlEnum.nextAyah:
        p.nextAyah();
      case ReadingControlEnum.previousAyah:
        await _quran.previousAyah();
      case ReadingControlEnum.restart:
        await _quran.restart();
    }
  }
}
