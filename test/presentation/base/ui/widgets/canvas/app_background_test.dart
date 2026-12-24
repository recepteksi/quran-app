import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/domain/settings/enums/reader_background_enum.dart';
import 'package:quran_app/domain/settings/enums/reader_colors_enum.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/widgets/canvas/app_background.dart';

import '../../../../../helpers/screens.dart';

const int _barHeight = 90;
const int _stroke = 6;
const double _readable = 4.5;

double _contrast(Color a, Color b) {
  final double x = a.computeLuminance() + .05;
  final double y = b.computeLuminance() + .05;
  return math.max(x, y) / math.min(x, y);
}

/// The brightest patch the text can stand on, as a contrast with the ink. A
/// patch is as wide as a letter's stroke: one small star hides nothing.
Future<double> _worst(WidgetTester tester, Key key) async {
  final RenderRepaintBoundary box = tester.renderObject(find.byKey(key));
  final ui.Image image = await box.toImage();
  final ByteData data = (await image.toByteData())!;
  final int height = image.height - _barHeight;
  double worst = double.infinity;
  for (int top = 0; top + _stroke <= height; top += _stroke) {
    for (int left = 0; left + _stroke <= image.width; left += _stroke) {
      int r = 0;
      int g = 0;
      int b = 0;
      for (int y = top; y < top + _stroke; y++) {
        for (int x = left; x < left + _stroke; x++) {
          final int at = (y * image.width + x) * 4;
          r += data.getUint8(at);
          g += data.getUint8(at + 1);
          b += data.getUint8(at + 2);
        }
      }
      const int n = _stroke * _stroke;
      final Color ground = Color.fromARGB(255, r ~/ n, g ~/ n, b ~/ n);
      worst = math.min(worst, _contrast(AppPalette.ink, ground));
    }
  }
  image.dispose();
  return worst;
}

void main() {
  tearDown(() => AppPalette.apply(ReaderColorsEnum.navyGold));

  // The drawn backgrounds had a dark box under the text for this, and it looked
  // like a black slab on the sky (user's photo, 2026-12-24).
  for (final MapEntry<String, Size> screen in screens.entries) {
    testWidgets('no moon, sun or arch hides a word without a box: '
        '${screen.key}', (WidgetTester tester) async {
      tester.view
        ..physicalSize = screen.value
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final List<String> unreadable = <String>[];
      for (final ReaderColorsEnum colors in ReaderColorsEnum.values) {
        AppPalette.apply(colors);
        for (final ReaderBackgroundEnum b in ReaderBackgroundEnum.values) {
          final Key key = ValueKey<String>('${colors.name} ${b.name}');
          await tester.pumpWidget(
            RepaintBoundary(
              key: key,
              child: AppBackground(
                background: b,
                child: const SizedBox.expand(),
              ),
            ),
          );
          final double worst = (await tester.runAsync(
            () => _worst(tester, key),
          ))!;
          if (worst < _readable) {
            unreadable.add(
              '${colors.name} ${b.name}: ${worst.toStringAsFixed(1)}',
            );
          }
        }
      }
      expect(unreadable, isEmpty);
    });
  }
}
