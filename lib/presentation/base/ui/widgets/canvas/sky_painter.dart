import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/sky_palette.dart';

/// The sky behind the reading (Prayer Times TV's): gradient, faint stars,
/// a glow at the horizon and a mosque silhouette resting on it. Sized from
/// the box: the horizon sits at [horizon] of the height, the mosque is
/// scaled to the width (whole on a phone, never huge on a desktop).
class SkyPainter extends CustomPainter {
  SkyPainter({required this.palette, this.horizon = .84});

  final SkyPalette palette;
  final double horizon;

  static const double _mosqueWidth = 940;
  static const double _maxMosqueScale = .9;
  static const int _stars = 90;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final double horizonY = size.height * horizon;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[palette.top, palette.bottom, palette.top],
          stops: const <double>[0, .62, 1],
        ).createShader(rect),
    );

    if (palette.glow.a > 0) {
      final Rect glow = Rect.fromCenter(
        center: Offset(size.width / 2, horizonY),
        width: size.width * 1.3,
        height: math.min(360, size.height * .6),
      );
      canvas.drawOval(
        glow,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[palette.glow, palette.glow.withValues(alpha: 0)],
          ).createShader(glow),
      );
    }

    if (palette.starAlpha > 0) {
      final math.Random rnd = math.Random(7);
      final Paint star = Paint();
      for (int i = 0; i < _stars; i++) {
        final Offset o = Offset(
          rnd.nextDouble() * size.width,
          rnd.nextDouble() * horizonY * .8,
        );
        final double r = rnd.nextDouble() * 1.1 + .3;
        star.color = AppPalette.star.withValues(
          alpha: (rnd.nextDouble() * .35 + .08) * palette.starAlpha,
        );
        canvas.drawCircle(o, r, star);
      }
    }

    _mosque(
      canvas,
      size,
      horizonY,
      math.min(_maxMosqueScale, size.width / _mosqueWidth),
    );
  }

  void _mosque(Canvas canvas, Size size, double b, double scale) {
    final double cx = size.width / 2;
    final Path body = Path();

    void dome(double x, double baseY, double r, double h) {
      body.addRect(Rect.fromLTRB(x - r - 6, baseY - h * .28, x + r + 6, baseY));
      final double top = baseY - h * .28;
      body
        ..moveTo(x - r, top)
        ..cubicTo(x - r, top - h * .55, x - r * .35, top - h * .9, x, top - h)
        ..cubicTo(x + r * .35, top - h * .9, x + r, top - h * .55, x + r, top)
        ..close()
        ..addRect(Rect.fromLTWH(x - 1.2, top - h - h * .22, 2.4, h * .22))
        ..addOval(
          Rect.fromCircle(center: Offset(x, top - h - h * .12), radius: 3),
        );
    }

    void minaret(double x, double height) {
      const double w = 14;
      body.addRect(Rect.fromLTRB(x - w / 2, b - height, x + w / 2, b));
      for (final double f in <double>[.45, .72]) {
        body.addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(
              x - w / 2 - 6,
              b - height * f - 5,
              x + w / 2 + 6,
              b - height * f + 2,
            ),
            const Radius.circular(2),
          ),
        );
      }
      body
        ..moveTo(x - w / 2, b - height)
        ..lineTo(x, b - height - 46)
        ..lineTo(x + w / 2, b - height)
        ..close()
        ..addRect(Rect.fromLTWH(x - 1, b - height - 62, 2, 16));
    }

    body.addRect(Rect.fromLTRB(cx - 340, b - 30, cx + 340, b));
    dome(cx - 285, b - 30, 30, 52);
    dome(cx + 285, b - 30, 30, 52);
    dome(cx - 185, b - 30, 54, 86);
    dome(cx + 185, b - 30, 54, 86);
    dome(cx, b - 30, 100, 100);
    minaret(cx - 395, 215);
    minaret(cx + 395, 215);
    minaret(cx - 455, 180);
    minaret(cx + 455, 180);

    canvas
      ..save()
      ..translate(cx, b)
      ..scale(scale)
      ..translate(-cx, -b)
      ..drawPath(
        body,
        Paint()..color = AppPalette.mosque.withValues(alpha: .55),
      )
      ..restore();
    final Rect line = Rect.fromLTWH(0, b, size.width, 1);
    canvas.drawRect(
      line,
      Paint()
        ..shader = LinearGradient(
          colors: <Color>[
            AppPalette.accent.withValues(alpha: 0),
            AppPalette.accent.withValues(alpha: .45),
            AppPalette.accent.withValues(alpha: 0),
          ],
        ).createShader(line),
    );
  }

  @override
  bool shouldRepaint(SkyPainter old) =>
      old.palette != palette || old.horizon != horizon;
}
