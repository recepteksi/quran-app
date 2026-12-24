import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/domain/device/read_models/auto_start_read_model.dart';
import 'package:quran_app/infrastructure/device/services/auto_start_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const AutoStartService service = AutoStartService();
  const MethodChannel channel = MethodChannel('open_on_wake');

  void device(Future<Object?> Function(MethodCall call) answer) =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, answer);

  test('turned on and off, with the words of the notification', () async {
    bool on = false;
    MethodCall? last;
    device((MethodCall c) async {
      if (c.method == 'status') {
        return <String, bool>{'enabled': on, 'allowed': false};
      }
      last = c;
      on = c.method == 'enable';
      return null;
    });
    AutoStartReadModel s = (await service.set(
      enabled: true,
      channel: 'Otomatik',
      notice: 'Kendi açılır',
    )).right;
    expect((s.enabled, s.canOpen), (true, false));
    expect(last!.arguments, <String, String>{
      'title': '',
      'text': 'Kendi açılır',
      'channel': 'Otomatik',
    });
    s = (await service.set(enabled: false, channel: '', notice: '')).right;
    expect(s.enabled, isFalse);
  });

  test('a device that fails is a failure, not a crash', () async {
    device((MethodCall c) async => throw PlatformException(code: 'x'));
    expect((await service.read()).isLeft, isTrue);
    expect((await service.openPermission()).isLeft, isTrue);
  });
}
