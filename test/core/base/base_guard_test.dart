import 'package:either_dart/either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/base/base_service.dart';
import 'package:quran_app/core/failure/failure.dart';

class _Probe extends BaseService {
  const _Probe();
}

void main() {
  const _Probe probe = _Probe();
  const Failure failure = StorageFailure('key');

  test(
    'a result is Right; a throw is Left(failure) and onFailure tidies up',
    () async {
      expect((await probe.guard(() async => 7, failure)).right, 7);
      bool tidied = false;
      final Either<Failure, int> r = await probe.guard<int>(
        () async => throw StateError('disk'),
        failure,
        onFailure: () => tidied = true,
      );
      expect(r.left, failure);
      expect(tidied, isTrue);
    },
  );

  test('guardSync: the same for synchronous work', () {
    expect(probe.guardSync(() => 'ok', failure).right, 'ok');
    expect(
      probe.guardSync<String>(() => throw StateError('x'), failure).left,
      failure,
    );
  });
}
