import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../art/vector.dart';
import 'textures.dart';

Color rgb(int v) => Color(0xff000000 | v);

/// Red, green, blue, then alpha: `rgba(0xffd89a77)`.
Color rgba(int v) => Color(((v & 0xff) << 24) | (v >> 8));

Color mix(Color a, double share, Color b) => Color.lerp(b, a, share)!;

/* ---------- fills ---------- */

/// One paint layer of a surface.
sealed class Fill {
  const Fill({
    this.tile,
    this.at = Offset.zero,
    this.repeatX = true,
    this.repeatY = true,
  });

  /// Paint in cells of this size instead of once over the whole box. An infinite side fills the box.
  final Size? tile;
  final Offset at;
  final bool repeatX, repeatY;
}

class Flat extends Fill {
  const Flat(this.color);
  final Color color;
}

/// Colours with positions in 0..1, or in pixels along the gradient when [px].
abstract class Ramp extends Fill {
  const Ramp(
    this.colors, {
    this.stops,
    this.px = false,
    this.repeating = false,
    super.tile,
    super.at,
    super.repeatX,
    super.repeatY,
  });
  final List<Color> colors;
  final List<double>? stops;
  final bool px, repeating;
}

class Linear extends Ramp {
  /// [angle] in degrees: 180 runs down, 90 runs right.
  const Linear(
    super.colors, {
    super.stops,
    this.angle = 180,
    super.px,
    super.repeating,
    super.tile,
    super.at,
    super.repeatX,
    super.repeatY,
  });
  final double angle;
}

class Radial extends Ramp {
  /// Reaches the farthest corner unless [radius] (pixels) or [reach] (share of width and height) is given.
  const Radial(
    super.colors, {
    super.stops,
    this.x = .5,
    this.y = .5,
    this.circle = true,
    this.radius,
    this.reach,
    super.px,
    super.tile,
    super.at,
    super.repeatX,
    super.repeatY,
  });
  final double x, y;
  final bool circle;
  final Size? radius, reach;
}

class Conic extends Ramp {
  /// Stops and [from] are in degrees; the pattern repeats until the circle is full.
  const Conic(super.colors, {required List<double> degrees, this.from = 0})
    : super(stops: degrees);
  final double from;
}

/// A drawing as a fill.
class Picture extends Fill {
  const Picture(this.art, {this.cover = false});
  final Art art;
  final bool cover;
}

/// Seamless grain, tiled at [size] logical pixels.
class Grain extends Fill {
  const Grain(this.texture, Size size, {super.at}) : super(tile: size);
  final GrainTexture texture;
}

/* ---------- shadows, corners, borders ---------- */

/// A box, inset or silhouette shadow. [blur] is the full blur width of a box shadow.
class Shade {
  const Shade(
    this.color, {
    this.x = 0,
    this.y = 0,
    this.blur = 0,
    this.spread = 0,
    this.inset = false,
  });
  final Color color;
  final double x, y, blur, spread;
  final bool inset;
  double get reach => max(x.abs(), y.abs()) + spread + blur * 1.6;
}

/// Solid outline [width] thick.
Shade ring(double width, Color c) => Shade(c, spread: width);
Shade innerRing(double width, Color c) => Shade(c, spread: width, inset: true);

/// Hard ledge below the box.
Shade ledge(double y, Color c, [double spread = 0]) =>
    Shade(c, y: y, spread: spread);
Shade glow(double blur, Color c, [double spread = 0]) =>
    Shade(c, blur: blur, spread: spread);

class Corners {
  /// Top left, top right, bottom right, bottom left; [y] when the vertical radii differ. In pixels.
  const Corners(this.x, [this.y]) : share = false;

  /// The same, as shares of the box's size.
  const Corners.share(this.x, [this.y]) : share = true;
  Corners.all(double r) : this([r]);
  static const none = Corners([0]), circle = Corners.share([.5]);
  final List<double> x;
  final List<double>? y;
  final bool share;

  RRect on(Rect r) {
    double v(List<double> l, int i) => l.length == 1 ? l[0] : l[i];
    final w = share ? r.width : 1, h = share ? r.height : 1, b = y ?? x;
    Radius at(int i) => Radius.elliptical(v(x, i) * w, v(b, i) * h);
    return RRect.fromRectAndCorners(
      r,
      topLeft: at(0),
      topRight: at(1),
      bottomRight: at(2),
      bottomLeft: at(3),
    ).scaleRadii();
  }
}

RRect grow(RRect r, double d) {
  Radius g(Radius v) => v.x == 0 && v.y == 0
      ? v
      : Radius.elliptical(max(0, v.x + d), max(0, v.y + d));
  return RRect.fromRectAndCorners(
    r.outerRect.inflate(d),
    topLeft: g(r.tlRadius),
    topRight: g(r.trRadius),
    bottomRight: g(r.brRadius),
    bottomLeft: g(r.blRadius),
  );
}

enum StitchStyle { dashed, dotted }

/// Rope, bulbs and other broken borders.
class Stitch {
  const Stitch(this.width, this.color, this.style);
  final double width;
  final Color color;
  final StitchStyle style;
}

/* ---------- the surface ---------- */

/// A styled layer. Fills are listed top first.
class Surface {
  const Surface({
    this.fills = const [],
    this.corners = Corners.none,
    this.shades = const [],
    this.place,
    this.clip,
    this.stitch,
    this.silhouette = const [],
    this.turn = 0,
    this.scale = 1,
    this.opacity = 1,
    this.padding = 0,
    this.punch,
  });
  final List<Fill> fills;
  final Corners corners;
  final List<Shade> shades;

  /// Where the layer sits, given the host's box. The whole box by default.
  final Rect Function(Rect host)? place;
  final Path Function(Rect box)? clip;
  final Stitch? stitch;

  /// Shadows that follow the painted outline, applied in order.
  final List<Shade> silhouette;

  /// Degrees.
  final double turn;
  final double scale, opacity;

  /// The first fill stays inside a frame this share of the width.
  final double padding;

  /// Holes cut out of the layer.
  final Path Function(Rect box)? punch;

  double get reach =>
      shades.fold(0.0, (a, s) => s.inset ? a : max(a, s.reach)) +
      silhouette.fold(
        0.0,
        (a, s) => a + max(s.x.abs(), s.y.abs()) + s.blur * 2.4,
      );

  void paint(Canvas canvas, Rect host) {
    final box = place?.call(host) ?? host;
    if (box.width <= 0 || box.height <= 0) return;
    canvas.save();
    if (turn != 0 || scale != 1) {
      canvas
        ..translate(box.center.dx, box.center.dy)
        ..rotate(turn * pi / 180)
        ..scale(scale)
        ..translate(-box.center.dx, -box.center.dy);
    }
    final bounds = box.inflate(reach + 4);
    if (opacity < 1) {
      canvas.saveLayer(
        bounds,
        Paint()..color = Color.fromRGBO(0, 0, 0, opacity),
      );
    }
    paintSilhouette(canvas, bounds, silhouette, (c) => _body(c, box, bounds));
    if (opacity < 1) canvas.restore();
    canvas.restore();
  }

  void _body(Canvas canvas, Rect box, Rect bounds) {
    canvas.save();
    if (clip != null) canvas.clipPath(clip!(box));
    if (punch != null) {
      canvas.clipPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRect(bounds),
          punch!(box),
        ),
      );
    }
    final shape = corners.on(box),
        outer = [
          for (final s in shades)
            if (!s.inset) s,
        ],
        inner = [
          for (final s in shades)
            if (s.inset) s,
        ];
    if (outer.isNotEmpty) {
      canvas.save();
      // A see-through box must not show its own shadow.
      if (!fills.any(_covers)) {
        canvas.clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(bounds)
            ..addRRect(shape),
        );
      }
      for (final s in outer.reversed) {
        canvas.drawRRect(
          grow(shape, s.spread).shift(Offset(s.x, s.y)),
          _shadow(s),
        );
      }
      canvas.restore();
    }
    if (fills.isNotEmpty || inner.isNotEmpty) {
      canvas.save();
      canvas.clipRRect(shape);
      for (var i = fills.length - 1; i >= 0; i--) {
        if (i == 0 && padding > 0) {
          final frame = grow(shape, -padding * box.width);
          canvas.clipRRect(frame);
          paintFill(canvas, fills[i], frame.outerRect);
        } else {
          paintFill(canvas, fills[i], box);
        }
      }
      canvas.restore();
      if (inner.isNotEmpty) {
        final edge = stitch == null ? shape : grow(shape, -stitch!.width);
        canvas.save();
        canvas.clipRRect(edge);
        for (final s in inner.reversed) {
          canvas.drawPath(
            Path()
              ..fillType = PathFillType.evenOdd
              ..addRect(box.inflate(s.blur * 2 + s.x.abs() + s.y.abs() + 8))
              ..addRRect(grow(edge, -s.spread).shift(Offset(s.x, s.y))),
            _shadow(s),
          );
        }
        canvas.restore();
      }
    }
    if (stitch != null) _sew(canvas, shape, stitch!);
    canvas.restore();
  }

  static bool _covers(Fill f) =>
      f.tile == null &&
      switch (f) {
        Flat(:final color) => color.a == 1,
        Conic() => false,
        Ramp(:final colors) => colors.every((c) => c.a == 1),
        _ => false,
      };

  static Paint _shadow(Shade s) {
    final p = Paint()..color = s.color;
    if (s.blur > 0) {
      p.maskFilter = MaskFilter.blur(BlurStyle.normal, s.blur / 2);
    }
    return p;
  }

  static void _sew(Canvas canvas, RRect shape, Stitch s) {
    final w = s.width, path = Path()..addRRect(grow(shape, -w / 2));
    for (final m in path.computeMetrics()) {
      if (s.style == StitchStyle.dotted) {
        final n = (m.length / (w * 2)).round(),
            step = m.length / n,
            dot = Paint()..color = s.color;
        for (var i = 0; i < n; i++) {
          canvas.drawCircle(
            m.getTangentForOffset(i * step)!.position,
            w / 2,
            dot,
          );
        }
      } else {
        final thick = w >= 3,
            dash = w * (thick ? 2 : 3),
            gap = w * (thick ? 1 : 2),
            n = max(1, (m.length / (dash + gap)).round()),
            step = m.length / n;
        final line = Paint()
          ..color = s.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = w;
        for (var i = 0; i < n; i++) {
          canvas.drawPath(m.extractPath(i * step, i * step + dash), line);
        }
      }
    }
  }
}

/// Layers under and over an element's content.
class Look {
  const Look({
    this.under = const [],
    this.over = const [],
    this.silhouette = const [],
  });
  static const none = Look();
  final List<Surface> under, over;

  /// Shadows cast by all [under] layers together.
  final List<Shade> silhouette;

  double get reach {
    double most(List<Surface> l) => l.fold(0.0, (a, s) {
      final r =
          s.place?.call(const Rect.fromLTWH(0, 0, 200, 200)) ??
          const Rect.fromLTWH(0, 0, 200, 200);
      final out = [-r.left, -r.top, r.right - 200, r.bottom - 200].reduce(max);
      return max(a, s.reach + max(0, out) + (s.turn != 0 ? 8 : 0));
    });
    return max(most(under), most(over)) +
        silhouette.fold(
          0.0,
          (a, s) => a + max(s.x.abs(), s.y.abs()) + s.blur * 2.4,
        ) +
        4;
  }

  void paintUnder(Canvas canvas, Rect box) =>
      paintSilhouette(canvas, box.inflate(reach), silhouette, (c) {
        for (final s in under) {
          s.paint(c, box);
        }
      });

  void paintOver(Canvas canvas, Rect box) {
    for (final s in over) {
      s.paint(canvas, box);
    }
  }
}

/// Shadows that follow whatever [body] paints. Each one also shades the shadows before it.
void paintSilhouette(
  Canvas canvas,
  Rect bounds,
  List<Shade> shades,
  void Function(Canvas) body,
) {
  if (shades.isEmpty) return body(canvas);
  final s = shades.last, rest = shades.sublist(0, shades.length - 1);
  if (s.color.a > 0) {
    final p = Paint()..colorFilter = ColorFilter.mode(s.color, BlendMode.srcIn);
    if (s.blur > 0) {
      p.imageFilter = ui.ImageFilter.blur(
        sigmaX: s.blur,
        sigmaY: s.blur,
        tileMode: TileMode.decal,
      );
    }
    canvas
      ..save()
      ..translate(s.x, s.y)
      ..saveLayer(bounds.inflate(s.blur * 3), p);
    paintSilhouette(canvas, bounds, rest, body);
    canvas
      ..restore()
      ..restore();
  }
  paintSilhouette(canvas, bounds, rest, body);
}

/* ---------- painting fills ---------- */

void paintFill(Canvas canvas, Fill f, Rect box) {
  if (f is Flat) {
    canvas.drawRect(box.inflate(1), Paint()..color = f.color);
    return;
  }
  if (f is Picture) {
    final k = f.cover
        ? max(box.width / f.art.width, box.height / f.art.height)
        : min(box.width / f.art.width, box.height / f.art.height);
    paintArt(
      canvas,
      f.art,
      Rect.fromCenter(
        center: box.center,
        width: f.art.width * k,
        height: f.art.height * k,
      ),
    );
    return;
  }
  final cell = f.tile == null
      ? box.size
      : Size(
          f.tile!.width.isFinite ? f.tile!.width : box.width,
          f.tile!.height,
        );
  if (cell.width < .01 || cell.height < .01) return;
  if (f is Grain) {
    final image = f.texture.image;
    if (image == null) return;
    final m = affine(
      cell.width / image.width,
      0,
      0,
      cell.height / image.height,
      box.left + f.at.dx,
      box.top + f.at.dy,
    );
    canvas.drawRect(
      box.inflate(1),
      Paint()
        ..shader = ImageShader(
          image,
          TileMode.repeated,
          TileMode.repeated,
          m,
          filterQuality: FilterQuality.medium,
        ),
    );
    return;
  }
  final paint = Paint()..shader = shaderOf(f as Ramp, cell);
  if (f.tile == null) {
    canvas
      ..save()
      ..translate(box.left, box.top)
      ..drawRect((Offset.zero & cell).inflate(1), paint)
      ..restore();
    return;
  }
  var x0 = box.left + f.at.dx, y0 = box.top + f.at.dy;
  while (f.repeatX && x0 > box.left) {
    x0 -= cell.width;
  }
  while (f.repeatY && y0 > box.top) {
    y0 -= cell.height;
  }
  final x1 = f.repeatX ? box.right : x0 + .5,
      y1 = f.repeatY ? box.bottom : y0 + .5;
  for (var y = y0; y < y1; y += cell.height) {
    for (var x = x0; x < x1; x += cell.width) {
      canvas
        ..save()
        ..translate(x, y)
        ..drawRect(Offset.zero & cell, paint)
        ..restore();
    }
  }
}

/// Stops as 0..1 of [length], with fades that keep their hue: colour and alpha blend together, as light does.
(List<double>, List<Color>) _ramp(Ramp r, double length) {
  final n = r.colors.length,
      at = [
        for (var i = 0; i < n; i++)
          r.stops == null
              ? (n == 1 ? 0.0 : i / (n - 1))
              : r.stops![i] / (r.px ? length : 1),
      ];
  for (var i = 1; i < n; i++) {
    at[i] = max(at[i], at[i - 1]);
  }
  final p = <double>[], c = <Color>[];
  for (var i = 0; i < n; i++) {
    final x = r.colors[i], y = i < n - 1 ? r.colors[i + 1] : null;
    if (x.a == 0) {
      if (i > 0) {
        p.add(at[i]);
        c.add(r.colors[i - 1].withValues(alpha: 0));
      }
      if (y != null) {
        p.add(at[i]);
        c.add(y.withValues(alpha: 0));
      }
      continue;
    }
    p.add(at[i]);
    c.add(x);
    if (y == null || y.a == 0 || (x.a - y.a).abs() < .02 || at[i + 1] <= at[i]) {
      continue;
    }
    for (var k = 1; k < 8; k++) {
      final t = k / 8, a = x.a * (1 - t) + y.a * t;
      double blend(double u, double v) => (u * x.a * (1 - t) + v * y.a * t) / a;
      p.add(at[i] + (at[i + 1] - at[i]) * t);
      c.add(
        Color.from(
          alpha: a,
          red: blend(x.r, y.r),
          green: blend(x.g, y.g),
          blue: blend(x.b, y.b),
        ),
      );
    }
  }
  return (p, c);
}

ui.Shader shaderOf(Ramp r, Size size) {
  final w = size.width, h = size.height;
  switch (r) {
    case Linear():
      final a = r.angle * pi / 180,
          dir = Offset(sin(a), -cos(a)),
          length = max(.001, (w * sin(a)).abs() + (h * cos(a)).abs()),
          start = Offset(w / 2, h / 2) - dir * (length / 2);
      final (p, c) = _ramp(r, length);
      final from = r.repeating ? p.first : min(0.0, p.first),
          to = r.repeating ? p.last : max(1.0, p.last);
      return ui.Gradient.linear(
        start + dir * (length * from),
        start + dir * (length * to),
        c,
        [for (final v in p) ((v - from) / (to - from)).clamp(0.0, 1.0)],
        r.repeating ? TileMode.repeated : TileMode.clamp,
      );
    case Radial():
      final o = Offset(w * r.x, h * r.y),
          dx = max(o.dx.abs(), (w - o.dx).abs()),
          dy = max(o.dy.abs(), (h - o.dy).abs());
      final size =
          r.radius ??
          (r.reach != null
              ? Size(r.reach!.width * w, r.reach!.height * h)
              : r.circle
              ? Size.square(sqrt(dx * dx + dy * dy))
              : Size(dx * sqrt2, dy * sqrt2));
      final rx = max(.001, size.width), k = max(.001, size.height) / rx;
      final (p, c) = _ramp(r, rx);
      final to = max(1.0, p.last);
      return ui.Gradient.radial(
        o,
        rx * to,
        c,
        [for (final v in p) (v / to).clamp(0.0, 1.0)],
        TileMode.clamp,
        affine(1, 0, 0, k, 0, o.dy * (1 - k)),
      );
    case Conic():
      final (p, c) = _ramp(r, 1);
      final span = r.stops!.last, stops = <double>[], colors = <Color>[];
      for (var turn = 0.0; turn < 360 - 1e-6; turn += span) {
        for (var i = 0; i < p.length; i++) {
          stops.add(min(1, (turn + p[i]) / 360));
          colors.add(c[i]);
        }
      }
      final o = Offset(w / 2, h / 2),
          a = (r.from - 90) * pi / 180,
          cs = cos(a),
          sn = sin(a);
      final m = Float64List.fromList([
        cs,
        sn,
        0,
        0,
        -sn,
        cs,
        0,
        0,
        0,
        0,
        1,
        0,
        o.dx - cs * o.dx + sn * o.dy,
        o.dy - sn * o.dx - cs * o.dy,
        0,
        1,
      ]);
      return ui.Gradient.sweep(o, colors, stops, TileMode.clamp, 0, 2 * pi, m);
    default:
      throw ArgumentError(r);
  }
}
