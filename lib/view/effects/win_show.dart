import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../art/vector.dart';
import '../../art/worlds/art.dart';
import '../../model/world.dart';
import '../../theme/raster.dart';
import 'anim.dart';

/// The moving props behind the result card when somebody wins, one show per world.
/// Every show ends by itself. Particles come from [Effects.celebrate].
class WinShow extends StatefulWidget {
  const WinShow(this.world, {super.key, required this.ending});
  final WorldId world;

  /// Set when the result card closes: the show fades out with it.
  final bool ending;
  @override
  State<WinShow> createState() => _WinShowState();
}

class _WinShowState extends State<WinShow> with SingleTickerProviderStateMixin {
  static const _length = 5600;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: ms(_length),
  )..forward();
  _Stage? _stage;

  @override
  void dispose() {
    _c.dispose();
    _stage?.dispose();
    super.dispose();
  }

  _Stage _get(Size size, double dpr) {
    final s = _stage;
    if (s != null && s.size == size) return s;
    s?.dispose();
    return _stage = _Stage(widget.world, size, dpr);
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedOpacity(
      opacity: widget.ending ? 0 : 1,
      duration: ms(200),
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _ShowPainter(
            _c,
            _get,
            min(MediaQuery.devicePixelRatioOf(context), 2),
          ),
        ),
      ),
    ),
  );
}

class _ShowPainter extends CustomPainter {
  _ShowPainter(this.time, this.stage, this.dpr) : super(repaint: time);
  final Animation<double> time;
  final _Stage Function(Size, double) stage;
  final double dpr;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || time.isCompleted) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    stage(size, dpr).paint(canvas, time.value * _WinShowState._length);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShowPainter old) => false;
}

/// One keyframe animation. It holds its first frame before [delay] and its last frame at the end.
class _Move {
  const _Move(
    this.frames,
    this.time, {
    this.delay = 0,
    this.curve = Curves.linear,
    this.count = 1,
    this.alternate = false,
    this.origin = Alignment.center,
  });
  final Frames frames;
  final double time, delay;
  final Curve curve;
  final int count;
  final bool alternate;
  final Alignment origin;

  void apply(Canvas c, double now, Rect r) {
    final p = ((now - delay) / time).clamp(0.0, count.toDouble()),
        turn = p == count ? count - 1 : p.floor(),
        k = p - turn;
    final pose = frames.at(alternate && turn.isOdd ? 1 - k : k, curve),
        o = origin.withinRect(r);
    c.translate(
      o.dx + pose.dx + pose.fx * r.width,
      o.dy + pose.dy + pose.fy * r.height,
    );
    c.rotate(pose.rot * pi / 180);
    c.skew(tan(pose.skew * pi / 180), 0);
    c.scale(pose.sx, pose.sy);
    c.translate(-o.dx, -o.dy);
  }
}

typedef _Prop = void Function(Canvas c, double now);

class _Stage {
  _Stage(this.world, this.size, this.dpr) {
    switch (world) {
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
  }
  final WorldId world;
  final Size size;
  final double dpr;
  final List<_Prop> _props = [];
  final List<ui.Image> _images = [];
  late final double w = size.width, h = size.height, m = size.shortestSide;
  late final List<Art> _art = artOf(world).show;

  void dispose() {
    for (final i in _images) {
      i.dispose();
    }
  }

  void paint(Canvas c, double now) {
    for (final p in _props) {
      p(c, now);
    }
  }

  /// Draws prop [i] once, then only moves the picture: [path] across the screen, [own] for its flap, spin or wobble.
  void _prop(int i, Rect r, _Move path, [_Move? own, bool flip = false]) {
    const pad = 6.0;
    final box = r.inflate(pad),
        img = RasterCache.record(box, dpr, (c) => paintArt(c, _art[i], r));
    _images.add(img);
    final src = Rect.fromLTWH(
          0,
          0,
          img.width.toDouble(),
          img.height.toDouble(),
        ),
        dst = Rect.fromLTWH(
          box.left,
          box.top,
          img.width / dpr,
          img.height / dpr,
        );
    final paint = Paint()..filterQuality = FilterQuality.medium;
    _props.add((c, now) {
      if (now < path.delay || now > path.delay + path.time * path.count) {
        return; // parked outside the screen
      }
      c.save();
      path.apply(c, now, r);
      own?.apply(c, now, r);
      if (flip) {
        c.translate(2 * r.center.dx, 0);
        c.scale(-1, 1);
      }
      c.drawImageRect(img, src, dst, paint);
      c.restore();
    });
  }

  /// Butterflies rise through the falling leaves.
  void _jungle() {
    const lanes = [
      (-.46, -.32, 0.0),
      (.3, .16, 150.0),
      (-.2, -.4, 400.0),
      (.14, .34, 550.0),
      (-.4, -.18, 850.0),
      (.36, .2, 1000.0),
      (-.08, .08, 1250.0),
      (.24, .4, 1400.0),
    ];
    for (final (i, (a, b, delay)) in lanes.indexed) {
      final bw = (i.isOdd ? .1 : .14) * m, bh = bw * .8, x0 = a * w, x1 = b * w;
      _prop(
        i,
        Rect.fromLTWH(w / 2, h + .14 * m - bh, bw, bh),
        _Move(
          Frames([
            (0, Pose(dx: x0, rot: -12)),
            (.3, Pose(dx: x1, dy: -.38 * h, rot: 14)),
            (.6, Pose(dx: x0, dy: -.74 * h, rot: -14)),
            (1, Pose(dx: x1, dy: -1.25 * h, rot: 12)),
          ]),
          4200,
          delay: delay,
          curve: Curves.easeOut,
        ),
        const _Move(
          Frames([(0, Pose.rest), (1, Pose(sx: .3))]),
          260,
          count: 22,
          alternate: true,
          curve: Curves.easeInOut,
        ),
      );
    }
  }

  /// A flying carpet carries treasure over the whirlwind.
  void _desert() => _prop(
    0,
    Rect.fromLTWH(0, 0, .52 * m, .28 * m),
    _Move(
      Frames([
        (0, Pose(dx: -.56 * m, dy: .3 * h)),
        (.3, Pose(dx: .08 * w, dy: .04 * h)),
        (.55, Pose(dx: .5 * w - .2 * m, dy: .09 * h)),
        (1, Pose(dx: 1.06 * w, dy: -.06 * h)),
      ]),
      4400,
      delay: 150,
    ),
    const _Move(
      Frames([(0, Pose(rot: -9)), (1, Pose(fy: .08, rot: 6))]),
      1100,
      count: 5,
      alternate: true,
      curve: Curves.easeInOut,
    ),
  );

  /// Two crests roll up and dolphins jump between them.
  void _beach() {
    final peak = (h > w ? -.51 : -.34) * h, mid = peak + .22 * h;
    final body = Rect.fromLTWH(0, h * .66 - .266 * m, .4 * m, .266 * m);
    _wave(0, .62 * h, 0, .85);
    _prop(
      1,
      body,
      _Move(
        Frames([
          (0, Pose(dx: -.16 * w, dy: .64 * h, rot: -60)),
          (.25, Pose(dx: .04 * w, dy: mid, rot: -36)),
          (.5, Pose(dx: .28 * w, dy: peak, rot: 4)),
          (.75, Pose(dx: .54 * w, dy: mid, rot: 42)),
          (1, Pose(dx: .72 * w, dy: .64 * h, rot: 66)),
        ]),
        1700,
        delay: 800,
      ),
    );
    _prop(
      2,
      body,
      _Move(
        Frames([
          (0, Pose(dx: .84 * w, dy: .64 * h, rot: 60)),
          (.25, Pose(dx: .62 * w, dy: mid, rot: 36)),
          (.5, Pose(dx: .36 * w, dy: peak, rot: -4)),
          (.75, Pose(dx: .12 * w, dy: mid, rot: -42)),
          (1, Pose(dx: -.08 * w, dy: .64 * h, rot: -66)),
        ]),
        1700,
        delay: 1700,
      ),
      null,
      true,
    );
    _wave(3, .5 * h, 220, 1);
  }

  /// Stretched to the screen width, with a foam line that keeps its thickness.
  void _wave(int i, double height, double delay, double opacity) {
    final water = _art[i].nodes.first as Shape,
        foam = _art[i].nodes.last as Shape,
        r = Rect.fromLTWH(0, h - height, w, height);
    final fit = affine(
      w / _art[i].width,
      0,
      0,
      height / _art[i].height,
      0,
      r.top,
    );
    final body = outlineOf(water).transform(fit),
        line = outlineOf(foam).transform(fit);
    final fill = water.fill!.paint(r, opacity);
    final stroke = foam.stroke!.paint(r, opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = foam.width;
    final move = _Move(
      const Frames([
        (0, Pose(fy: 1.04)),
        (.28, Pose(fy: .08)),
        (.42, Pose(fy: .18)),
        (.56, Pose(fy: .1)),
        (1, Pose(fy: 1.04)),
      ]),
      4600,
      delay: delay,
      curve: Curves.easeInOut,
    );
    _props.add((c, now) {
      c.save();
      move.apply(c, now, r);
      c.drawPath(body, fill);
      c.drawPath(line, stroke);
      c.restore();
    });
  }

  /// Laughing faces bounce under two spotlights.
  void _emoji() {
    for (final side in const [-1, 1]) {
      final r = Rect.fromLTWH(
        side < 0 ? -.2 * m : w + .2 * m - .56 * m,
        .03 * h,
        .56 * m,
        h,
      );
      final beam = Path()
        ..addPolygon([
          Offset(r.left + .47 * r.width, r.bottom),
          Offset(r.left + .53 * r.width, r.bottom),
          r.topRight,
          r.topLeft,
        ], true);
      final light = ui.Gradient.linear(
        r.bottomCenter,
        r.topCenter,
        const [Color(0xb3fff3c0), Color(0x00fff3c0)],
        const [0, .9],
      );
      final s = -side.toDouble(),
          move = _Move(
            Frames([
              (0, Pose(rot: -20 * s)),
              (.35, Pose(rot: 38 * s)),
              (.65, Pose(rot: 4 * s)),
              (1, Pose(rot: 26 * s)),
            ]),
            4200,
            curve: Curves.easeInOut,
            origin: Alignment.bottomCenter,
          );
      _props.add((c, now) {
        final k = now / 4200, on = min(k / .12, (1 - k) / .15).clamp(0.0, 1.0);
        if (on == 0) return;
        c.save();
        move.apply(c, now, r);
        c.drawPath(
          beam,
          Paint()
            ..shader = light
            ..color = Color.fromRGBO(0, 0, 0, on),
        );
        c.restore();
      });
    }
    final s = .22 * m;
    final faces = [
      (0.0, .88, -30.0, 40.0, 0.0),
      (.2 * w, 1.08, 20.0, -40.0, 500.0),
      (.98 * w - s, .96, 30.0, -30.0, 250.0),
      (.76 * w - s, 1.12, -20.0, 30.0, 800.0),
      (w / 2 - s / 2, 1.16, 0.0, 360.0, 1050.0),
    ];
    for (final (i, (x, up, from, to, delay)) in faces.indexed) {
      _prop(
        i,
        Rect.fromLTWH(x, h + .02 * m, s, s),
        _Move(
          Frames([(0, Pose.rest), (1, Pose(dy: -up * h))]),
          1500,
          delay: delay,
          count: 2,
          curve: const _Hop(),
        ),
        _Move(
          Frames([(0, Pose(rot: from)), (1, Pose(rot: to))]),
          1500,
          delay: delay,
          count: 2,
        ),
      );
    }
  }

  /// A golden sleigh flies past and drops gifts.
  void _santa() {
    const drops = [
      (.03, 900.0),
      (.22, 1300.0),
      (.41, 1700.0),
      (.6, 2100.0),
      (.78, 2500.0),
      (.88, 2800.0),
    ];
    for (final (i, (x, delay)) in drops.indexed) {
      _prop(
        i,
        Rect.fromLTWH(x * w, 0, .13 * m, .146 * m),
        _Move(
          Frames([
            (0, Pose(dy: .08 * h, sx: 0, sy: 0)),
            (.1, Pose(dy: .09 * h)),
            (1, Pose(dy: 1.12 * h)),
          ]),
          2600,
          delay: delay,
          curve: const Cubic(.45, 0, .85, .75),
        ),
        const _Move(
          Frames([(0, Pose(rot: -20)), (1, Pose(rot: 20))]),
          700,
          count: 8,
          alternate: true,
          curve: Curves.easeInOut,
        ),
      );
    }
    _prop(
      6,
      Rect.fromLTWH(0, 0, .74 * m, .202 * m),
      _Move(
        Frames([
          (0, Pose(dx: -.78 * m, dy: .2 * h, rot: -8)),
          (1, Pose(dx: 1.06 * w, dy: -.03 * h, rot: -8)),
        ]),
        3600,
        delay: 100,
      ),
      const _Move(
        Frames([(0, Pose(rot: -2)), (1, Pose(fy: -.08, rot: 2))]),
        500,
        count: 8,
        alternate: true,
        curve: Curves.easeInOut,
      ),
    );
  }

  /// Pillars of fire erupt and bats fly out.
  void _devil() {
    for (final (i, left, delay) in [
      (0, -.13 * m, 0.0),
      (1, w - .25 * m, 180.0),
    ]) {
      _prop(
        i,
        Rect.fromLTWH(left, .16 * h, .38 * m, .86 * h),
        _Move(
          const Frames([
            (0, Pose(sx: .7, sy: 0)),
            (.14, Pose(sx: 1.1)),
            (.24, Pose(sy: .82)),
            (.5, Pose(sx: 1.05, sy: .95)),
            (.75, Pose(sy: .8)),
            (1, Pose(sx: .6, sy: 0)),
          ]),
          4400,
          delay: delay,
          curve: Curves.ease,
          origin: Alignment.bottomCenter,
        ),
        const _Move(
          Frames([(0, Pose(skew: -2)), (1, Pose(skew: 2.5, sy: .94))]),
          220,
          count: 24,
          alternate: true,
          curve: Curves.easeInOut,
          origin: Alignment.bottomCenter,
        ),
      );
    }
    const flights = [
      (-.9, -.2, 0.0),
      (.9, -.26, 150.0),
      (-.44, -.5, 350.0),
      (.5, -.52, 500.0),
      (.06, -.54, 750.0),
    ];
    for (final (i, (x, y, delay)) in flights.indexed) {
      _prop(
        i + 2,
        Rect.fromLTWH(w / 2 - .11 * m, .26 * h, .22 * m, .11 * m),
        _Move(
          Frames([
            const (0, Pose(sx: 0, sy: 0)),
            const (.2, Pose(sx: .7, sy: .7)),
            (1, Pose(dx: x * w, dy: y * h, sx: 1.7, sy: 1.7)),
          ]),
          2400,
          delay: delay,
          curve: Curves.easeIn,
        ),
        const _Move(
          Frames([(0, Pose.rest), (1, Pose(sy: .35))]),
          180,
          count: 20,
          alternate: true,
          curve: Curves.easeInOut,
        ),
      );
    }
  }
}

/// Up quickly, hang, and back down.
class _Hop extends Curve {
  const _Hop();
  @override
  double transformInternal(double t) => t < .5
      ? const Cubic(.15, .6, .4, 1).transform(t * 2)
      : 1 - const Cubic(.6, 0, .85, .4).transform(t * 2 - 1);

  /// A hop ends where it began, unlike other curves.
  @override
  double transform(double t) => t <= 0 || t >= 1 ? 0 : transformInternal(t);
}
