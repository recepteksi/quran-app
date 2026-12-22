import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/constants/failure_message_key.dart';
import 'package:quran_app/infrastructure/quran/services/voice_download_service.dart';
import 'package:quran_sync/quran_sync.dart';

import '../../../domain/quran/rules/quran_rules_test.dart' show clip;
import '../../../helpers/fakes.dart';

AudioCatalog catalog() => AudioCatalog.parse(
  'a',
  """
{"reciters":[{"id":"r","tr":"R","en":"R","clips":[
 {"s":1,"from":1,"to":7,"bytes":100,"url":"https://d/download?id=1","download":true,"ayahs":[]},
 {"s":2,"from":1,"to":286,"url":"https://d/download?id=2","download":true,"ayahs":[]},
 {"s":3,"from":1,"to":200,"url":"https://d/download?id=3","download":true,"ayahs":[]},
 {"s":3,"from":28,"to":30,"url":"https://d/download?id=9","download":true,"passage":"asr_003_028_030","ayahs":[]}]}]}""",
);

void main() {
  test(
    'file names: the surah number, or the passage recording\'s own name',
    () {
      expect(VoiceDownloadService.fileName(clip(2, 1, 286)), '002.opus');
      expect(
        VoiceDownloadService.fileName(
          clip(3, 28, 30, passage: 'asr_003_028_030'),
        ),
        'asr_003_028_030.opus',
      );
    },
  );

  test('downloads the missing files from the surah being read; they then play locally', () async {
    final FakeVoiceFiles f = FakeVoiceFiles()
      ..files['r'] = <String>{'001.opus'};
    final VoiceDownloadService v = VoiceDownloadService(catalog(), f);
    expect(v.stateOf('r').onDevice, 1);
    await v.download('r', first: 3);
    expect(f.fetched, <String>['003.opus', 'asr_003_028_030.opus', '002.opus']);
    expect(v.stateOf('r').complete, isTrue);
    final Reciter r = catalog().reciters.first;
    expect(v.localFile(r, r.clips[1]), '/v/r/002.opus');
  });

  // 2026-12-23: corrected recordings came with new timings, but a phone that
  // had the old file kept playing it, so the highlight and the voice disagreed.
  test(
    'a downloaded recording that was corrected since is fetched again',
    () async {
      final FakeVoiceFiles f = FakeVoiceFiles()
        ..files['r'] = <String>{'001.opus', '002.opus'}
        ..sizes['001.opus'] = 99;
      final VoiceDownloadService v = VoiceDownloadService(catalog(), f);
      final Reciter r = catalog().reciters.first;
      expect(v.localFile(r, r.clips.first), isNull);
      expect(v.localFile(r, r.clips[1]), '/v/r/002.opus');
      expect(f.files['r'], <String>{'002.opus'});
    },
  );

  test(
    'a failed file stops the download, is discarded, and the state says why',
    () async {
      final FakeVoiceFiles f = FakeVoiceFiles()..failOn = '002.opus';
      final VoiceDownloadService v = VoiceDownloadService(catalog(), f);
      await v.download('r', first: 1);
      expect(v.stateOf('r').error, FailureMessageKey.network);
      expect(f.discarded, <String>['002.opus']);
      expect(v.stateOf('r').onDevice, 1);
      expect(v.downloadingId, isNull);
    },
  );

  test(
    'delete frees the files; folders of readers no longer offered are removed',
    () {
      final FakeVoiceFiles f = FakeVoiceFiles()
        ..files['r'] = <String>{'001.opus'}
        ..files['old'] = <String>{'001.mp3'};
      final VoiceDownloadService v = VoiceDownloadService(catalog(), f);
      expect(f.files.containsKey('old'), isFalse);
      v.delete('r');
      expect(v.stateOf('r').onDevice, 0);
    },
  );

  test('without a file store (web) nothing is downloaded', () async {
    final VoiceDownloadService v = VoiceDownloadService(catalog(), null);
    expect(v.supported, isFalse);
    await v.download('r', first: 1);
    expect(v.stateOf('r').onDevice, 0);
  });
}
