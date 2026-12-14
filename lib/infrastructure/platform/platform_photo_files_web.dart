import 'dart:js_interop';
import 'dart:typed_data';

import 'package:quran_app/infrastructure/platform/photo_files_interface.dart';
import 'package:web/web.dart' as web;

/// The browser keeps the photos in memory for the session (its own HTTP
/// cache keeps them between visits; local storage is too small for photos).
final class PlatformPhotoFiles implements PhotoFilesInterface {
  PlatformPhotoFiles._();

  static Future<PhotoFilesInterface?> open() async => PlatformPhotoFiles._();

  static const int _ok = 200;

  final Map<String, Uint8List> _files = <String, Uint8List>{};

  Future<web.Response> _fetch(String url) async {
    final web.Response res = await web.window.fetch(url.toJS).toDart;
    if (res.status != _ok) throw StateError('HTTP ${res.status}');
    return res;
  }

  @override
  Future<String> text(String url) async =>
      (await (await _fetch(url)).text().toDart).toDart;

  @override
  Uint8List? read(String name) => _files[name];

  @override
  Future<void> download(String url, String name) async {
    final Uint8List bytes = (await (await _fetch(
      url,
    )).arrayBuffer().toDart).toDart.asUint8List();
    if (bytes.isEmpty) throw StateError('empty download');
    _files[name] = bytes;
  }

  @override
  void delete(String name) => _files.remove(name);

  @override
  Iterable<String> names() => _files.keys.toList();

  @override
  void clear() => _files.clear();
}
