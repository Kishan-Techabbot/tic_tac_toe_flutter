import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../model/world.dart';
import '../../theme/raster.dart';

/// Particles live as long as the app; screens ask for bursts through here.
final effectsProvider = Provider<Effects>((ref) {
  final fx = Effects();
  ref.onDispose(fx.dispose);
  return fx;
});

final _rng = Random();
double _rand(double a, double b) => a + _rng.nextDouble() * (b - a);
T _pick<T>(List<T> l) => l[_rng.nextInt(l.length)];

class _Mote {
  double x = _rng.nextDouble(), y = _rng.nextDouble();
  late double size, phase, speed, sway;
  late int color;
}

class _Part {
  _Part({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.color,
    required this.shape,
    required this.size,
    required this.life,
    this.gravity = 0,
    this.drag = .985,
    this.wave,
    this.orbit,
    double? spin,
    double? rot,
  }) : spin = spin ?? _rand(-6, 6),
       rot = rot ?? _rand(0, 6.28);
  double x, y, vx, vy, age = 0, rot;
  final double size, life, gravity, drag, spin;

  /// Sideways flutter: width and speed.
  final (double, double)? wave;

  /// Circles a rising column.
  final _Orbit? orbit;
  final int color;
  final Bit shape;
}

class _Orbit {
  _Orbit(this.x, this.a, this.r, this.w, this.grow);
  final double x, w, grow;
  double a, r;
}

class _Signal extends ChangeNotifier {
  void fire() => notifyListeners();
}

/// Particle layers: a sparse ambient layer behind the UI and a burst layer in front.
/// Both share one ticker, which stops when there is nothing to draw.
class Effects {
  static const _maxBurst = 260;
  late final Ticker _ticker = Ticker(_tick);
  final _Signal _back = _Signal(), _front = _Signal();
  final List<_Mote> _motes = [];
  List<_Part> _parts = [];
  final Map<int, ui.Image> _glows = {}, _flakes = {};
  ui.Image? _bubble;
  WorldId _id = WorldId.jungle;
  World _world = World.of(WorldId.jungle);
  Size _size = Size.zero;
  Duration _last = Duration.zero;
  double _time = 0;
  bool _reduced = false;

  void configure(WorldId id, Size size, bool reduced) {
    if (id == _id &&
        size == _size &&
        reduced == _reduced &&
        (_motes.isNotEmpty || reduced)) {
      return;
    }
    _id = id;
    _world = World.of(id);
    _size = size;
    _reduced = reduced;
    _motes.clear();
    if (!reduced) {
      final a = _world.ambient,
          n = min(30, (size.width * size.height / 16000).round());
      for (var i = 0; i < n; i++) {
        _motes.add(
          _Mote()
            ..size = _rand(a.size.$1, a.size.$2)
            ..phase = _rand(0, 6.28)
            ..speed = _rand(a.speed.$1, a.speed.$2)
            ..sway = _rand(.4, 1.2)
            ..color = _pick(a.colors),
        );
      }
    }
    _start();
  }

  Widget get backLayer => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(painter: _BackPainter(this), size: Size.infinite),
    ),
  );
  Widget get frontLayer => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(painter: _FrontPainter(this), size: Size.infinite),
    ),
  );

  void burst(
    Offset at, {
    int count = 14,
    double power = 200,
    List<int>? colors,
    (double, double) size = (8, 20),
    (double, double) life = (.4, .8),
  }) {
    if (_reduced) return;
    for (var i = 0; i < count; i++) {
      final a = _rand(0, pi * 2), v = _rand(.3, 1) * power;
      _add(
        _Part(
          x: at.dx,
          y: at.dy,
          vx: cos(a) * v,
          vy: sin(a) * v,
          color: _pick(colors ?? _world.colors),
          shape: Bit.glow,
          size: _rand(size.$1, size.$2),
          life: _rand(life.$1, life.$2),
          drag: .95,
        ),
      );
    }
    _start();
  }

  /// Particles for a win; each world has its own pattern.
  void celebrate() {
    if (_reduced) return;
    calm();
    final w = _size.width,
        h = _size.height,
        s = min(1.5, h / 700),
        colors = _world.colors;
    burst(
      Offset(w / 2, h * .32),
      count: 30,
      power: 420,
      size: (12, 32),
      life: (.6, 1.2),
    );
    void series(int times, int gap, void Function(int i) fn) {
      for (var i = 0; i < times; i++) {
        _at(i * gap, () => fn(i));
      }
    }

    switch (_id) {
      case WorldId.jungle: // leaves tumble down on the wind
        series(9, 170, (_) {
          for (var i = 0; i < 9; i++) {
            _add(
              _Part(
                x: _rand(0, w),
                y: _rand(-60, -10),
                vx: _rand(-20, 20),
                vy: _rand(110, 230),
                wave: (_rand(70, 170), _rand(2, 4)),
                color: _pick(colors),
                shape: i % 4 > 0 ? Bit.leaf : Bit.glow,
                size: _rand(12, 24),
                life: _rand(3, 4.4),
                drag: 1,
              ),
            );
          }
        });
      case WorldId
          .desert: // a whirlwind of gems climbs the middle of the screen
        series(24, 85, (_) {
          for (var i = 0; i < 6; i++) {
            _add(
              _Part(
                x: w / 2,
                y: h + 10,
                vx: 0,
                vy: -_rand(.34, .52) * h,
                orbit: _Orbit(
                  w / 2,
                  _rand(0, 6.28),
                  _rand(8, 30),
                  _rand(4, 7),
                  w * _rand(.12, .24),
                ),
                color: _pick(colors),
                shape: i % 3 > 0 ? Bit.gem : Bit.glow,
                size: _rand(9, 20),
                life: _rand(2, 2.8),
                drag: 1,
              ),
            );
          }
        });
      case WorldId.beach: // spray thrown up by the wave
        series(5, 330, (n) {
          final x = w * const [.2, .75, .45, .9, .1][n];
          for (var i = 0; i < 24; i++) {
            final a = _rand(-2.2, -.95), v = _rand(350, 900) * s;
            _add(
              _Part(
                x: x,
                y: h * .72,
                vx: cos(a) * v,
                vy: sin(a) * v,
                color: _pick(colors),
                shape: i % 4 > 0 ? Bit.bubble : Bit.star,
                size: _rand(8, 20),
                life: _rand(1.3, 2.1),
                gravity: 900 * s,
              ),
            );
          }
        });
      case WorldId.emoji: // popcorn going off in the pan, faster and faster
        for (final time in const [
          0,
          420,
          760,
          1020,
          1200,
          1340,
          1460,
          1560,
          1650,
          1740,
          1830,
          1920,
        ]) {
          _at(time, () {
            final x = _rand(.08, .92) * w;
            for (var i = 0; i < 12; i++) {
              final a = _rand(-2.1, -1.04), v = _rand(600, 1150) * s;
              _add(
                _Part(
                  x: x,
                  y: h + 10,
                  vx: cos(a) * v,
                  vy: sin(a) * v,
                  color: _pick(colors),
                  shape: Bit.popcorn,
                  size: _rand(13, 24),
                  life: _rand(1.8, 2.6),
                  gravity: 1050 * s,
                ),
              );
            }
          });
        }
      case WorldId
          .santa: // two rings of snowflakes open up, then snow drifts down
        series(2, 420, (k) {
          for (var i = 0; i < 34; i++) {
            final a = i / 34 * 2 * pi, v = 300.0 + k * 130;
            _add(
              _Part(
                x: w / 2,
                y: h * .3,
                vx: cos(a) * v,
                vy: sin(a) * v,
                color: _pick(colors),
                shape: Bit.snowflake,
                size: 18.0 + k * 5,
                life: 2.2,
                gravity: 60,
                drag: .972,
                spin: 2,
              ),
            );
          }
        });
        series(10, 220, (_) {
          for (var i = 0; i < 6; i++) {
            _add(
              _Part(
                x: _rand(0, w),
                y: -15,
                vx: 0,
                vy: _rand(90, 190),
                wave: (60, 2),
                color: _pick(const [0xffffffff, 0xffbfe4ff, 0xffffd35c]),
                shape: i % 3 > 0 ? Bit.snowflake : Bit.glow,
                size: _rand(11, 22),
                life: _rand(3, 4),
                drag: 1,
              ),
            );
          }
        });
      case WorldId.devil: // sparks and flames pour up from both sides
        series(26, 100, (_) {
          for (var i = 0; i < 6; i++) {
            final right = i.isOdd, x = _rand(0, w * .16);
            _add(
              _Part(
                x: right ? w - x : x,
                y: h * _rand(.7, 1),
                vx: _rand(-40, 40) + (right ? -40 : 40),
                vy: _rand(-620, -280),
                wave: (60, _rand(4, 7)),
                color: _pick(colors),
                shape: i > 1 ? Bit.flame : Bit.glow,
                size: _rand(12, 28),
                life: _rand(1.1, 2),
                gravity: -120,
                drag: .99,
                spin: _rand(-1.5, 1.5),
                rot: 0,
              ),
            );
          }
        });
    }
  }

  final List<Timer> _queue = [];
  void _at(int wait, void Function() fn) => _queue.add(
    Timer(Duration(milliseconds: wait), () {
      fn();
      _start();
    }),
  );

  /// Drops whatever part of a celebration has not started yet, so it cannot spill into the next round.
  void calm() {
    for (final t in _queue) {
      t.cancel();
    }
    _queue.clear();
  }

  /// Slow falling debris for a defeat.
  void lament() {
    if (_reduced) return;
    for (var i = 0; i < 34; i++) {
      _add(
        _Part(
          x: _rand(0, _size.width),
          y: _rand(-_size.height * .5, -10),
          vx: _rand(-25, 25),
          vy: _rand(90, 190),
          color: _pick(_world.debris),
          shape: _world.bit,
          size: _rand(9, 18),
          life: _rand(2.6, 4),
          gravity: 20,
          drag: 1,
        ),
      );
    }
    _start();
  }

  void _add(_Part p) {
    if (_parts.length < _maxBurst) _parts.add(p);
  }

  void _start() {
    if (_ticker.isActive || (_motes.isEmpty && _parts.isEmpty)) return;
    _last = Duration.zero;
    _ticker.start();
  }

  /// The engine stops vsync in the background; also stop explicitly to be safe.
  void pause() => _ticker.stop();
  void resume() => _start();

  void dispose() {
    calm();
    _ticker.dispose();
  }

  void _tick(Duration now) {
    final dt = min(.05, (now - _last).inMicroseconds / 1e6);
    _last = now;
    _time += dt;
    for (final p in _motes) {
      p.y -= p.speed * dt;
      // A negative speed falls, like snow.
      if (p.speed > 0 ? p.y < -.05 : p.y > 1.05) {
        p.y = p.speed > 0 ? 1.05 : -.05;
        p.x = _rng.nextDouble();
      }
    }
    final had = _parts.isNotEmpty;
    if (had) {
      for (final p in _parts) {
        p.age += dt;
        final drag = pow(p.drag, dt * 60).toDouble();
        p.vx *= drag;
        p.vy = p.vy * drag + p.gravity * dt;
        p.x += p.vx * dt;
        p.y += p.vy * dt;
        p.rot += p.spin * dt;
        final wave = p.wave, o = p.orbit;
        if (wave != null) p.x += cos(p.age * wave.$2 + p.spin) * wave.$1 * dt;
        if (o != null) {
          o
            ..a += o.w * dt
            ..r += o.grow * dt;
          p.x = o.x + cos(o.a) * o.r;
        }
      }
      _parts = _parts.where((p) => p.age < p.life).toList();
    }
    if (_motes.isNotEmpty) _back.fire();
    if (had) _front.fire();
    if (_motes.isEmpty && _parts.isEmpty) _ticker.stop();
  }

  static ui.Image _sprite(void Function(Canvas) draw) =>
      RasterCache.record(const Rect.fromLTWH(0, 0, 64, 64), 1, draw);

  /// Pre-rendered glow dot, so no per-frame blur is needed.
  ui.Image _glow(int color) => _glows[color] ??= _sprite((c) {
    final k = Color(color);
    c.drawRect(
      const Rect.fromLTWH(0, 0, 64, 64),
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(32, 32),
          32,
          [const Color(0xffffffff), k, k.withAlpha(0x44), k.withAlpha(0)],
          [0, .16, .45, 1],
        ),
    );
  });

  /// Pre-rendered snowflake; filling its twelve bars per flake per frame is slow.
  ui.Image _flake(int color) => _flakes[color] ??= _sprite((c) {
    const s = 50.0;
    final p = Paint()..color = Color(color);
    c.translate(32, 32);
    for (var i = 0; i < 6; i++) {
      c.rotate(pi / 3);
      c.drawRect(const Rect.fromLTWH(-s * .055, 0, s * .11, s * .6), p);
      c.drawRect(const Rect.fromLTWH(-s * .2, s * .32, s * .4, s * .1), p);
    }
  });

  /// Pre-rendered bubble: a thin rim with a highlight.
  ui.Image _bubbleSprite() => _bubble ??= _sprite((c) {
    const o = Offset(32, 32);
    final p = Paint()
      ..color = const Color(0xffffffff)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    c.drawCircle(o, 28, Paint()..color = const Color(0x40ffffff));
    c.drawCircle(o, 28, p..strokeWidth = 4);
    c.drawArc(
      Rect.fromCircle(center: o, radius: 18),
      3.5,
      1,
      false,
      p..strokeWidth = 6,
    );
  });

  void _blit(
    Canvas c,
    ui.Image img,
    double x,
    double y,
    double w,
    double h,
    double alpha,
  ) => c.drawImageRect(
    img,
    const Rect.fromLTWH(0, 0, 64, 64),
    Rect.fromCenter(center: Offset(x, y), width: w, height: h),
    Paint()
      ..color = Color.fromRGBO(0, 0, 0, alpha.clamp(0, 1))
      ..filterQuality = FilterQuality.low,
  );

  void _paintBack(Canvas c) {
    final a = _world.ambient;
    for (final p in _motes) {
      final blink = .5 + .5 * sin(_time * p.sway * 1.8 + p.phase);
      final x =
              p.x * _size.width +
              sin(_time * p.sway * .6 + p.phase) * a.sway.$1,
          y =
              p.y * _size.height +
              cos(_time * p.sway * .5 + p.phase) * a.sway.$2;
      _blit(
        c,
        a.bubble ? _bubbleSprite() : _glow(p.color),
        x,
        y,
        p.size,
        p.size * a.stretch,
        a.alpha.$1 + blink * a.alpha.$2,
      );
    }
  }

  void _paintFront(Canvas c) {
    for (final p in _parts) {
      final left = 1 - p.age / p.life, alpha = min(1.0, left * 2.4);
      if (p.shape == Bit.glow) {
        final s = p.size * (.4 + left);
        _blit(c, _glow(p.color), p.x, p.y, s, s, alpha);
        continue;
      }
      if (p.shape == Bit.bubble) {
        _blit(c, _bubbleSprite(), p.x, p.y, p.size, p.size, alpha);
        continue;
      }
      if (p.shape == Bit.snowflake) {
        c.save();
        c.translate(p.x, p.y);
        c.rotate(p.rot);
        c.scale(1, cos(p.age * 7 + p.spin));
        _blit(c, _flake(p.color), 0, 0, p.size * 1.28, p.size * 1.28, alpha);
        c.restore();
        continue;
      }
      final s = p.size, path = Path();
      switch (p.shape) {
        case Bit.leaf:
          path
            ..moveTo(-s * .6, 0)
            ..quadraticBezierTo(0, -s * .62, s * .7, 0)
            ..quadraticBezierTo(0, s * .62, -s * .6, 0);
        case Bit.star:
          path.addPolygon([
            for (var i = 0; i < 10; i++)
              Offset(cos(i * pi / 5), sin(i * pi / 5)) *
                  (i.isOdd ? s * .28 : s * .62),
          ], true);
        case Bit.popcorn:
          for (final (a, b) in const [(-.24, .1), (.24, .12), (0.0, -.2)]) {
            path.addOval(
              Rect.fromCircle(center: Offset(a * s, b * s), radius: s * .3),
            );
          }
        case Bit.gem:
          path.addPolygon([
            Offset(0, -s * .6),
            Offset(s * .42, 0),
            Offset(0, s * .6),
            Offset(-s * .42, 0),
          ], true);
        case Bit.flame:
          path
            ..moveTo(0, -s * .7)
            ..quadraticBezierTo(s * .62, s * .05, 0, s * .5)
            ..quadraticBezierTo(-s * .62, s * .05, 0, -s * .7);
        default:
          break; // the others are sprites, drawn above
      }
      c.save();
      c.translate(p.x, p.y);
      c.rotate(p.rot);
      c.scale(1, cos(p.age * 7 + p.spin));
      c.drawPath(
        path,
        Paint()..color = Color(p.color).withValues(alpha: alpha),
      );
      c.restore();
    }
  }
}

class _BackPainter extends CustomPainter {
  _BackPainter(this.fx) : super(repaint: fx._back);
  final Effects fx;
  @override
  void paint(Canvas canvas, Size size) => fx._paintBack(canvas);
  @override
  bool shouldRepaint(_BackPainter old) => false;
}

class _FrontPainter extends CustomPainter {
  _FrontPainter(this.fx) : super(repaint: fx._front);
  final Effects fx;
  @override
  void paint(Canvas canvas, Size size) => fx._paintFront(canvas);
  @override
  bool shouldRepaint(_FrontPainter old) => false;
}
