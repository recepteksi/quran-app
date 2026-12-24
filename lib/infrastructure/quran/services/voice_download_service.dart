import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:quran_app/core/base/base_service.dart';
import 'package:quran_app/core/constants/failure_message_key.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/core/failure/failure.dart';
import 'package:quran_app/domain/quran/interfaces/voice_downloads_interface.dart';
import 'package:quran_app/domain/quran/read_models/voice_state_read_model.dart';
import 'package:quran_app/domain/quran/rules/quran_rules.dart';
import 'package:quran_app/infrastructure/platform/voice_files_interface.dart';
import 'package:quran_sync/quran_sync.dart';

/// Downloads readers' files to the device and deletes them.
///
/// On start, the folders of readers no longer offered are deleted (their
/// files only take space), and so is a file whose size is not the one of the
/// recording offered now: a corrected recording comes with new timings, and
/// the old file would play beside them. [fileName] is `002.opus` or a passage
/// recording's own name, the extension taken from the link when it has one
/// (Drive links end in `/download?id=…` and hold Opus files). Progress is
/// published at most once per [_progressStep] bytes. A failed file stops the
/// download; its half is discarded and the state says why (a message key).
class VoiceDownloadService extends BaseService
    implements VoiceDownloadsInterface {
  VoiceDownloadService(this._catalog, this._files) {
    final Set<String> offered = <String>{
      for (final Reciter r in _catalog.reciters) r.id,
    };
    for (final String id in _files?.readers() ?? const <String>{}) {
      if (!offered.contains(id)) _files!.deleteAll(id);
    }
    for (final Reciter r in _catalog.reciters) {
      _present[r.id] = _kept(r);
    }
    _publish();
  }

  Set<String> _kept(Reciter r) {
    final Map<String, int> files = _files?.list(r.id) ?? const <String, int>{};
    final Set<String> kept = files.keys.toSet();
    for (final Clip c in r.downloads) {
      final String name = fileName(c);
      final int? size = files[name];
      if (size == null || c.bytes == null || size == c.bytes) continue;
      kept.remove(name);
      guardSyncOr<void>(() => _files?.delete(r.id, name), null);
    }
    return kept;
  }

  static const int _progressStep = 1 << 20;
  static const String _opus = '.opus';
  static final RegExp _extension = RegExp(r'\.([a-z0-9]{2,4})$');

  final AudioCatalog _catalog;
  final VoiceFilesInterface? _files;
  final StreamController<void> _changes = StreamController<void>.broadcast();
  final Map<String, Set<String>> _present = <String, Set<String>>{};
  Map<String, VoiceStateReadModel> _states = <String, VoiceStateReadModel>{};
  String? _busy;
  bool _stop = false;
  int _lastPublished = ValueConstants.zero;

  static String fileName(Clip c) {
    final List<String> segs =
        Uri.tryParse(c.url ?? '/')?.pathSegments ?? const <String>[];
    final String last = segs.isEmpty ? '/' : segs.last;
    final String ext = _extension.firstMatch(last)?.group(0) ?? _opus;
    return '${c.passage ?? c.surah.toString().padLeft(QuranRules.nameWidth, '0')}$ext';
  }

  @override
  bool get supported => _files != null;

  @override
  Stream<void> get changes => _changes.stream;

  @override
  String? get downloadingId => _busy;

  @override
  VoiceStateReadModel stateOf(String readerId) =>
      _states[readerId] ?? VoiceStateReadModel.none;

  String? localFile(Reciter reader, Clip clip) {
    final String name = fileName(clip);
    return (_present[reader.id]?.contains(name) ?? false)
        ? _files?.path(reader.id, name)
        : null;
  }

  @override
  Future<void> download(String readerId, {required int first}) async {
    final VoiceFilesInterface? f = _files;
    final Reciter? r = _catalog.reciters
        .where((Reciter x) => x.id == readerId)
        .firstOrNull;
    if (f == null || r == null || _busy != null) return;
    _busy = readerId;
    _stop = false;
    _publish();
    final List<Clip> todo = <Clip>[...r.downloads]
      ..sort(
        (Clip a, Clip b) => QuranRules.downloadOrder(
          a.surah,
          first,
        ).compareTo(QuranRules.downloadOrder(b.surah, first)),
      );
    Failure? failure;
    for (final Clip c in todo) {
      if (_stop) break;
      final String name = fileName(c);
      if (_present[r.id]!.contains(name)) continue;
      final Either<Failure, void> done = await guard(
        () => f.download(
          Uri.parse(c.url!),
          r.id,
          name,
          expectedBytes: c.bytes,
          progress: _progress,
        ),
        const NetworkFailure(FailureMessageKey.network),
        onFailure: () => f.discard(r.id, name),
      );
      _lastPublished = ValueConstants.zero;
      if (done.isLeft) {
        failure = done.left;
        break;
      }
      _present[r.id]!.add(name);
      _publish();
    }
    _busy = null;
    _publish(
      error: failure == null || _stop
          ? null
          : MapEntry<String, String>(readerId, failure.messageKey),
    );
  }

  void _progress(int got) {
    if (got - _lastPublished < _progressStep) return;
    _lastPublished = got;
    _publish(received: got);
  }

  @override
  void stop() => _stop = true;

  @override
  void delete(String readerId) {
    if (_busy == readerId) _stop = true;
    _files?.deleteAll(readerId);
    _present[readerId] = <String>{};
    _publish();
  }

  void _publish({
    int received = ValueConstants.zero,
    MapEntry<String, String>? error,
  }) {
    _states = <String, VoiceStateReadModel>{
      for (final Reciter r in _catalog.reciters)
        r.id: VoiceStateReadModel(
          total: r.downloads.length,
          onDevice: r.downloads
              .where((Clip c) => _present[r.id]?.contains(fileName(c)) ?? false)
              .length,
          bytes: _files?.bytes(r.id) ?? ValueConstants.zero,
          allBytes: r.downloads.fold(
            ValueConstants.zero,
            (int sum, Clip c) => sum + (c.bytes ?? ValueConstants.zero),
          ),
          downloading: _busy == r.id,
          received: _busy == r.id ? received : ValueConstants.zero,
          error: error?.key == r.id ? error!.value : null,
        ),
    };
    _changes.add(null);
  }
}
