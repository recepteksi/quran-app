import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:quran_app/infrastructure/platform/voice_files_interface.dart';

/// The voice folders under the app's support folder. [open] and [download]
/// throw on failure; the caller guards them and calls [discard], so a
/// download that fails or comes up short is never kept half.
final class PlatformVoiceFiles implements VoiceFilesInterface {
  PlatformVoiceFiles(this.root);

  static const String _folder = 'quran_voices';
  static const String _partSuffix = '.part';
  static const String _agent = 'QuranApp';
  static const Duration _connect = Duration(seconds: 15);
  static const Duration _answer = Duration(seconds: 30);
  static const Duration _silence = Duration(seconds: 60);

  static Future<VoiceFilesInterface?> open() async => PlatformVoiceFiles(
    Directory('${(await getApplicationSupportDirectory()).path}/$_folder'),
  );

  final Directory root;

  Directory _dir(String reader) => Directory('${root.path}/$reader');

  @override
  Map<String, int> list(String reader) {
    final Directory d = _dir(reader);
    if (!d.existsSync()) return <String, int>{};
    return <String, int>{
      for (final File f in d.listSync().whereType<File>())
        if (!f.path.endsWith(_partSuffix))
          f.uri.pathSegments.last: f.lengthSync(),
    };
  }

  @override
  Set<String> readers() => root.existsSync()
      ? <String>{
          for (final Directory d in root.listSync().whereType<Directory>())
            d.uri.pathSegments.where((String s) => s.isNotEmpty).last,
        }
      : <String>{};

  @override
  String path(String reader, String name) => '${_dir(reader).path}/$name';

  @override
  int bytes(String reader) {
    final Directory d = _dir(reader);
    if (!d.existsSync()) return 0;
    return d.listSync().whereType<File>().fold(
      0,
      (int sum, File f) => sum + f.lengthSync(),
    );
  }

  @override
  Future<void> download(
    Uri url,
    String reader,
    String name, {
    int? expectedBytes,
    void Function(int received)? progress,
  }) async {
    final Directory dir = _dir(reader)..createSync(recursive: true);
    final HttpClient client = HttpClient()..connectionTimeout = _connect;
    final int got = await _fetch(
      client,
      url,
      _part(reader, name),
      progress,
    ).whenComplete(() => client.close(force: true));
    final int? total = expectedBytes;
    if (got == 0 || (total != null && got != total)) {
      throw HttpException('incomplete download ($got of $total bytes)');
    }
    _part(reader, name).renameSync('${dir.path}/$name');
  }

  File _part(String reader, String name) =>
      File('${_dir(reader).path}/$name$_partSuffix');

  static Future<int> _fetch(
    HttpClient client,
    Uri url,
    File part,
    void Function(int received)? progress,
  ) async {
    final HttpClientRequest req = await client.getUrl(url);
    req.headers.set(HttpHeaders.userAgentHeader, _agent);
    final HttpClientResponse res = await req.close().timeout(_answer);
    if (res.statusCode != HttpStatus.ok) {
      throw HttpException('HTTP ${res.statusCode}');
    }
    final IOSink sink = part.openWrite();
    int got = 0;
    await sink
        .addStream(
          res.timeout(_silence).map((List<int> chunk) {
            got += chunk.length;
            progress?.call(got);
            return chunk;
          }),
        )
        .whenComplete(sink.close);
    if (res.contentLength > 0 && got != res.contentLength) {
      throw HttpException('got $got of ${res.contentLength} bytes');
    }
    return got;
  }

  @override
  void discard(String reader, String name) {
    final File part = _part(reader, name);
    if (part.existsSync()) part.deleteSync();
  }

  @override
  void delete(String reader, String name) =>
      File(path(reader, name)).deleteSync();

  @override
  void deleteAll(String reader) {
    final Directory d = _dir(reader);
    if (d.existsSync()) d.deleteSync(recursive: true);
  }
}
