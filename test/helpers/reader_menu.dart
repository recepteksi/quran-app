import 'package:flutter_test/flutter_test.dart';

/// Opens the reading screen's menu (the bottom bar's menu button), where
/// the reading, reader, voices and settings are.
Future<void> openReaderMenu(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Menü'));
  await tester.pumpAndSettle();
}
