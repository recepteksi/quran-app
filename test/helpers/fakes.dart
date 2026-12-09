import 'dart:io';

import 'package:either_dart/either.dart';
import 'package:quran_app/core/constants/failure_message_key.dart';
import 'package:quran_app/core/failure/failure.dart';
import 'package:quran_app/domain/device/interfaces/auto_start_interface.dart';
import 'package:quran_app/domain/device/read_models/auto_start_read_model.dart';
import 'package:quran_app/domain/update/enums/update_result_enum.dart';
import 'package:quran_app/domain/update/interfaces/update_service_interface.dart';
import 'package:quran_app/domain/update/read_models/update_check_read_model.dart';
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

  @override
  Future<void> jumpTo(int i) async => jumped = i;

  @override
  Future<void> stop() async {}
}

/// Voice files in memory; [failOn] makes that file's download throw.
class FakeVoiceFiles implements VoiceFilesInterface {
  final Map<String, Set<String>> files = <String, Set<String>>{};
  final List<String> fetched = <String>[];
  final List<String> discarded = <String>[];
  String? failOn;

  @override
  Set<String> list(String reader) => <String>{...?files[reader]};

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
