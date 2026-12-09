import 'package:flutter/painting.dart';

/// The windows every page and sheet is tested on (docs/RESPONSIVE.md): the
/// car's head unit first, a small and a usual phone, a phone on its side, a
/// tablet and a desktop window. Any overflow fails the test.
const Map<String, Size> screens = <String, Size>{
  'car': Size(1024, 600),
  'small phone': Size(360, 640),
  'phone': Size(390, 844),
  'phone landscape': Size(844, 390),
  'tablet': Size(1280, 800),
  'desktop': Size(1600, 1000),
};
