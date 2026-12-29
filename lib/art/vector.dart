import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

/// What a shape is, so animations and icon colours can address it.
enum Part {
  none,
  draw,
  pattern,
  late,
  pop,
  strike,
  blink,
  boat,
  bulbA,
  bulbB,
  ring0,
  ring1,
  ring2,
  iconBody,
  iconLine,
  iconCut,
  iconHole,
}

enum ArtFit { contain, cover, stretch }

enum _InkKind { solid, linear, radial }

/// A colour or gradient. Gradient coordinates are absolute, or 0..1 of the shape when [relative].
class Ink {
  const Ink(int color)
    : _kind = _InkKind.solid,
      colors = const [],
      stops = const [],
      argb = color,
      a = 0,
      b = 0,
      c = 0,
      d = 0,
      relative = false;
  const Ink.linear(
    this.a,
    this.b,
    this.c,
    this.d,
    this.colors,
    this.stops, {
    this.relative = false,
  }) : _kind = _InkKind.linear,
       argb = 0;
  const Ink.radial(
    this.a,
    this.b,
    this.c,
    this.colors,
    this.stops, {
    this.relative = false,
  }) : _kind = _InkKind.radial,
       argb = 0,
       d = 0;

  final _InkKind _kind;
  final int argb;
  final double a, b, c, d;
  final List<int> colors;
  final List<double> stops;
  final bool relative;

  Paint paint(Rect bounds, double opacity) {
    if (_kind == _InkKind.solid) {
      final color = Color(argb);
      return Paint()..color = color.withValues(alpha: color.a * opacity);
    }
    final m = relative
        ? affine(bounds.width, 0, 0, bounds.height, bounds.left, bounds.top)
        : null;
    final ramp = [for (final v in colors) Color(v)];
    return Paint()
      ..color = Color.fromRGBO(0, 0, 0, opacity)
      ..shader = _kind == _InkKind.linear
          ? Gradient.linear(
              Offset(a, b),
              Offset(c, d),
              ramp,
              stops,
              TileMode.clamp,
              m,
            )
          : Gradient.radial(Offset(a, b), c, ramp, stops, TileMode.clamp, m);
  }
}

sealed class ArtNode {
  const ArtNode({this.part = Part.none, this.matrix, this.opacity = 1});
  final Part part;

  /// 2D affine transform: a b c d e f.
  final List<double>? matrix;
  final double opacity;
}

class Group extends ArtNode {
  const Group(this.children, {super.part, super.matrix, super.opacity});
  final List<ArtNode> children;
}

class Shape extends ArtNode {
  const Shape(
    this.outline, {
    super.part,
    super.matrix,
    super.opacity,
    this.fill,
    this.stroke,
    this.width = 1,
    this.roundCap = false,
    this.roundJoin = false,
    this.dash,
    this.dashOffset = 0,
    this.unit = false,
    this.hairline = false,
  });

  /// Path commands: M L H V C S Q T A Z, lower case for relative.
  final String outline;
  final Ink? fill, stroke;
  final double width, dashOffset;
  final bool roundCap, roundJoin;
  final List<double>? dash;

  /// Dash lengths are fractions of the outline.
  final bool unit;

  /// The stroke keeps its width in screen pixels however the art is stretched.
  final bool hairline;
}

/// A drawing: its view box and shapes, back to front.
class Art {
  const Art(
    this.width,
    this.height,
    this.nodes, {
    this.x = 0,
    this.y = 0,
    this.fit = ArtFit.contain,
    this.alignX = .5,
    this.alignY = .5,
  });
  final double x, y, width, height, alignX, alignY;
  final ArtFit fit;
  final List<ArtNode> nodes;
  double get ratio => width / height;
}

/// How icon parts are inked. Icons carry no colours of their own.
class IconInk {
  const IconInk({
    required this.color,
    required this.edge,
    this.hole,
    this.bodyEdge,
    this.lineWidth = 3,
    this.outlined = true,
  });
  final Color color, edge;
  final Color? hole, bodyEdge;
  final double lineWidth;
  final bool outlined;

  IconInk copyWith({
    Color? color,
    Color? bodyEdge,
    double? lineWidth,
    bool? outlined,
  }) => IconInk(
    color: color ?? this.color,
    edge: edge,
    hole: hole,
    bodyEdge: bodyEdge ?? this.bodyEdge,
    lineWidth: lineWidth ?? this.lineWidth,
    outlined: outlined ?? this.outlined,
  );

  @override
  bool operator ==(Object other) =>
      other is IconInk &&
      other.color == color &&
      other.edge == edge &&
      other.hole == hole &&
      other.bodyEdge == bodyEdge &&
      other.lineWidth == lineWidth &&
      other.outlined == outlined;
  @override
  int get hashCode =>
      Object.hash(color, edge, hole, bodyEdge, lineWidth, outlined);
}

/// A change to one node for the current frame.
class Tweak {
  const Tweak({this.draw, this.opacity = 1, this.move});
  static const hidden = Tweak(opacity: 0);

  /// Visible part of the stroke, 0..1.
  final double? draw;
  final double opacity;

  /// Applied in the node's own coordinates, given its bounds.
  final void Function(Canvas canvas, Rect bounds)? move;
}

typedef Animator = Tweak? Function(ArtNode node);

Float64List affine(
  double a,
  double b,
  double c,
  double d,
  double e,
  double f,
) => Float64List.fromList([a, b, 0, 0, c, d, 0, 0, 0, 0, 1, 0, e, f, 0, 1]);

class _Geometry {
  _Geometry(this.path);
  final Path path;
  late final Rect bounds = path.getBounds();
  late final double length = path.computeMetrics().fold(
    0,
    (a, m) => a + m.length,
  );
  Path? dashed;
}

final _geometry = Expando<_Geometry>();
_Geometry _of(Shape s) => _geometry[s] ??= _Geometry(parseOutline(s.outline));

/// Outline of [s] in its own coordinates.
Path outlineOf(Shape s) => _of(s).path;

Rect boundsOf(ArtNode node) {
  switch (node) {
    case Shape():
      return _of(node).bounds;
    case Group(:final children):
      Rect? all;
      for (final c in children) {
        var b = boundsOf(c);
        final m = c.matrix;
        if (m != null) {
          b = (Path()..addRect(b))
              .transform(affine(m[0], m[1], m[2], m[3], m[4], m[5]))
              .getBounds();
        }
        all = all?.expandToInclude(b) ?? b;
      }
      return all ?? Rect.zero;
  }
}

/// Maps the view box onto [dst].
void fitArt(Canvas canvas, Art art, Rect dst) {
  var sx = dst.width / art.width, sy = dst.height / art.height;
  if (art.fit != ArtFit.stretch) {
    sx = sy = art.fit == ArtFit.cover ? max(sx, sy) : min(sx, sy);
  }
  canvas
    ..translate(
      dst.left + art.alignX * (dst.width - art.width * sx),
      dst.top + art.alignY * (dst.height - art.height * sy),
    )
    ..scale(sx, sy)
    ..translate(-art.x, -art.y);
}

void paintArt(
  Canvas canvas,
  Art art,
  Rect dst, {
  IconInk? icon,
  Animator? animate,
}) {
  canvas.save();
  fitArt(canvas, art, dst);
  for (final n in art.nodes) {
    _paint(canvas, n, icon, animate);
  }
  canvas.restore();
}

void _paint(Canvas canvas, ArtNode node, IconInk? icon, Animator? animate) {
  final tweak = animate?.call(node);
  if (tweak != null && tweak.opacity <= 0) return;
  final opacity = node.opacity * (tweak?.opacity ?? 1),
      m = node.matrix,
      moved = m != null || tweak?.move != null;
  if (moved) canvas.save();
  if (m != null) canvas.transform(affine(m[0], m[1], m[2], m[3], m[4], m[5]));
  if (tweak?.move != null) tweak!.move!(canvas, boundsOf(node));
  switch (node) {
    case Group(:final children):
      if (opacity < 1) {
        canvas.saveLayer(
          null,
          Paint()..color = Color.fromRGBO(0, 0, 0, opacity),
        );
      }
      for (final c in children) {
        _paint(canvas, c, icon, animate);
      }
      if (opacity < 1) canvas.restore();
    case Shape():
      icon != null && node.part.index >= Part.iconBody.index
          ? _paintIcon(canvas, node, icon)
          : _paintShape(canvas, node, opacity, tweak?.draw);
  }
  if (moved) canvas.restore();
}

void _paintIcon(Canvas canvas, Shape s, IconInk ink) {
  final path = _of(s).path;
  Paint line(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  switch (s.part) {
    case Part.iconBody:
      if (ink.outlined) {
        canvas.drawPath(path, line(ink.bodyEdge ?? ink.edge, 1.5));
      }
      canvas.drawPath(path, Paint()..color = ink.color);
    case Part.iconLine:
      canvas.drawPath(path, line(ink.color, ink.lineWidth));
    case Part.iconCut:
      canvas.drawPath(path, line(ink.edge, 2.2));
    default:
      canvas.drawPath(path, Paint()..color = ink.hole ?? ink.edge);
  }
}

void _paintShape(Canvas canvas, Shape s, double opacity, double? draw) {
  final g = _of(s),
      fill = s.fill,
      stroke = s.stroke,
      both = opacity < 1 && fill != null && stroke != null;
  if (both) {
    canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, opacity));
  }
  final alpha = both ? 1.0 : opacity;
  if (fill != null) canvas.drawPath(g.path, fill.paint(g.bounds, alpha));
  if (stroke != null) {
    var path = s.dash == null ? g.path : g.dashed ??= _dash(s, g);
    if (draw != null && draw < 1) {
      final part = Path();
      for (final m in path.computeMetrics()) {
        part.addPath(
          m.extractPath(0, min(m.length, max(0, draw) * g.length)),
          Offset.zero,
        );
      }
      path = part;
    }
    canvas.drawPath(
      path,
      stroke.paint(g.bounds, alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s.width
        ..strokeCap = s.roundCap ? StrokeCap.round : StrokeCap.butt
        ..strokeJoin = s.roundJoin ? StrokeJoin.round : StrokeJoin.miter,
    );
  }
  if (both) canvas.restore();
}

Path _dash(Shape s, _Geometry g) {
  final k = s.unit ? g.length : 1.0, spec = [for (final v in s.dash!) v * k];
  final dash = spec.length.isOdd ? [...spec, ...spec] : spec,
      total = dash.fold<double>(0, (a, b) => a + b),
      offset = s.dashOffset * k,
      out = Path();
  for (final m in g.path.computeMetrics()) {
    var i = 0, at = -(offset % total);
    while (at < m.length) {
      final end = at + dash[i % dash.length];
      if (i.isEven && end >= 0) {
        if (end == at) {
          // A zero-length dash still shows as a dot under round caps.
          final p = m.getTangentForOffset(max(0, at))!.position;
          out
            ..moveTo(p.dx, p.dy)
            ..lineTo(p.dx + .01, p.dy);
        } else {
          out.addPath(
            m.extractPath(max(0, at), min(m.length, end)),
            Offset.zero,
          );
        }
      }
      at = end;
      i++;
    }
  }
  return out;
}

final _number = RegExp(r'[-+]?(?:\d+\.?\d*|\.\d+)(?:e[-+]?\d+)?');

Path parseOutline(String d) {
  final p = Path();
  var x = 0.0,
      y = 0.0,
      sx = 0.0,
      sy = 0.0,
      cx = 0.0,
      cy = 0.0,
      i = 0,
      cmd = '',
      last = '';
  void skip() {
    while (i < d.length && (d[i] == ' ' || d[i] == ',')) {
      i++;
    }
  }

  double next() {
    skip();
    final m = _number.matchAsPrefix(d, i)!;
    i = m.end;
    return double.parse(m[0]!);
  }

  // Arc flags may be written without a separator.
  bool flag() {
    skip();
    return d[i++] == '1';
  }

  while (true) {
    skip();
    if (i >= d.length) return p;
    final code = d.codeUnitAt(i) | 0x20;
    if (code >= 0x61 && code <= 0x7a) {
      cmd = d[i++];
    } else if (cmd == 'M') {
      cmd = 'L';
    } else if (cmd == 'm') {
      cmd = 'l';
    }
    final up = cmd.toUpperCase(),
        ox = cmd == up ? 0.0 : x,
        oy = cmd == up ? 0.0 : y;
    switch (up) {
      case 'M':
        sx = x = ox + next();
        sy = y = oy + next();
        p.moveTo(x, y);
      case 'L':
        x = ox + next();
        y = oy + next();
        p.lineTo(x, y);
      case 'H':
        x = ox + next();
        p.lineTo(x, y);
      case 'V':
        y = oy + next();
        p.lineTo(x, y);
      case 'C' || 'S':
        final smooth = last == 'C' || last == 'S';
        final ax = up == 'C' ? ox + next() : (smooth ? 2 * x - cx : x),
            ay = up == 'C' ? oy + next() : (smooth ? 2 * y - cy : y);
        cx = ox + next();
        cy = oy + next();
        x = ox + next();
        y = oy + next();
        p.cubicTo(ax, ay, cx, cy, x, y);
      case 'Q' || 'T':
        final smooth = last == 'Q' || last == 'T';
        cx = up == 'Q' ? ox + next() : (smooth ? 2 * x - cx : x);
        cy = up == 'Q' ? oy + next() : (smooth ? 2 * y - cy : y);
        x = ox + next();
        y = oy + next();
        p.quadraticBezierTo(cx, cy, x, y);
      case 'A':
        final rx = next(),
            ry = next(),
            turn = next(),
            large = flag(),
            sweep = flag();
        x = ox + next();
        y = oy + next();
        p.arcToPoint(
          Offset(x, y),
          radius: Radius.elliptical(rx, ry),
          rotation: turn,
          largeArc: large,
          clockwise: sweep,
        );
      case 'Z':
        p.close();
        x = sx;
        y = sy;
      default:
        throw FormatException('Unknown path command $cmd', d, i);
    }
    last = up;
  }
}
