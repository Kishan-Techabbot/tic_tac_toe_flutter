import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../art/vector.dart';
import '../../art/worlds/art.dart';
import '../../model/world.dart';
import '../../theme/raster.dart';
import '../../theme/surface.dart';

/// Progress of an endless back-and-forth ease.
double _alt(double t, double dur, {double delay = 0, bool reverse = false}) {
  final p = max(0.0, (t - delay) / dur),
      k = p.floor(),
      f = (k.isOdd != reverse) ? 1 - (p - k) : p - k;
  return Curves.easeInOut.transform(f.clamp(0, 1));
}

double _mix(double a, double b, double t) => a + (b - a) * t;
double _rad(double degrees) => degrees * pi / 180;

typedef _Draw = void Function(Canvas c);

/// One world's background at one size. Every layer is painted once; animation only moves the pictures.
class Scene {
  Scene(this.id, this.size, this.scale) {
    switch (id) {
      case WorldId.jungle:
        _jungle();
      case WorldId.desert:
        _desert();
      case WorldId.beach:
        _beach();
      case WorldId.emoji:
        _emoji();
      case WorldId.santa:
        _santa();
      case WorldId.devil:
        _devil();
    }
    _flush();
  }
  final WorldId id;
  final Size size;
  final double scale;

  /// Width, height, shorter and longer side.
  late final double w = size.width,
      h = size.height,
      m = size.shortestSide,
      _long = size.longestSide;
  late final Rect full = Offset.zero & size;
  late final List<Art> _art = artOf(id).scene;
  final _images = <ui.Image>[];
  final _steps = <void Function(Canvas c, double t)>[];
  final _pending = <_Draw>[];

  void dispose() {
    for (final i in _images) {
      i.dispose();
    }
  }

  void paint(Canvas c, double t) {
    c.save();
    c.clipRect(full);
    for (final s in _steps) {
      s(c, t);
    }
    c.restore();
  }

  /* ---------- layers ---------- */

  /// Neighbouring layers that never move share one picture.
  void _still(_Draw draw) => _pending.add(draw);
  void _flush() {
    if (_pending.isEmpty) return;
    final parts = [..._pending],
        layer = _record(full, (c) {
          for (final p in parts) {
            p(c);
          }
        });
    _pending.clear();
    _steps.add((c, _) => layer(c, 1));
  }

  void Function(Canvas c, double opacity) _record(
    Rect box,
    _Draw draw, [
    double? at,
  ]) {
    final k = at ?? scale, image = RasterCache.record(box, k, draw);
    _images.add(image);
    return (c, opacity) => RasterCache.drawAt(
      c,
      image,
      box.topLeft,
      k,
      Paint()..color = Color.fromRGBO(0, 0, 0, opacity),
    );
  }

  /// A layer that moves around [pivot]. [box] is what the picture covers. Soft layers are kept at lower detail.
  void _moving(
    Rect box,
    _Draw draw,
    void Function(Canvas c, double t) pose, {
    Offset pivot = Offset.zero,
    double Function(double t)? opacity,
    bool soft = false,
  }) {
    _flush();
    final layer = _record(box, draw, soft ? min(scale, 1) : null);
    _steps.add((c, t) {
      c.save();
      c.translate(pivot.dx, pivot.dy);
      pose(c, t);
      c.translate(-pivot.dx, -pivot.dy);
      layer(c, opacity?.call(t) ?? 1);
      c.restore();
    });
  }

  /// What drawing [i] covers when fitted into [r].
  Rect _cover(int i, Rect r, [double margin = 4]) {
    final a = _art[i], b = boundsOf(Group(a.nodes));
    var sx = r.width / a.width, sy = r.height / a.height;
    if (a.fit != ArtFit.stretch) {
      sx = sy = a.fit == ArtFit.cover ? max(sx, sy) : min(sx, sy);
    }
    final x = r.left + a.alignX * (r.width - a.width * sx) - a.x * sx,
        y = r.top + a.alignY * (r.height - a.height * sy) - a.y * sy;
    return Rect.fromLTRB(
      x + b.left * sx,
      y + b.top * sy,
      x + b.right * sx,
      y + b.bottom * sy,
    ).inflate(margin + 8 * max(sx, sy));
  }

  void _drawing(int i, [Rect? r, List<Shade> shades = const []]) => _still(
    (c) => paintSilhouette(
      c,
      full.inflate(20),
      shades,
      (c) => paintArt(c, _art[i], r ?? full),
    ),
  );
  void _fill(List<Fill> fills, [Rect? r]) =>
      _still((c) => Surface(fills: fills).paint(c, r ?? full));

  static Paint _maskPaint(Ramp mask, Size size) => Paint()
    ..shader = shaderOf(mask, size)
    ..blendMode = BlendMode.dstIn;
  static _Draw _masked(
    Rect r,
    Ramp fill,
    Ramp mask, {
    Corners corners = Corners.none,
  }) => (c) {
    c.saveLayer(r, Paint());
    Surface(fills: [fill], corners: corners).paint(c, r);
    c.translate(r.left, r.top);
    c.drawRect((Offset.zero & r.size).inflate(1), _maskPaint(mask, r.size));
    c.restore();
  };

  /* ---------- shared motions ---------- */

  void _hang(int i, Rect r, double dur, double delay) => _moving(
    _cover(i, r),
    (c) => paintArt(c, _art[i], r),
    (c, t) => c.rotate(_rad(_mix(-2.5, 2.5, _alt(t, dur, delay: delay)))),
    pivot: r.topCenter,
  );

  /// A bunch of leaves in a screen corner, swaying around it.
  void _corner(
    int i,
    double dur,
    double delay, {
    bool right = false,
    bool bottom = false,
  }) {
    final s = (.46 * m).clamp(90.0, 480.0),
        dx = (bottom ? -.1 : -.07) * m,
        dy = -.05 * m;
    final r = Rect.fromLTWH(
      right ? w - dx - s : dx,
      bottom ? h - dy - s : dy,
      s,
      s,
    );
    void draw(Canvas c) {
      if (right) {
        c.translate(2 * r.center.dx, 0);
        c.scale(-1, 1);
      }
      paintArt(c, _art[i], r);
    }

    _moving(
      r.inflate(s * .35),
      draw,
      (c, t) => c.rotate(
        (right ? -1 : 1) * _rad(_mix(-2, 2.6, _alt(t, dur, delay: delay))),
      ),
      pivot: Offset(right ? r.right : r.left, bottom ? r.bottom : r.top),
    );
  }

  void _swell(int i, double dur, bool reverse) => _moving(
    _cover(i, full).intersect(full.inflate(w * .06)),
    (c) => paintArt(c, _art[i], full),
    (c, t) {
      final k = _alt(t, dur, reverse: reverse);
      c.translate(w * _mix(-.05, .05, k), h * .006 * k);
    },
  );

  static List<Color> _colors(List<int> l) => [for (final v in l) rgba(v)];
  void _sky(List<int> colors, List<double> stops) =>
      _fill([Linear(_colors(colors), stops: stops)]);
  void _vignette(List<int> colors, List<double> stops) =>
      _fill([Linear(_colors(colors), stops: stops)]);
  void _disc(Rect r, Fill fill, Shade halo) => _still(
    (c) => Surface(
      corners: Corners.circle,
      fills: [fill],
      shades: [halo],
    ).paint(c, r),
  );

  /* ---------- worlds ---------- */

  void _jungle() {
    _sky(
      [0xcfe88aff, 0x9ed076ff, 0x5da65aff, 0x1d5a30ff, 0x0a2812ff],
      [0, .22, .46, .7, 1],
    );
    _drawing(0);
    final rays = Rect.fromLTRB(-.1 * w, -.2 * h, 1.1 * w, 1.2 * h);
    _moving(
      rays,
      _masked(
        rays,
        Linear(
          _colors([
            0xfff7c800,
            0xfff7c800,
            0xfff7c855,
            0xfff7c855,
            0xfff7c800,
            0xfff7c800,
          ]),
          stops: const [0, .05, .07, .09, .12, .17],
          angle: 112,
          repeating: true,
        ),
        Linear(_colors([0x000000ff, 0x00000000]), stops: const [.05, .62]),
      ),
      (c, t) => c.translate(rays.width * .03 * _alt(t, 9), 0),
      opacity: (t) => _mix(.5, .85, _alt(t, 9)),
      soft: true,
    );
    _drawing(1);
    _moving(
      full,
      (c) => Surface(
        fills: [
          Radial(
            _colors([0xd8ffd044, 0xd8ffd000]),
            circle: false,
            reach: const Size(.6, .12),
            x: .3,
            y: .72,
          ),
          Radial(
            _colors([0xc8ffd033, 0xc8ffd000]),
            circle: false,
            reach: const Size(.7, .1),
            x: .75,
            y: .8,
          ),
        ],
      ).paint(c, full),
      (c, t) => c.translate(w * _mix(-.04, .04, _alt(t, 16)), 0),
      soft: true,
    );
    final vine = .44 * h * .35;
    _hang(2, Rect.fromLTWH(.15 * w, 0, vine, .44 * h), 6, 0);
    _hang(3, Rect.fromLTWH(w - .13 * w - vine, 0, vine, .44 * h), 7, -2);
    _vignette(
      [0x06210ecc, 0x06210e33, 0x06210e22, 0x051a0bb8],
      [0, .22, .45, 1],
    );
    _corner(4, 7, 0);
    _corner(5, 8, -3, right: true);
    _corner(6, 6.5, -2, bottom: true);
    _corner(7, 7.5, -4, right: true, bottom: true);
  }

  void _desert() {
    _sky(
      [0x1d6f9cff, 0x6fb0b4ff, 0xffd490ff, 0xff9f5aff, 0xeeb066ff],
      [0, .2, .42, .64, .8],
    );
    _disc(
      Rect.fromLTWH(w / 2 - .29 * m, .27 * h, .58 * m, .58 * m),
      Radial(
        _colors([0xfffbe0ff, 0xffe48aff, 0xffc44dff]),
        stops: const [.3, .68, 1],
      ),
      glow(.16 * m, rgba(0xffe9a899), .07 * m),
    );
    _drawing(0);
    final caravan = Rect.fromLTWH(
      0,
      .655 * h,
      .58 * m,
      .58 * m / _art[1].ratio,
    );
    _moving(
      caravan.inflate(4),
      (c) => paintArt(c, _art[1], caravan),
      (c, t) => c.translate(_mix(-.62 * m, 1.04 * w, (t + 14) / 46 % 1), 0),
    );
    _drawing(2);
    // A tumbleweed hops across, then the plain stays empty for a while.
    final weed = Rect.fromLTWH(0, .95 * h - .11 * m, .11 * m, .11 * m);
    _moving(weed.inflate(6), (c) => paintArt(c, _art[3], weed), (c, t) {
      final k = t / 1.7 % 1;
      c.translate(
        _mix(-.14 * m, 1.12 * w, min(1, (t + 3) / 13 % 1 / .6)),
        -.34 * weed.height * (1 - (2 * k - 1).abs()),
      );
      c.rotate(k * 2 * pi);
    }, pivot: weed.center);
    _drawing(4, Rect.fromLTWH(0, 0, w, .085 * h), [
      Shade(rgba(0x5a2a1066), y: .008 * m, blur: .01 * m),
    ]);
    final lamp = .44 * h * .35;
    _hang(5, Rect.fromLTWH(.15 * w, 0, lamp, .44 * h), 6, 0);
    _hang(6, Rect.fromLTWH(w - .13 * w - lamp, 0, lamp, .44 * h), 7, -2);
    _vignette(
      [0x0d3f5e66, 0x0d3f5e00, 0x7a351400, 0x7a351466],
      [0, .24, .72, 1],
    );
  }

  void _beach() {
    _sky(
      [0x2aa3e0ff, 0x6fcdf0ff, 0xc4effaff, 0xfff3cfff, 0xf8dfa4ff],
      [0, .26, .48, .57, .8],
    );
    final sun = Rect.fromLTWH(w - .16 * w - .26 * m, .09 * h, .26 * m, .26 * m),
        beams = sun.inflate(.55 * sun.width);
    _disc(
      sun,
      Radial(
        _colors([0xfffbe0ff, 0xffe27aff, 0xffd04aff]),
        stops: const [.3, .7, 1],
      ),
      glow(.12 * m, rgba(0xfff3b0aa), .04 * m),
    );
    _moving(
      beams,
      _masked(
        beams,
        Conic(
          _colors([0xfff6c066, 0xfff6c066, 0xfff6c000, 0xfff6c000]),
          degrees: const [0, 8, 8, 20],
        ),
        Radial(
          _colors([0x00000000, 0x000000ff, 0x00000000]),
          stops: const [.5, .52, 1],
          reach: const Size(.5, .5),
        ),
        corners: Corners.circle,
      ),
      (c, t) => c.rotate(t / 60 * 2 * pi),
      pivot: sun.center,
    );
    for (final (i, left, top, side, dur, delay, reverse, opacity) in [
      (0, .08 * w, .13, .34, 26.0, 0.0, false, 1.0),
      (1, .96 * w - .26 * m, .25, .26, 32.0, -9.0, true, .85),
      (2, .34 * w, .37, .2, 22.0, -5.0, false, .75),
    ]) {
      final r = Rect.fromLTWH(
        left,
        top * h,
        side * m,
        side * m / _art[i].ratio,
      );
      _moving(
        _cover(i, r),
        (c) => paintArt(c, _art[i], r),
        (c, t) => c.translate(
          r.width *
              _mix(-.14, .32, _alt(t, dur, delay: delay, reverse: reverse)),
          0,
        ),
        opacity: (_) => opacity,
      );
    }
    // The boat rocks on its keel; the island behind it stays put.
    final isle = _art[3];
    Art only(bool boat) => Art(
      isle.width,
      isle.height,
      [
        for (final n in isle.nodes)
          if ((n.part == Part.boat) == boat) n,
      ],
      x: isle.x,
      y: isle.y,
      fit: isle.fit,
      alignX: isle.alignX,
      alignY: isle.alignY,
    );
    final land = only(false), boat = only(true);
    _still((c) => paintArt(c, land, full));
    _flush();
    _steps.add((c, t) {
      final k = _alt(t, 4);
      paintArt(
        c,
        boat,
        full,
        animate: (n) => n.part != Part.boat
            ? null
            : Tweak(
                move: (c, b) {
                  c.translate(b.center.dx, b.bottom + 5 * k);
                  c.rotate(_rad(_mix(-4, 5, k)));
                  c.translate(-b.center.dx, -b.bottom);
                },
              ),
      );
    });
    _swell(4, 7, false);
    _swell(5, 5.5, true);
    _swell(6, 4.6, false);
    _moving(
      _cover(7, full).intersect(full.inflate(.03 * h)),
      (c) => paintArt(c, _art[7], full),
      (c, t) => c.translate(0, h * _mix(.012, -.014, _alt(t, 5))),
    );
    _drawing(8);
    _vignette([0x0f6fae66, 0x0f6fae00], [0, .16]);
    _corner(9, 7, 0);
    _corner(10, 8, -3, right: true);
  }

  void _emoji() {
    _fill([
      Radial(
        _colors([0x8a2748ff, 0x8a274800]),
        circle: false,
        reach: const Size(.7, .4),
        y: .38,
      ),
      Linear(
        _colors([0x3a0a20ff, 0x4a1028ff, 0x1c040dff]),
        stops: const [0, .55, 1],
      ),
    ]);
    // The projection screen: countdown rings and a sweeping hand, all behind a haze.
    final sw = min(.86 * w, .74 * h),
        screen = Rect.fromLTWH((w - sw) / 2, .14 * h, sw, .48 * h),
        shape = Corners.all(.02 * m);
    _flush();
    final cloth = _record(
      screen.inflate(.24 * m),
      (c) => Surface(
        corners: shape,
        fills: [
          Radial(
            _colors([0xb06a6aff, 0x6e2f4cff]),
            stops: const [0, .75],
            circle: false,
          ),
        ],
        shades: [
          ring(.008 * m, rgba(0x1c040dff)),
          glow(.14 * m, rgba(0xff9a7a55)),
        ],
      ).paint(c, screen),
    );
    final dial = Rect.fromCenter(
          center: screen.center,
          width: .4 * h,
          height: .4 * h,
        ),
        reach = screen.inflate(4);
    final rings = _record(reach, (c) => paintArt(c, _art[0], dial));
    final hand = Paint()
      ..shader = shaderOf(
        Conic(
          _colors([0xfff1c42e, 0xfff1c400, 0xfff1c400]),
          degrees: const [0, 90, 360],
        ),
        Size.square(1.2 * _long),
      );
    _steps.add((c, t) {
      c.saveLayer(
        screen.inflate(.24 * m),
        Paint()..color = const Color.fromRGBO(0, 0, 0, .7),
      );
      cloth(c, 1);
      c.clipRRect(shape.on(screen));
      rings(c, .35);
      c.translate(screen.center.dx, screen.center.dy);
      c.rotate(t / 6 * 2 * pi);
      c.translate(-.6 * _long, -.6 * _long);
      c.drawRect(Offset.zero & Size.square(1.2 * _long), hand);
      c.restore();
    });
    for (final (left, dur, delay, reverse) in const [
      (true, 9.0, 0.0, false),
      (false, 11.0, -4.0, true),
    ]) {
      final r = Rect.fromLTWH(
        left ? 0 : w - .46 * m,
        h * -.14,
        .46 * m,
        1.18 * h,
      );
      _moving(
        r,
        (c) => Surface(
          clip: (b) => Path()
            ..addPolygon([
              Offset(b.left + .46 * b.width, b.bottom),
              Offset(b.left + .54 * b.width, b.bottom),
              b.topRight,
              b.topLeft,
            ], true),
          fills: [
            Linear(
              _colors([0xfff3c066, 0xfff3c000]),
              stops: const [0, .88],
              angle: 0,
            ),
          ],
        ).paint(c, r),
        (c, t) => c.rotate(
          _rad(_mix(-9, 17, _alt(t, dur, delay: delay, reverse: reverse))),
        ),
        pivot: r.bottomCenter,
      );
    }
    _drawing(1);
    for (final left in const [true, false]) {
      final r = Rect.fromLTWH(left ? 0 : .87 * w, 0, .13 * w, h);
      _moving(
        r.inflate(.09 * m),
        (c) => Surface(
          corners: Corners.share(
            left ? const [0, 0, .6, 0] : const [0, 0, 0, .6],
            left ? const [0, 0, .12, 0] : const [0, 0, 0, .12],
          ),
          fills: [
            Linear(_colors([0x1c040d00, 0x1c040dcc]), stops: const [.6, 1]),
            Linear(
              _colors([0x6e0a1eff, 0xc21c36ff, 0x8e1026ff, 0x5a0818ff]),
              stops: [0, .016 * m, .032 * m, .04 * m],
              px: true,
              angle: 90,
              repeating: true,
            ),
          ],
          shades: [glow(.05 * m, rgba(0x000000aa))],
        ).paint(c, r),
        (c, t) => c.scale(_mix(1, 1.12, _alt(t, 7)), 1),
        pivot: left ? r.topLeft : r.topRight,
      );
    }
    _drawing(2, Rect.fromLTWH(0, 0, w, .125 * h), [
      Shade(rgba(0x00000088), y: .008 * m, blur: .01 * m),
    ]);
    for (final (i, left, top, dur, delay) in [
      (3, .04 * w, .24, 6.0, 0.0),
      (4, .96 * w - .15 * m, .37, 7.0, -3.0),
    ]) {
      final r = Rect.fromLTWH(left, top * h, .15 * m, .15 * m);
      _moving(
        r.inflate(8),
        (c) => paintArt(c, _art[i], r),
        (c, t) {
          final k = _alt(t, dur, delay: delay);
          c.translate(0, r.height * _mix(-.1, .14, k));
          c.rotate(_rad(_mix(-12, 14, k)));
        },
        pivot: r.center,
        opacity: (_) => .55,
      );
    }
    _fill([
      Radial(
        _colors([0x14020a00, 0x14020ab3]),
        stops: const [.45, 1],
        circle: false,
        reach: const Size(1.2, .85),
        y: .42,
      ),
    ]);
  }

  void _santa() {
    _sky([0x0a1c40ff, 0x17407aff, 0x4f86bdff, 0xb9d9efff], [0, .34, .58, .74]);
    _drawing(0);
    final moon = Rect.fromLTWH(w / 2 - .26 * m, .17 * h, .52 * m, .52 * m);
    Radial crater(int color, double share, double x, double y) => Radial(
      _colors([color, color, color & 0xffffff00]),
      stops: [0, share, share + .01],
      x: x,
      y: y,
    );
    _still(
      (c) => Surface(
        corners: Corners.circle,
        fills: [
          crater(0xf0e2b4ff, .07, .32, .36),
          crater(0xf0e2b4ff, .1, .66, .62),
          crater(0xf3e8c2ff, .05, .6, .26),
          Flat(rgba(0xfff8dfff)),
        ],
        shades: [glow(.14 * m, rgba(0xfff3c066), .04 * m)],
      ).paint(c, moon),
    );
    // The sleigh crosses the moon, climbing slightly.
    final sleigh = Rect.fromLTWH(0, .24 * h, .62 * m, .62 * m / _art[1].ratio);
    _moving(_cover(1, sleigh), (c) => paintArt(c, _art[1], sleigh), (c, t) {
      final k = t / 17 % 1;
      c.translate(w * _mix(-.7, 1.1, k), h * _mix(.09, -.09, k));
      c.rotate(_rad(-7));
    }, pivot: sleigh.center);
    _drawing(2);
    _drawing(3);
    // Fairy lights: the wire, then two sets of bulbs that dim in turn.
    final wire = _art[4], strip = Rect.fromLTWH(0, 0, w, .12 * h);
    Art pick(bool Function(Part) test) => Art(
      wire.width,
      wire.height,
      [
        for (final n in wire.nodes)
          if (test(n.part)) n,
      ],
      x: wire.x,
      y: wire.y,
      fit: wire.fit,
      alignX: wire.alignX,
      alignY: wire.alignY,
    );
    final line = pick((p) => p != Part.bulbA && p != Part.bulbB);
    _still((c) => paintArt(c, line, strip));
    for (final (part, delay) in const [(Part.bulbA, 0.0), (Part.bulbB, .9)]) {
      final bulbs = pick((p) => p == part);
      _moving(
        Rect.fromLTRB(0, 0, w, .12 * h + 20),
        (c) => paintArt(c, bulbs, strip),
        (_, _) {},
        opacity: (t) =>
            1 - .55 * (((t + delay) / 1.8 % 1 - .45) / .1).clamp(0, 1),
      );
    }
    _vignette(
      [0x06142c99, 0x06142c00, 0x0b214500, 0x0b214566],
      [0, .26, .7, 1],
    );
    _corner(5, 7, 0);
    _corner(6, 8, -3, right: true);
  }

  void _devil() {
    _sky(
      [0x1c0408ff, 0x5c0a12ff, 0xb8241aff, 0xff8a2eff, 0xe8401cff],
      [0, .26, .5, .7, 1],
    );
    final sun = Rect.fromLTWH(w / 2 - .37 * m, .2 * h, .74 * m, .74 * m);
    _still(
      (c) => Surface(
        corners: Corners.circle,
        opacity: .85,
        fills: [
          Radial(
            _colors([0xffd75eff, 0xff9a2eff, 0xff6a1fff]),
            stops: const [0, .6, 1],
          ),
        ],
        shades: [glow(.2 * m, rgba(0xff6a1f99), .06 * m)],
      ).paint(c, sun),
    );
    _drawing(0);
    final lake = Rect.fromLTWH(0, .7 * h, w, .3 * h);
    _moving(
      lake,
      (c) => Surface(
        fills: [
          Linear(
            _colors([0xffd75eff, 0xff7a1fff, 0xc4201cff]),
            stops: const [0, .2, 1],
          ),
        ],
      ).paint(c, lake),
      (_, _) {},
      opacity: (t) => _mix(1, .6, _alt(t, 3)),
      soft: true,
    );
    _swell(1, 7, false);
    _swell(2, 5.5, true);
    _swell(3, 4.6, false);
    _drawing(4);
    _drawing(5);
    _drawing(6, Rect.fromLTWH(0, 0, w, .12 * h));
    final chain = .44 * h * .35;
    _hang(7, Rect.fromLTWH(.15 * w, 0, chain, .44 * h), 6, 0);
    _hang(8, Rect.fromLTWH(w - .13 * w - chain, 0, chain, .44 * h), 7, -2);
    _vignette([0x120306b3, 0x12030622, 0x12030622, 0x120306cc], [0, .3, .6, 1]);
  }
}
