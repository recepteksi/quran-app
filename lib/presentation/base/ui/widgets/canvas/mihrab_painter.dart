import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';

/// A mihrab behind the reading (Prayer Times TV's arch): a pointed arch
/// filling the box, a second one inside it, a warm light within and a lamp
/// hanging from the top, all in the theme's accent on its background.
/// Measures (`…OfArch`) are fractions of the arch's width.
class MihrabPainter extends CustomPainter {
  const MihrabPainter({required this.ground, required this.accent});

  final Color ground;
  final Color accent;

  static const double _none = 0;
  static const double _half = .5;
  static const double _twice = 2;

  static const double _widthOfBox = .86;
  static const double _widthOfHeight = 1.1;
  static const double _topOfBox = .06;
  static const double _springOfArch = .42;
  static const double _curveOfArch = .25;
  static const double _apexOfArch = .14;
  static const double _insetRise = 1.6;
  static const double _innerInsetOfArch = .03;

  static const double _minStroke = 1;
  static const double _strokePerWidth = 400;
  static const double _lineAlpha = .4;
  static const double _innerLineAlpha = .16;

  static const Alignment _lightAt = Alignment(_none, -.35);
  static const double _lightRadius = .9;
  static const double _lightAlpha = .13;

  static const double _chainFromOfArch = .05;
  static const double _lampAtOfArch = .3;
  static const double _lampOfArch = .035;
  static const double _lampGlow = 4;
  static const double _lampGlowAlpha = .22;
  static const double _chainAlpha = .35;
  static const double _bowlAlpha = .55;
  static const double _rimRise = .4;
  static const double _bowlSide = .9;
  static const double _bowlDepth = 1.1;

  static const double _starAtOfArch = .01;
  static const double _minStar = 3;
  static const double _starOfArch = .012;
  static const double _starAlpha = .6;
  static const int _squares = 2;
  static const double _turn = math.pi / 4;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = ground);

    final double w = math.min(
      size.width * _widthOfBox,
      size.height * _widthOfHeight,
    );
    final double cx = size.width * _half;
    final double left = cx - w * _half;
    final double right = cx + w * _half;
    final double top = size.height * _topOfBox;
    final double bottom = size.height;
    final double spring = top + w * _springOfArch;

    Path arch(double inset) {
      final double l = left + inset;
      final double r = right - inset;
      final double t = top + inset * _insetRise;
      return Path()
        ..moveTo(l, bottom)
        ..lineTo(l, spring)
        ..cubicTo(
          l,
          spring - w * _curveOfArch,
          cx - w * _apexOfArch,
          t + w * _apexOfArch,
          cx,
          t,
        )
        ..cubicTo(
          cx + w * _apexOfArch,
          t + w * _apexOfArch,
          r,
          spring - w * _curveOfArch,
          r,
          spring,
        )
        ..lineTo(r, bottom);
    }

    final Rect inside = Rect.fromLTRB(left, top, right, bottom);
    canvas
      ..save()
      ..clipPath(arch(_none)..close())
      ..drawRect(
        inside,
        Paint()
          ..shader = RadialGradient(
            center: _lightAt,
            radius: _lightRadius,
            colors: <Color>[
              accent.withValues(alpha: _lightAlpha),
              accent.withValues(alpha: _none),
            ],
          ).createShader(inside),
      )
      ..restore();

    final double stroke = math.max(_minStroke, w / _strokePerWidth);
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = accent.withValues(alpha: _lineAlpha);
    canvas
      ..drawPath(arch(_none), line)
      ..drawPath(
        arch(w * _innerInsetOfArch),
        line..color = accent.withValues(alpha: _innerLineAlpha),
      );

    final double lampY = top + w * _lampAtOfArch;
    final double lr = w * _lampOfArch;
    final Offset lamp = Offset(cx, lampY);
    final Paint chain = Paint()
      ..strokeWidth = stroke
      ..color = accent.withValues(alpha: _chainAlpha);
    canvas
      ..drawLine(
        Offset(cx, top + w * _chainFromOfArch),
        Offset(cx, lampY - lr),
        chain,
      )
      ..drawCircle(
        lamp,
        lr * _lampGlow,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              AppPalette.sun.withValues(alpha: _lampGlowAlpha),
              AppPalette.sun.withValues(alpha: _none),
            ],
          ).createShader(Rect.fromCircle(center: lamp, radius: lr * _lampGlow)),
      )
      ..drawPath(
        Path()
          ..moveTo(cx - lr, lampY - lr * _rimRise)
          ..lineTo(cx + lr, lampY - lr * _rimRise)
          ..quadraticBezierTo(
            cx + lr * _bowlSide,
            lampY + lr,
            cx,
            lampY + lr * _bowlDepth,
          )
          ..quadraticBezierTo(
            cx - lr * _bowlSide,
            lampY + lr,
            cx - lr,
            lampY - lr * _rimRise,
          )
          ..close(),
        Paint()..color = accent.withValues(alpha: _bowlAlpha),
      );

    canvas
      ..save()
      ..translate(cx, top * _half + w * _starAtOfArch);
    final Paint star = Paint()..color = accent.withValues(alpha: _starAlpha);
    final double s = math.max(_minStar, w * _starOfArch);
    for (int k = ValueConstants.zero; k < _squares; k++) {
      canvas
        ..rotate(_turn)
        ..drawRect(Rect.fromLTWH(-s, -s, s * _twice, s * _twice), star);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(MihrabPainter old) =>
      old.ground != ground || old.accent != accent;
}
