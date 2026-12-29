import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../art/vector.dart';
import '../../art/worlds/icons.dart';
import '../../model/game.dart';
import '../../theme/raster.dart';
import '../../theme/skin.dart';
import '../../theme/surface.dart';
import '../effects/anim.dart';
import 'dress.dart';
import 'paint_box.dart';

/// A drawing at rest, kept as a picture.
class ArtBox extends StatelessWidget {
  const ArtBox(
    this.art, {
    super.key,
    this.shades = const [],
    this.flip = false,
  });
  final Art art;
  final List<Shade> shades;
  final bool flip;
  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.infinite,
    painter: _ArtPainter(
      art,
      MediaQuery.devicePixelRatioOf(context),
      shades,
      flip,
    ),
  );
}

double _reach(List<Shade> shades) =>
    shades.fold(0.0, (a, s) => a + max(s.x.abs(), s.y.abs()) + s.blur * 2.4);

class _ArtPainter extends CustomPainter {
  _ArtPainter(this.art, this.dpr, this.shades, this.flip);
  final Art art;
  final double dpr;
  final List<Shade> shades;
  final bool flip;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final box = Offset.zero & size,
        margin = _reach(shades) + size.longestSide * .15 + 2;
    RasterCache.instance.paint(
      canvas,
      (art, shades.length, flip),
      box,
      margin,
      dpr,
      (c) {
        if (flip) {
          c.translate(size.width, 0);
          c.scale(-1, 1);
        }
        paintSilhouette(
          c,
          box.inflate(margin),
          shades,
          (c) => paintArt(c, art, box),
        );
      },
    );
  }

  @override
  bool shouldRepaint(_ArtPainter old) =>
      old.art != art || old.dpr != dpr || old.flip != flip;
}

/// A square icon. [size] in rems.
class SkinIcon extends StatelessWidget {
  const SkinIcon(
    this.glyph, {
    super.key,
    this.size = 1.5,
    this.ink,
    this.color,
  });
  final Glyph glyph;
  final double size;
  final IconInk? ink;
  final Color? color;
  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(context.r(size)),
    painter: _IconPainter(
      glyphArt[glyph]!,
      (ink ?? context.skin.icon).copyWith(color: color),
    ),
  );
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.art, this.ink);
  final Art art;
  final IconInk ink;
  @override
  void paint(Canvas canvas, Size size) =>
      paintArt(canvas, art, Offset.zero & size, icon: ink);
  @override
  bool shouldRepaint(_IconPainter old) => old.art != art || old.ink != ink;
}

/// A round framed portrait that blinks now and then.
class Avatar extends StatelessWidget {
  const Avatar(
    this.id, {
    super.key,
    required this.size,
    this.tone = AvatarTone.plain,
    this.tint,
  });
  final String id;

  /// Pixels.
  final double size;
  final AvatarTone tone;

  /// Fades the portrait's colours after a defeat.
  final Pose? tint;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin,
        face = LookBox(
          skin.avatarLook(tone),
          padding: EdgeInsets.all(skin.avatarPadding),
          child: ClipOval(child: _Blinking(context.art.faces[id]!)),
        );
    return SizedBox.square(
      dimension: size,
      child: tint == null
          ? face
          : Tint(
              bright: tint!.bright,
              saturation: tint!.saturation,
              child: face,
            ),
    );
  }
}

class _Blinking extends StatefulWidget {
  const _Blinking(this.art);
  final Art art;
  @override
  State<_Blinking> createState() => _BlinkingState();
}

class _BlinkingState extends State<_Blinking>
    with SingleTickerProviderStateMixin {
  /// Eyes stay open for 94% of a 4.6 second cycle.
  static const _cycle = 4600, _shut = 276;
  late final _c = AnimationController(vsync: this, duration: ms(_shut));
  Timer? _wait;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _wait?.cancel();
    if (!MediaQuery.disableAnimationsOf(context)) {
      _wait = Timer.periodic(
        ms(_cycle),
        (_) => mounted ? _c.forward(from: 0) : null,
      );
    }
  }

  @override
  void dispose() {
    _wait?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = ArtBox(widget.art);
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => _c.isAnimating
            ? CustomPaint(
                size: Size.infinite,
                painter: _BlinkPainter(
                  widget.art,
                  1 - .92 * Curves.ease.transform(1 - (2 * _c.value - 1).abs()),
                ),
              )
            : still,
      ),
    );
  }
}

class _BlinkPainter extends CustomPainter {
  _BlinkPainter(this.art, this.open);
  final Art art;
  final double open;
  @override
  void paint(Canvas canvas, Size size) => paintArt(
    canvas,
    art,
    Offset.zero & size,
    animate: (n) => n.part != Part.blink
        ? null
        : Tweak(move: (c, b) => scaleAround(c, b.center, 1, open)),
  );
  @override
  bool shouldRepaint(_BlinkPainter old) => old.open != open || old.art != art;
}

void scaleAround(Canvas c, Offset o, double sx, double sy) => c
  ..translate(o.dx, o.dy)
  ..scale(sx, sy)
  ..translate(-o.dx, -o.dy);

/// An X or O. With [draw] it is drawn stroke by stroke first.
class Piece extends StatefulWidget {
  const Piece(this.mark, {super.key, this.draw = false, this.glow = true});
  final Mark mark;
  final bool draw, glow;
  @override
  State<Piece> createState() => _PieceState();
}

class _PieceState extends State<Piece> with SingleTickerProviderStateMixin {
  static const _length = 640;
  late final _c = AnimationController(vsync: this, duration: ms(_length));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    widget.draw && !MediaQuery.disableAnimationsOf(context)
        ? _c.forward()
        : _c.value = 1;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final art = context.art.mark(widget.mark == Mark.x),
        shades = widget.glow
            ? context.skin.pieceGlow(widget.mark)
            : const <Shade>[],
        done = ArtBox(art, shades: shades);
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) => _c.isCompleted
          ? done
          : CustomPaint(
              size: Size.infinite,
              painter: _DrawPainter(
                art,
                shades,
                _c.value * _length,
                widget.mark,
              ),
            ),
    );
  }
}

class _DrawPainter extends CustomPainter {
  _DrawPainter(this.art, this.shades, this.now, this.mark);
  final Art art;
  final List<Shade> shades;
  final double now;
  final Mark mark;

  double _p(double start, double length) =>
      ((now - start) / length).clamp(0, 1);

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size,
        grow = 1.45 - .45 * popCurve.transform(_p(0, 320));
    // The second stroke of an X waits for the first.
    final late = Set<ArtNode>.identity();
    void collect(ArtNode n) {
      late.add(n);
      if (n is Group) n.children.forEach(collect);
    }

    void find(ArtNode n) {
      if (n.part == Part.late) return collect(n);
      if (n is Group) n.children.forEach(find);
    }

    art.nodes.forEach(find);
    final pop = _p(320, 300), popped = popCurve.transform(pop);
    Tweak? pose(ArtNode n) => switch (n.part) {
      Part.late when now < 150 => Tweak.hidden,
      Part.draw => Tweak(
        draw: Curves.easeOut.transform(
          _p(late.contains(n) ? 150 : 0, mark == Mark.o ? 360 : 200),
        ),
      ),
      Part.pop || Part.pattern when pop < 1 => Tweak(
        opacity: popped.clamp(0, 1),
        move: (c, _) => scaleAround(
          c,
          const Offset(50, 50),
          .4 + .6 * popped,
          .4 + .6 * popped,
        ),
      ),
      _ => null,
    };
    canvas.save();
    scaleAround(canvas, box.center, grow, grow);
    paintSilhouette(
      canvas,
      box.inflate(_reach(shades) + size.width * .2),
      shades,
      (c) => paintArt(c, art, box, animate: pose),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DrawPainter old) => old.now != now;
}

/// The winning line, drawn from the first cell to the last.
class Strike extends StatelessWidget {
  const Strike(this.line, {super.key});
  final List<int> line;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(
      begin: MediaQuery.disableAnimationsOf(context) ? 1.0 : 0.0,
      end: 1.0,
    ),
    duration: ms(420),
    builder: (context, t, _) => CustomPaint(
      size: Size.infinite,
      painter: _StrikePainter(
        context.art.strike,
        line,
        context.skin.strikeGlow,
        t,
      ),
    ),
  );
}

class _StrikePainter extends CustomPainter {
  _StrikePainter(this.layers, this.line, this.shades, this.t);
  final List<(double, int, double)> layers;
  final List<int> line;
  final List<Shade> shades;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t == 0) return;
    Offset at(int i) => Offset((i % 3) * 100 + 50, (i ~/ 3) * 100 + 50);
    final a = at(line.first),
        b = at(line.last),
        dir = (b - a) / (b - a).distance,
        from = a - dir * 38,
        to = b + dir * 38;
    final (seen, opacity) = drawnLong(t, const Cubic(.6, 0, .2, 1));
    final end = Offset.lerp(from, to, seen)!;
    paintSilhouette(canvas, (Offset.zero & size).inflate(60), shades, (c) {
      c.save();
      c.scale(size.width / 300, size.height / 300);
      for (final (width, color, alpha) in layers) {
        final base = Color(color);
        c.drawLine(
          from,
          end,
          Paint()
            ..color = base.withValues(alpha: base.a * alpha * opacity)
            ..strokeWidth = width
            ..strokeCap = StrokeCap.round,
        );
      }
      c.restore();
    });
  }

  @override
  bool shouldRepaint(_StrikePainter old) => old.t != t || old.line != line;
}

/// How much of a line shows, and how opaque it is, while it is being drawn.
(double, double) drawnLong(double t, Curve curve) {
  // It fades in over the first moments; the dash is a little longer than the line.
  return (
    min(1, 1.2 * curve.transform(t)),
    t < .05 ? curve.transform(t / .05) : 1,
  );
}
