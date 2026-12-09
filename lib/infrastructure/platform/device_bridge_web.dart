import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// The device (browser).
///
/// [audioBlobUrl] holds a whole voice file in memory as a `blob:` URL that an
/// `<audio>` plays and seeks exactly: Google Drive gives browsers no CORS
/// header and refuses `<audio src>`, so Drive files come through the site's
/// proxy `/api/voice` in [_part]-byte parts, [_parallel] at a time; the last
/// [_kept] files stay (a surah and its neighbours).
abstract final class DeviceBridge {
  static const int _ok = 200;
  static const int _part = 4000000;
  static const int _parallel = 4;
  static const int _kept = 3;
  static const String _proxy = '/api/voice';
  static const String _opusType = 'audio/ogg';
  static const String _opusCodec = 'audio/ogg; codecs=opus';
  static const Duration _partTimeout = Duration(minutes: 2);
  static final RegExp _driveId = RegExp(
    r'drive\.usercontent\.google\.com/.*[?&]id=([\w-]+)',
  );
  static final Map<String, String> _blobUrls = <String, String>{};

  static Future<bool> online() async => web.window.navigator.onLine;

  static bool fetchesWhole() => canPlayOpus();

  static bool canPlayOpus() =>
      (web.document.createElement('audio') as web.HTMLAudioElement)
          .canPlayType(_opusCodec)
          .isNotEmpty;

  static Future<String> audioBlobUrl(String url, {int? bytes}) async {
    final String? hit = _blobUrls.remove(url);
    if (hit != null) return _blobUrls[url] = hit;
    final String? id = _driveId.firstMatch(url)?.group(1);
    final List<String> urls = id == null || bytes == null
        ? <String>[url]
        : <String>[
            for (int i = 0; i * _part < bytes; i++) '$_proxy?id=$id&part=$i',
          ];
    final List<web.Blob> parts = <web.Blob>[];
    for (int i = 0; i < urls.length; i += _parallel) {
      parts.addAll(await Future.wait(urls.skip(i).take(_parallel).map(_get)));
    }
    final web.Blob typed = web.Blob(
      parts.toJS,
      web.BlobPropertyBag(type: _opusType),
    );
    if (bytes != null && typed.size != bytes) {
      throw StateError('got ${typed.size} of $bytes bytes');
    }
    final String out = web.URL.createObjectURL(typed);
    _blobUrls[url] = out;
    while (_blobUrls.length > _kept) {
      web.URL.revokeObjectURL(_blobUrls.remove(_blobUrls.keys.first)!);
    }
    return out;
  }

  static Future<web.Blob> _get(String u) async {
    final web.Response res = await web.window
        .fetch(u.toJS)
        .toDart
        .timeout(_partTimeout);
    if (res.status != _ok) throw StateError('HTTP ${res.status} for $u');
    return res.blob().toDart;
  }
}
