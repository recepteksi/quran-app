/// Downloaded voices on the device, in
/// `<support folder>/quran_voices/<reader>/<name>`. The web version has none (the browser plays from the internet).
///
/// [list] names a reader's files already downloaded; [bytes] is the space
/// they take; [download] fetches a URL into a temporary file, checks
/// `expectedBytes` when given, then renames it, and throws on any failure;
/// [discard] then removes the temporary file (never half a file is kept);
/// [readers] are the readers with a folder.
abstract interface class VoiceFilesInterface {
  Set<String> list(String reader);

  String path(String reader, String name);

  int bytes(String reader);

  Future<void> download(
    Uri url,
    String reader,
    String name, {
    int? expectedBytes,
    void Function(int received)? progress,
  });

  void discard(String reader, String name);

  void deleteAll(String reader);

  Set<String> readers();
}
