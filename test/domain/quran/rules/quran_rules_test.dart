import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/domain/quran/rules/quran_rules.dart';
import 'package:quran_sync/quran_sync.dart';

Clip clip(int s, int from, int to, {String? passage}) => Clip(
  surah: s,
  from: from,
  to: to,
  file: null,
  url: 'https://x/$s',
  offset: 0,
  basmalaEnd: null,
  ayahs: const <AyahTiming>[],
  download: true,
  passage: passage,
);

void main() {
  test('one passage per recording, its clips joined, in Mushaf order', () {
    final List<Passage> p = QuranRules.recordedPassages(<Clip>[
      clip(59, 1, 24),
      clip(59, 18, 24, passage: 'asr_059'),
      clip(2, 1, 20, passage: 'asr_001'),
      clip(1, 5, 7, passage: 'asr_001'),
      clip(3, 28, 30, passage: 'asr_003'),
    ]);
    expect(p.map((Passage x) => x.spec), <String>[
      '1:5-7,2:1-20',
      '3:28-30',
      '59:18-24',
    ]);
  });

  test('a reader without passage recordings has none', () {
    expect(
      QuranRules.recordedPassages(<Clip>[clip(1, 1, 7), clip(2, 1, 286)]),
      isEmpty,
    );
  });

  test('labels', () {
    String name(int s) =>
        <int, String>{1: 'Fâtiha', 2: 'Bakara', 17: 'İsrâ', 62: 'Cuma'}[s]!;
    int count(int s) => <int, int>{1: 7, 2: 286, 17: 111, 62: 11}[s]!;
    String label(String spec) =>
        QuranRules.passageLabel(Passage.parse(spec, count), name, count);
    expect(label('2:1-5'), 'Bakara 1-5');
    expect(label('17:31-40,17:78-84'), 'İsrâ 31-40, 78-84');
    expect(label('1:5-7,2:1-20'), 'Fâtiha 5-7 · Bakara 1-20');
    expect(label('62:-'), 'Cuma');
    expect(label('2:255'), 'Bakara 255');
  });

  test('downloads start at the surah being read and wrap around', () {
    final List<int> order = <int>[1, 2, 3, 4, 5]
      ..sort(
        (int a, int b) => QuranRules.downloadOrder(
          a,
          3,
        ).compareTo(QuranRules.downloadOrder(b, 3)),
      );
    expect(order, <int>[3, 4, 5, 1, 2]);
  });
}
