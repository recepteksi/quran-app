import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// The device (native platforms): [online] asks for the voice host's address
/// and throws when there is no answer within [_lookup].
///
/// Apple's player cannot open a Drive link (no file extension, no audio
/// type), so on iOS and macOS [fetchesWhole] is true and [audioBlobUrl]
/// fetches the whole file into a cache as `<drive id>.opus` and answers its
/// `file:` URI; the last [_kept] files stay (a surah and its neighbours).
/// Elsewhere (or for a link that is not a Drive file) it answers the link. It throws when the fetch fails or
/// comes up short; the player then reads without sound.
abstract final class DeviceBridge {
  static const String _voiceHost = 'drive.usercontent.google.com';
  static const Duration _lookup = Duration(seconds: 4);
  static const Duration _connect = Duration(seconds: 15);
  static const Duration _silence = Duration(seconds: 60);
  static const String _cacheFolder = 'quran_stream';
  static const String _ext = '.opus';
  static const String _partSuffix = '.part';
  static const int _kept = 3;
  static final RegExp _driveId = RegExp(r'[?&]id=([\w-]+)');

  static Future<bool> online() async =>
      (await InternetAddress.lookup(_voiceHost).timeout(_lookup)).isNotEmpty;

  static bool fetchesWhole() => Platform.isIOS || Platform.isMacOS;

  static Future<String> audioBlobUrl(String url, {int? bytes}) async {
    final String? id = _driveId.firstMatch(url)?.group(1);
    if (!fetchesWhole() || id == null) return url;
    final Directory dir = Directory(
      '${(await getTemporaryDirectory()).path}/$_cacheFolder',
    )..createSync(recursive: true);
    final File file = File('${dir.path}/$id$_ext');
    if (file.existsSync() && (bytes == null || file.lengthSync() == bytes)) {
      file.setLastModifiedSync(DateTime.now());
      return file.uri.toString();
    }
    final File part = File('${file.path}$_partSuffix');
    final HttpClient client = HttpClient()..connectionTimeout = _connect;
    final HttpClientResponse res = await (await client.getUrl(Uri.parse(url)))
        .close();
    if (res.statusCode != HttpStatus.ok) {
      client.close(force: true);
      throw HttpException('HTTP ${res.statusCode}');
    }
    final IOSink sink = part.openWrite();
    await sink
        .addStream(res.timeout(_silence))
        .whenComplete(sink.close)
        .whenComplete(() => client.close(force: true));
    final int got = part.lengthSync();
    if (got == 0 || (bytes != null && got != bytes)) {
      part.deleteSync();
      throw HttpException('got $got of $bytes bytes');
    }
    part.renameSync(file.path);
    _trim(dir);
    return file.uri.toString();
  }

  static void _trim(Directory dir) {
    final List<File> files =
        dir
            .listSync()
            .whereType<File>()
            .where((File f) => f.path.endsWith(_ext))
            .toList()
          ..sort(
            (File a, File b) =>
                b.lastModifiedSync().compareTo(a.lastModifiedSync()),
          );
    for (final File f in files.skip(_kept)) {
      f.deleteSync();
    }
  }
}
