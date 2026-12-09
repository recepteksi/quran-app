import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/core/constants/failure_message_key.dart';
import 'package:quran_app/domain/quran/enums/reading_control_enum.dart';
import 'package:quran_app/domain/quran/enums/reading_speed_enum.dart';
import 'package:quran_app/domain/quran/enums/repeat_mode_enum.dart';
import 'package:quran_app/domain/settings/enums/app_language_enum.dart';
import 'package:quran_app/domain/update/enums/update_result_enum.dart';
import 'package:quran_sync/quran_sync.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('start: the chosen reading, paused, its title and the reader', () async {
    final TestApp app = await TestApp.open(
      saved: <String, Object>{'lang': 'tr'},
    );
    final ReaderCubit cubit = app.cubit();
    await cubit.start();
    final ReaderReadyState s = cubit.state as ReaderReadyState;
    expect(app.player.startedPaused, isTrue);
    expect(s.title, 'Fâtiha');
    expect(s.readerName, 'Tayyar Altıkulaç');
    expect(s.surahNames.length, 114);
    await cubit.close();
  });

  test('speed and repeater: saved ones apply at start; changes are applied and kept', () async {
    final TestApp app = await TestApp.open(
      saved: <String, Object>{
        'speed': 'fast',
        'repeat': 'ayah',
        'repeatTimes': 3,
      },
    );
    expect(app.player.speed.value, 1.5, reason: 'restored at start');
    expect(app.player.repeat.value?.mode, QuranRepeatMode.ayah);
    expect(app.player.repeat.value?.times, 3);
    final ReaderCubit cubit = app.cubit();
    await cubit.start();
    ReaderReadyState s() => cubit.state as ReaderReadyState;
    expect(s().settings.speed, ReadingSpeedEnum.fast);
    await cubit.setSpeed(ReadingSpeedEnum.slow);
    expect(app.player.speed.value, 0.75);
    await cubit.setRepeat(mode: RepeatModeEnum.range, from: 2, to: 5, gap: 2);
    expect(app.player.repeat.value?.mode, QuranRepeatMode.range);
    expect(
      (app.player.repeat.value?.from, app.player.repeat.value?.to),
      (2, 5),
    );
    expect(app.player.repeat.value?.gapMs, 2000);
    expect(app.settings.read().repeat, RepeatModeEnum.range, reason: 'kept');
    expect(s().settings.repeatGap, 2);
    await cubit.close();
  });

  test('play with nothing loaded starts the reading', () async {
    final TestApp app = await TestApp.open();
    final ReaderCubit cubit = app.cubit();
    await cubit.control(ReadingControlEnum.playPause);
    expect(app.player.startedPaused, isFalse);
    expect(app.player.queue.length, 114);
    await cubit.close();
  });

  test(
    'a reader with passages lists them; the language switches names and texts',
    () async {
      final TestApp app = await TestApp.open(
        saved: <String, Object>{'lang': 'tr'},
      );
      final ReaderCubit cubit = app.cubit();
      await cubit.start();
      await cubit.chooseReciter('bicer');
      expect(
        (cubit.state as ReaderReadyState).passages,
        contains('Haşr 18-24'),
      );
      await cubit.chooseLanguage(AppLanguageEnum.en);
      final ReaderReadyState s = cubit.state as ReaderReadyState;
      expect(s.language, AppLanguageEnum.en);
      expect(s.surahNames.first, 'Al-Fatihah');
      await cubit.close();
    },
  );

  test('update: checked once at start where supported; a failure becomes an error with its key', () async {
    final FakeUpdateService update = FakeUpdateService();
    final TestApp app = await TestApp.open(update: update);
    final ReaderCubit cubit = app.cubit();
    await cubit.start();
    expect(update.checks, 1);
    final ReaderReadyState s = cubit.state as ReaderReadyState;
    expect(s.update?.result, UpdateResultEnum.error);
    expect(s.update?.detail, FailureMessageKey.network);
    expect(s.checking, isFalse);
    await cubit.close();
  });

  test('without the Quran text: only the unavailable state', () async {
    final TestApp app = await TestApp.open(withText: false);
    final ReaderCubit cubit = app.cubit();
    await cubit.start();
    expect(cubit.state, isA<ReaderUnavailableState>());
    await cubit.close();
  });
}
