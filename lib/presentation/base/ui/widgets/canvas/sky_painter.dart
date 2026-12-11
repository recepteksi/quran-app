import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/domain/settings/enums/sky_phase_enum.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/sky_palette.dart';

/// The sky behind the reading (Prayer Times TV's): gradient, faint stars,
/// a glow at the horizon, the light of the hour (a crescent at night and
/// dawn, the sun by day, the setting sun at dusk) and a mosque silhouette
/// resting on the horizon. Sized from the box: the horizon sits at
/// [horizon] of the height, the mosque is scaled to the width (whole on a
/// phone, never huge on a desktop).
///
/// Every measure is named below. Fractions (`…Of…`) are of the box; the
/// mosque's are in its own drawing units, [_mosqueWidth] wide, centred on
/// the box with its base on the horizon.
///
/// The gradient runs top, bottom at the horizon band, top again below; the
/// stars sit at fixed places (one seed); the crescent is a disc less a
/// smaller disc shifted right and up; domes are (x from centre, radius,
/// height), minarets (x from centre, height), each drawn as a mirrored pair
/// except the main dome. The crescent or the sun is sized from the box's
/// shorter side.
class SkyPainter extends CustomPainter {
  SkyPainter({required this.palette, this.horizon = _defaultHorizon});

  final SkyPalette palette;
  final double horizon;

  static const double _defaultHorizon = .84;
  static const double _none = 0;
  static const double _full = 1;
  static const double _half = .5;

  static const double _bottomStop = .62;

  static const double _glowWidthOfBox = 1.3;
  static const double _glowMaxHeight = 360;
  static const double _glowHeightOfBox = .6;

  static const int _stars = 90;
  static const int _starSeed = 7;
  static const double _starSkyOfHorizon = .8;
  static const double _starRadiusRange = 1.1;
  static const double _starMinRadius = .3;
  static const double _starAlphaRange = .35;
  static const double _starMinAlpha = .08;

  static const double _lightOfSide = .055;
  static const double _lightMin = 8;
  static const double _lightMax = 34;
  static const double _nightMoonX = .8;
  static const double _nightMoonY = .17;
  static const double _dawnMoonX = .2;
  static const double _dawnMoonY = .2;
  static const double _dawnMoonSize = .8;
  static const double _dawnMoonAlpha = .55;
  static const double _daySunX = .78;
  static const double _daySunY = .18;
  static const double _daySunAlpha = .85;
  static const double _duskSunX = .84;
  static const double _duskSunRise = 1.2;
  static const double _duskSunSize = 1.6;
  static const double _duskSunAlpha = .9;

  static const double _moonHalo = 3;
  static const double _moonHaloAlpha = .12;
  static const double _moonAlpha = .9;
  static const double _biteShiftX = .45;
  static const double _biteShiftY = -.2;
  static const double _biteSize = .88;

  static const double _sunHalo = 3.2;
  static const double _sunHaloAlpha = .28;
  static const double _sunAlpha = .95;

  static const double _mosqueWidth = 940;
  static const double _maxMosqueScale = .9;
  static const double _mosqueAlpha = .55;
  static const double _baseHalfWidth = 340;
  static const double _baseHeight = 30;
  static const double _domeSkirt = 6;
  static const double _drumOfHeight = .28;
  static const double _shoulderOfHeight = .55;
  static const double _neckOfRadius = .35;
  static const double _neckOfHeight = .9;
  static const double _spireWidth = 2.4;
  static const double _spireOfHeight = .22;
  static const double _finialAtOfHeight = .12;
  static const double _finialRadius = 3;

  static const (double, double, double) _smallDome = (285, 30, 52);
  static const (double, double, double) _middleDome = (185, 54, 86);
  static const (double, double, double) _mainDome = (0, 100, 100);

  static const (double, double) _innerMinaret = (395, 215);
  static const (double, double) _outerMinaret = (455, 180);
  static const double _minaretWidth = 14;
  static const double _balconyOverhang = 6;
  static const double _balconyAbove = 5;
  static const double _balconyBelow = 2;
  static const double _balconyRadius = 2;
  static const double _lowerBalcony = .45;
  static const double _upperBalcony = .72;
  static const double _capHeight = 46;
  static const double _rodHeight = 16;
  static const double _rodWidth = 2;

  static const double _lineHeight = 1;
  static const double _lineAlpha = .45;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final double horizonY = size.height * horizon;
    canvas
      ..clipRect(rect)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[palette.top, palette.bottom, palette.top],
            stops: const <double>[_none, _bottomStop, _full],
          ).createShader(rect),
      );

    if (palette.glow.a > _none) {
      final Rect glow = Rect.fromCenter(
        center: Offset(size.width * _half, horizonY),
        width: size.width * _glowWidthOfBox,
        height: math.min(_glowMaxHeight, size.height * _glowHeightOfBox),
      );
      canvas.drawOval(
        glow,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              palette.glow,
              palette.glow.withValues(alpha: _none),
            ],
          ).createShader(glow),
      );
    }

    if (palette.starAlpha > _none) {
      final math.Random rnd = math.Random(_starSeed);
      final Paint star = Paint();
      for (int i = ValueConstants.zero; i < _stars; i++) {
        final Offset o = Offset(
          rnd.nextDouble() * size.width,
          rnd.nextDouble() * horizonY * _starSkyOfHorizon,
        );
        final double r = rnd.nextDouble() * _starRadiusRange + _starMinRadius;
        star.color = AppPalette.star.withValues(
          alpha:
              (rnd.nextDouble() * _starAlphaRange + _starMinAlpha) *
              palette.starAlpha,
        );
        canvas.drawCircle(o, r, star);
      }
    }

    _light(canvas, size, horizonY);

    _mosque(
      canvas,
      size,
      horizonY,
      math.min(_maxMosqueScale, size.width / _mosqueWidth),
    );
  }

  void _light(Canvas canvas, Size size, double horizonY) {
    final double r = (size.shortestSide * _lightOfSide).clamp(
      _lightMin,
      _lightMax,
    );
    switch (palette.phase) {
      case SkyPhaseEnum.night:
        _crescent(
          canvas,
          Offset(size.width * _nightMoonX, size.height * _nightMoonY),
          r,
          _full,
        );
      case SkyPhaseEnum.dawn:
        _crescent(
          canvas,
          Offset(size.width * _dawnMoonX, size.height * _dawnMoonY),
          r * _dawnMoonSize,
          _dawnMoonAlpha,
        );
      case SkyPhaseEnum.day:
        _sun(
          canvas,
          Offset(size.width * _daySunX, size.height * _daySunY),
          r,
          _daySunAlpha,
        );
      case SkyPhaseEnum.dusk:
        canvas
          ..save()
          ..clipRect(Rect.fromLTWH(_none, _none, size.width, horizonY));
        _sun(
          canvas,
          Offset(size.width * _duskSunX, horizonY - r * _duskSunRise),
          r * _duskSunSize,
          _duskSunAlpha,
        );
        canvas.restore();
    }
  }

  void _crescent(Canvas canvas, Offset c, double r, double alpha) {
    final Rect halo = Rect.fromCircle(center: c, radius: r * _moonHalo);
    canvas.drawCircle(
      c,
      r * _moonHalo,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            AppPalette.moon.withValues(alpha: _moonHaloAlpha * alpha),
            AppPalette.moon.withValues(alpha: _none),
          ],
        ).createShader(halo),
    );
    final Path moon = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: c, radius: r)),
      Path()..addOval(
        Rect.fromCircle(
          center: c + Offset(r * _biteShiftX, r * _biteShiftY),
          radius: r * _biteSize,
        ),
      ),
    );
    canvas.drawPath(
      moon,
      Paint()..color = AppPalette.moon.withValues(alpha: _moonAlpha * alpha),
    );
  }

  void _sun(Canvas canvas, Offset c, double r, double alpha) {
    final Rect halo = Rect.fromCircle(center: c, radius: r * _sunHalo);
    canvas
      ..drawCircle(
        c,
        r * _sunHalo,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              AppPalette.sun.withValues(alpha: _sunHaloAlpha * alpha),
              AppPalette.sun.withValues(alpha: _none),
            ],
          ).createShader(halo),
      )
      ..drawCircle(
        c,
        r,
        Paint()..color = AppPalette.sun.withValues(alpha: _sunAlpha * alpha),
      );
  }

  void _mosque(Canvas canvas, Size size, double b, double scale) {
    final double cx = size.width * _half;
    final double domeBase = b - _baseHeight;
    final Path body = Path();

    void dome(double x, double r, double h) {
      final double top = domeBase - h * _drumOfHeight;
      body
        ..addRect(
          Rect.fromLTRB(x - r - _domeSkirt, top, x + r + _domeSkirt, domeBase),
        )
        ..moveTo(x - r, top)
        ..cubicTo(
          x - r,
          top - h * _shoulderOfHeight,
          x - r * _neckOfRadius,
          top - h * _neckOfHeight,
          x,
          top - h,
        )
        ..cubicTo(
          x + r * _neckOfRadius,
          top - h * _neckOfHeight,
          x + r,
          top - h * _shoulderOfHeight,
          x + r,
          top,
        )
        ..close()
        ..addRect(
          Rect.fromLTWH(
            x - _spireWidth * _half,
            top - h - h * _spireOfHeight,
            _spireWidth,
            h * _spireOfHeight,
          ),
        )
        ..addOval(
          Rect.fromCircle(
            center: Offset(x, top - h - h * _finialAtOfHeight),
            radius: _finialRadius,
          ),
        );
    }

    void domePair((double, double, double) d) {
      dome(cx - d.$1, d.$2, d.$3);
      dome(cx + d.$1, d.$2, d.$3);
    }

    void minaret(double x, double height) {
      const double w = _minaretWidth * _half;
      body.addRect(Rect.fromLTRB(x - w, b - height, x + w, b));
      for (final double f in <double>[_lowerBalcony, _upperBalcony]) {
        body.addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(
              x - w - _balconyOverhang,
              b - height * f - _balconyAbove,
              x + w + _balconyOverhang,
              b - height * f + _balconyBelow,
            ),
            const Radius.circular(_balconyRadius),
          ),
        );
      }
      body
        ..moveTo(x - w, b - height)
        ..lineTo(x, b - height - _capHeight)
        ..lineTo(x + w, b - height)
        ..close()
        ..addRect(
          Rect.fromLTWH(
            x - _rodWidth * _half,
            b - height - _capHeight - _rodHeight,
            _rodWidth,
            _rodHeight,
          ),
        );
    }

    void minaretPair((double, double) m) {
      minaret(cx - m.$1, m.$2);
      minaret(cx + m.$1, m.$2);
    }

    body.addRect(
      Rect.fromLTRB(cx - _baseHalfWidth, domeBase, cx + _baseHalfWidth, b),
    );
    domePair(_smallDome);
    domePair(_middleDome);
    dome(cx + _mainDome.$1, _mainDome.$2, _mainDome.$3);
    minaretPair(_innerMinaret);
    minaretPair(_outerMinaret);

    canvas
      ..save()
      ..translate(cx, b)
      ..scale(scale)
      ..translate(-cx, -b)
      ..drawPath(
        body,
        Paint()..color = AppPalette.mosque.withValues(alpha: _mosqueAlpha),
      )
      ..restore();
    final Rect line = Rect.fromLTWH(_none, b, size.width, _lineHeight);
    canvas.drawRect(
      line,
      Paint()
        ..shader = LinearGradient(
          colors: <Color>[
            AppPalette.accent.withValues(alpha: _none),
            AppPalette.accent.withValues(alpha: _lineAlpha),
            AppPalette.accent.withValues(alpha: _none),
          ],
        ).createShader(line),
    );
  }

  @override
  bool shouldRepaint(SkyPainter old) =>
      old.palette != palette || old.horizon != horizon;
}
