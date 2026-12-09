import 'package:flutter_test/flutter_test.dart';
import 'package:quran_sync/quran_sync.dart';

import '../../../helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'the Turkish readers first, Altıkulaç (the default) and Biçer complete, '
    'the newer sets lacking a few surahs (Altıkulaç reads those); then '
    'Alafasy, Husary, Minshawi',
    () async {
      final TestApp app = await TestApp.open();
      final QuranText text = app.session.text;
      expect(app.session.catalog.reciters.map((Reciter r) => r.id), <String>[
        'altikulac',
        'bicer',
        'collak',
        'sehitoglu',
        'topcuoglu',
        'alafasy',
        'husary',
        'minshawi',
      ]);
      expect(app.session.reciter?.id, 'altikulac');
      final Map<String, int> surahs = <String, int>{
        for (final Reciter r in app.session.catalog.reciters)
          r.id: <int>[
            for (int s = 1; s <= 114; s++)
              if (r.clipFor(AyahRange(s, 1, text.ayahCount(s))) != null) s,
          ].length,
      };
      expect(surahs, <String, int>{
        'altikulac': 114,
        'bicer': 114,
        'collak': 113,
        'sehitoglu': 92,
        'topcuoglu': 112,
        'alafasy': 114,
        'husary': 114,
        'minshawi': 114,
      });
    },
  );

  test('passages come from the reader\'s recordings: none for Altıkulaç, 32 for Biçer', () async {
    final TestApp app = await TestApp.open();
    expect(app.session.passages, isEmpty);
    expect(app.session.whole, isTrue);
    expect(
      app.session.passagesOf(app.session.catalog.reciter('bicer')!).length,
      32,
    );
  });

  test(
    'whole Quran: all 114 surahs queued from the chosen surah and ayah',
    () async {
      final TestApp app = await TestApp.open(
        saved: <String, Object>{'lang': 'tr'},
      );
      app.session.chooseWhole(18, ayah: 10);
      await app.session.start(paused: false);
      expect(app.player.queue.length, 114);
      expect(app.player.first, 17);
      expect(app.player.queue[17], const AyahRange(18, 10, 110));
      expect(app.player.queue[18], const AyahRange(19, 1, 98));
      expect(app.session.choiceName, 'Kehf 10');
    },
  );

  test(
    'the surah reached is saved, so reading goes on from there after a restart',
    () async {
      final TestApp app = await TestApp.open();
      app.session.chooseWhole(2, ayah: 1);
      await app.session.start(paused: false);
      app.player.rangeIndex.value = 4;
      await pumpEventQueue();
      expect(app.settings.read().surah, 5);
    },
  );

  test(
    'a passage, then the next passages; restart goes to its first range',
    () async {
      final TestApp app = await TestApp.open();
      app.session.chooseReciter('bicer');
      final List<Passage> list = app.session.passages;
      final int i = list.indexWhere((Passage p) => p.ranges.length == 2);
      app.session.choosePassage(i);
      await app.session.start(paused: false);
      expect(app.player.reader, 'bicer');
      expect(app.player.queue.take(2), list[i].ranges);
      app.player.rangeIndex.value = 1;
      await app.session.restart();
      expect(app.player.jumped, 0);
    },
  );

  test(
    'another reader without that passage: the whole Quran from where it starts',
    () async {
      final TestApp app = await TestApp.open();
      app.session.chooseReciter('bicer');
      app.session.choosePassage(
        app.session.passages.indexWhere((Passage p) => p.spec == '59:18-24'),
      );
      app.session.chooseReciter('altikulac');
      await app.session.start(paused: false);
      expect(app.session.whole, isTrue);
      expect(app.player.queue[app.player.first], const AyahRange(59, 18, 24));
    },
  );
}
