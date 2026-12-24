import 'dart:io';

import 'package:flutter/services.dart';

/// The fonts a phone draws with, for tests that measure text: Flutter's test
/// font has only wide squares, so its sizes say nothing about a real screen.
/// Roboto comes with the Flutter SDK, the Arabic one with quran_sync.
Future<void> loadRealFonts() async {
  final String sdk = Platform.environment['FLUTTER_ROOT']!;
  final File roboto = File(
    '$sdk/bin/cache/artifacts/material_fonts/Roboto-Medium.ttf',
  );
  await (FontLoader(
    'Roboto',
  )..addFont(roboto.readAsBytes().then(ByteData.sublistView))).load();
  const String amiri =
      'packages/quran_sync/assets/fonts/AmiriQuran-Regular.ttf';
  await (FontLoader(
    'packages/quran_sync/AmiriQuran',
  )..addFont(rootBundle.load(amiri))).load();
}
