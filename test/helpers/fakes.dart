import 'dart:io';
import 'dart:typed_data';

import 'package:either_dart/either.dart';
import 'package:quran_app/core/constants/failure_message_key.dart';
import 'package:quran_app/core/failure/failure.dart';
import 'package:quran_app/domain/device/interfaces/auto_start_interface.dart';
import 'package:quran_app/domain/device/read_models/auto_start_read_model.dart';
import 'package:quran_app/domain/update/enums/update_result_enum.dart';
import 'package:quran_app/domain/update/interfaces/update_service_interface.dart';
import 'package:quran_app/domain/update/read_models/update_check_read_model.dart';
import 'package:quran_app/infrastructure/platform/photo_files_interface.dart';
import 'package:quran_app/infrastructure/platform/voice_files_interface.dart';
import 'package:quran_sync/quran_sync.dart';

/// The readers this app ships (assets/quran_audio/index.json).
AudioCatalog realCatalog() => AudioCatalog.parse(
  'assets/quran_audio',
  File('assets/quran_audio/index.json').readAsStringSync(),
);

/// Records what would be played instead of playing it.
class RecordingPlayer extends QuranPlayer {
  RecordingPlayer(super.catalog);

  List<AyahRange> queue = const <AyahRange>[];
  String reader = '';
  int first = -1;
  int jumped = -1;
  bool startedPaused = false;

  @override
  Future<void> play(
    List<AyahRange> queue, {
    required String reciterId,
    int start = 0,
    bool loop = true,
    bool paused = false,
  }) async {
    this.queue = queue;
    reader = reciterId;
    first = start;
    startedPaused = paused;
    rangeIndex.value = start;
  }

  /// The reading reaches [ayah] of queue entry [i].
  void reach(int i, int ayah) {
    rangeIndex.value = i;
    position.value = ReadingPosition(queue[i].surah, ayah);
  }

  @override
  Future<void> jumpTo(int i) async {
    jumped = i;
    reach(i, queue[i].from);
  }

  @override
  Future<void> stop() async {}
}

/// Voice files in memory; [failOn] makes that file's download throw.
class FakeVoiceFiles implements VoiceFilesInterface {
  final Map<String, Set<String>> files = <String, Set<String>>{};
  final Map<String, int> sizes = <String, int>{};
  final List<String> fetched = <String>[];
  final List<String> discarded = <String>[];
  String? failOn;

  @override
  Map<String, int> list(String reader) => <String, int>{
    for (final String n in files[reader] ?? const <String>{})
      n: sizes[n] ?? 100,
  };

  @override
  void delete(String reader, String name) => files[reader]?.remove(name);

  @override
  Set<String> readers() => files.keys.toSet();

  @override
  String path(String reader, String name) => '/v/$reader/$name';

  @override
  int bytes(String reader) => (files[reader]?.length ?? 0) * 100;

  @override
  Future<void> download(
    Uri url,
    String reader,
    String name, {
    int? expectedBytes,
    void Function(int received)? progress,
  }) async {
    if (name == failOn) throw const HttpException('HTTP 403');
    fetched.add(name);
    (files[reader] ??= <String>{}).add(name);
  }

  @override
  void discard(String reader, String name) => discarded.add(name);

  @override
  void deleteAll(String reader) => files.remove(reader);
}

/// An updater that answers [answer] (or fails when null).
class FakeUpdateService implements UpdateServiceInterface {
  FakeUpdateService({this.supported = true, this.answer});

  @override
  final bool supported;

  final UpdateCheckReadModel? answer;
  int checks = 0;

  @override
  Future<Either<Failure, UpdateCheckReadModel>> check({
    required bool force,
  }) async {
    checks++;
    final UpdateCheckReadModel? a = answer;
    return a == null
        ? const Left<Failure, UpdateCheckReadModel>(
            NetworkFailure(FailureMessageKey.network),
          )
        : Right<Failure, UpdateCheckReadModel>(a);
  }
}

/// Android's side of opening by itself: [granted] = "display over other
/// apps" is on; remembers the notification words and permission requests.
class FakeAutoStart implements AutoStartInterface {
  FakeAutoStart({this.supported = true, this.granted = false});

  @override
  final bool supported;

  bool granted;
  bool enabled = false;
  String notice = '';
  int permissionRequests = 0;

  AutoStartReadModel get _state =>
      AutoStartReadModel(enabled: enabled, canOpen: granted);

  @override
  Future<Either<Failure, AutoStartReadModel>> read() async =>
      Right<Failure, AutoStartReadModel>(_state);

  @override
  Future<Either<Failure, AutoStartReadModel>> set({
    required bool enabled,
    required String channel,
    required String notice,
  }) async {
    this.enabled = enabled;
    this.notice = notice;
    return Right<Failure, AutoStartReadModel>(_state);
  }

  @override
  Future<Either<Failure, bool>> openPermission() async {
    permissionRequests++;
    return const Right<Failure, bool>(true);
  }
}

const UpdateCheckReadModel upToDate = UpdateCheckReadModel(
  result: UpdateResultEnum.none,
  detail: '1.0.0',
);

/// Background photos in memory: [catalog] is the photo list the "site"
/// gives (null = offline), every download succeeds unless its URL is in
/// [failing]; [downloads] counts them.
class FakePhotoFiles implements PhotoFilesInterface {
  FakePhotoFiles({this.catalog, this.failing = const <String>{}});

  String? catalog;
  final Set<String> failing;
  final Map<String, Uint8List> files = <String, Uint8List>{};
  int downloads = 0;

  @override
  Future<String> text(String url) async =>
      catalog ?? (throw StateError('offline'));

  @override
  Future<Uint8List?> read(String name) async => files[name];

  @override
  Future<void> download(String url, String name) async {
    downloads++;
    if (failing.contains(url)) throw StateError('HTTP 404');
    files[name] = Uint8List.fromList(onePixelPng);
  }

  @override
  void delete(String name) => files.remove(name);

  @override
  Iterable<String> names() => files.keys.toList();
}

/// The smallest real picture (a 1×1 PNG), so pictures decode in tests.
const List<int> onePixelPng = <int>[
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0xF8,
  0xCF,
  0xC0,
  0xF0,
  0x1F,
  0x00,
  0x05,
  0x00,
  0x01,
  0xFF,
  0x89,
  0x99,
  0x3D,
  0x1D,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
];

/// A photo list as the site gives it: one mosque photo, `blue`.
const String photoCatalog =
    '{"images":[{"id":"blue","category":"mosque",'
    '"name":{"tr":"Mavi Cami","en":"Blue Mosque"},"credit":"Test · CC0",'
    '"preview":"blue-s.jpg","landscape":"blue-l.jpg","portrait":"blue-p.jpg"}]}';
