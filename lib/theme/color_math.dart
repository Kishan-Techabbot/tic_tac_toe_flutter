import 'dart:ui';

/// Brightness, saturation and sepia as one colour matrix.
ColorFilter tintFilter({
  double bright = 1,
  double saturation = 1,
  double sepia = 0,
}) {
  double l(double a, double b, double t) => a + (b - a) * t;
  final s = saturation, k = sepia, b = bright;
  final sat = [
    .213 + .787 * s, .715 - .715 * s, .072 - .072 * s, //
    .213 - .213 * s, .715 + .285 * s, .072 - .072 * s,
    .213 - .213 * s, .715 - .715 * s, .072 + .928 * s,
  ];
  final old = [
    l(1, .393, k),
    l(0, .769, k),
    l(0, .189, k),
    l(0, .349, k),
    l(1, .686, k),
    l(0, .168, k),
    l(0, .272, k),
    l(0, .534, k),
    l(1, .131, k),
  ];
  double cell(int r, int c) =>
      b *
      (old[r * 3] * sat[c] +
          old[r * 3 + 1] * sat[3 + c] +
          old[r * 3 + 2] * sat[6 + c]);
  return ColorFilter.matrix([
    for (var r = 0; r < 3; r++) ...[cell(r, 0), cell(r, 1), cell(r, 2), 0, 0],
    0, 0, 0, 1, 0, //
  ]);
}
