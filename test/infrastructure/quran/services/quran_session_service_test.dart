import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/domain/settings/read_models/app_settings_read_model.dart';
import 'package:quran_sync/quran_sync.dart';

import '../../../helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the Turkish readers first, Altıkulaç (the default) and Biçer complete, '
      'the newer sets lacking a few surahs (Altıkulaç reads those); then '
      'Alafasy, Husary, Minshawi', () async {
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
      'sehitoglu': 93,
      'topcuoglu': 112,
      'alafasy': 114,
      'husary': 114,
      'minshawi': 114,
    });
  });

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

  test('the ayah reached is saved: a new start goes on from there', () async {
    final TestApp app = await TestApp.open();
    app.session.chooseWhole(2, ayah: 1);
    await app.session.start(paused: false);
    app.player.reach(4, 3);
    final AppSettingsReadModel s = app.settings.read();
    expect((s.surah, s.ayah), (5, 3));
    await app.session.start(paused: true);
    expect(app.player.first, 4);
    expect(app.player.queue[4], const AyahRange(5, 3, 120));
    expect(app.session.whole, isTrue);
  });

  test('back from where it went on: ayah by ayah, or to the start', () async {
    final TestApp app = await TestApp.open();
    app.session.chooseWhole(2, ayah: 100);
    await app.session.start(paused: false);
    app.player.reach(1, 100);
    expect(app.session.currentRange, const AyahRange(2, 1, 286));
    await app.session.previousAyah();
    expect(app.player.position.value?.ayah, 99);
    await app.session.previousAyah();
    expect(app.player.position.value?.ayah, 98);
    expect(app.settings.read().ayah, 98);
    await app.session.restart();
    expect(app.player.position.value?.ayah, 1);
    expect(app.player.queue[1], const AyahRange(2, 1, 286));
  });

  test(
    'leaving the surah it went on in makes that surah whole again',
    () async {
      final TestApp app = await TestApp.open();
      app.session.chooseWhole(2, ayah: 100);
      await app.session.start(paused: false);
      app.player.reach(1, 286);
      app.player.reach(2, 1);
      expect(app.player.queue[1], const AyahRange(2, 1, 286));
    },
  );

  test(
    'a passage goes on from the ayah reached; chosen again, from its start',
    () async {
      final TestApp app = await TestApp.open();
      app.session.chooseReciter('bicer');
      final int i = app.session.passages.indexWhere(
        (Passage p) => p.ranges.length == 2,
      );
      final List<AyahRange> ranges = app.session.passages[i].ranges;
      app.session.choosePassage(i);
      await app.session.start(paused: false);
      app.player.reach(1, ranges[1].from + 1);
      await app.session.start(paused: true);
      expect(app.settings.read().passage, i);
      expect(app.player.first, 1);
      expect(app.player.queue[1].from, ranges[1].from + 1);
      app.session.choosePassage(i);
      await app.session.start(paused: false);
      expect(app.player.first, 0);
      expect(app.player.queue.take(2), ranges);
    },
  );

  test('a choice is not overwritten by the old reading still moving', () async {
    final TestApp app = await TestApp.open();
    await app.session.start(paused: false);
    app.player.reach(0, 2);
    app.session.chooseWhole(18, ayah: 10);
    app.player.reach(0, 3);
    final AppSettingsReadModel s = app.settings.read();
    expect((s.surah, s.ayah), (18, 10));
  });

  test(
    'a range repeat goes on from its first ayah, and may reach back',
    () async {
      final TestApp app = await TestApp.open(
        saved: <String, Object>{
          'surah': 2,
          'ayah': 7,
          'repeat': 'range',
          'repeatSurah': 2,
          'repeatFrom': 5,
          'repeatTo': 10,
        },
      );
      await app.session.start(paused: true);
      expect(app.player.queue[1].from, 5);
      app.player.reach(1, 5);
      await app.settings.write(app.settings.read().copyWith(repeatFrom: 3));
      app.session.applyListening();
      expect(app.player.queue[1].from, 3);
      expect(app.player.position.value?.ayah, 3);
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
