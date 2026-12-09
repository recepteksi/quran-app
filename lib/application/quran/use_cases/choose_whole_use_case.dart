import 'package:injectable/injectable.dart';
import 'package:quran_app/domain/quran/interfaces/quran_session_interface.dart';

/// Reads the whole Quran from `surah`:`ayah` on.
@injectable
final class ChooseWholeUseCase {
  const ChooseWholeUseCase(this._quran);

  final QuranSessionInterface _quran;

  Future<void> call(int surah, {required int ayah}) async {
    if (!_quran.available) return;
    _quran.chooseWhole(surah, ayah: ayah);
    await _quran.start(paused: false);
  }
}
