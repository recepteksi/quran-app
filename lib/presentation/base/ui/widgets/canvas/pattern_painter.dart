import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';

/// A faint geometric pattern behind the reading: eight-pointed stars (two
/// squares turned 45° to each other) on a lattice, in the theme's accent on
/// its background, darker at the edges so the text in the middle stays calm.
/// Measures (`…OfCell`) are fractions of one lattice cell.
class PatternPainter extends CustomPainter {
  const PatternPainter({required this.ground, required this.accent});

  final Color ground;
  final Color accent;

  static const double _none = 0;
  static const double _half = .5;
  static const double _twice = 2;

  static const double _maxCell = 72;
  static const double _minCell = 28;
  static const double _cellsPerSide = 5;

  static const double _starOfCell = .27;
  static const double _linkGapOfStar = 1.3;
  static const double _diamondOfStar = .6;
  static const int _squares = 2;
  static const double _turn = math.pi / 4;

  static const double _stroke = 1;
  static const double _starAlpha = .14;
  static const double _linkAlpha = .07;

  static const double _vignetteRadius = .9;
  static const double _middleAlpha = .55;
  static const double _edgeAlpha = .45;
  static const double _clearStop = .55;
  static const double _edgeStop = 1;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = ground);

    final double cell = math.min(
      _maxCell,
      math.max(_minCell, size.shortestSide / _cellsPerSide),
    );
    final double side = cell * _starOfCell;
    final double gap = side * _linkGapOfStar;
    final double d = side * _diamondOfStar;
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..color = accent.withValues(alpha: _starAlpha);
    final Paint link = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..color = accent.withValues(alpha: _linkAlpha);

    for (double y = _none; y <= size.height + cell; y += cell) {
      for (double x = _none; x <= size.width + cell; x += cell) {
        final Offset c = Offset(x, y);
        canvas
          ..save()
          ..translate(c.dx, c.dy);
        for (int k = ValueConstants.zero; k < _squares; k++) {
          canvas
            ..rotate(_turn)
            ..drawRect(
              Rect.fromCenter(
                center: Offset.zero,
                width: side * _twice,
                height: side * _twice,
              ),
              line,
            );
        }
        canvas.restore();
        final Offset m = c + Offset(cell * _half, cell * _half);
        canvas
          ..drawLine(
            c + Offset(gap, _none),
            c + Offset(cell - gap, _none),
            link,
          )
          ..drawLine(
            c + Offset(_none, gap),
            c + Offset(_none, cell - gap),
            link,
          )
          ..drawPath(
            Path()
              ..moveTo(m.dx, m.dy - d)
              ..lineTo(m.dx + d, m.dy)
              ..lineTo(m.dx, m.dy + d)
              ..lineTo(m.dx - d, m.dy)
              ..close(),
            link,
          );
      }
    }

    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: _vignetteRadius,
          colors: <Color>[
            ground.withValues(alpha: _middleAlpha),
            ground.withValues(alpha: _none),
            AppPalette.mosque.withValues(alpha: _edgeAlpha),
          ],
          stops: const <double>[_none, _clearStop, _edgeStop],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(PatternPainter old) =>
      old.ground != ground || old.accent != accent;
}
