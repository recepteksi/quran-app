import 'package:quran_app/domain/quran/read_models/voice_state_read_model.dart';

/// Readers' files on the device. [supported] is false on the web (the
/// browser plays from the internet). [changes] fires after every change.
/// [download] fetches a reader's missing files, from surah `first` on; one
/// reader at a time ([downloadingId]). [stop] ends it after the current
/// file; [delete] frees a reader's files.
abstract interface class VoiceDownloadsInterface {
  bool get supported;

  Stream<void> get changes;

  String? get downloadingId;

  VoiceStateReadModel stateOf(String readerId);

  Future<void> download(String readerId, {required int first});

  void stop();

  void delete(String readerId);
}
