import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../theme/color_math.dart';

const popCurve = Cubic(.34, 1.56, .64, 1), outCurve = Cubic(.2, .8, .2, 1);

Duration ms(num v) => Duration(milliseconds: v.round());

/// Pose of an animated element. Always builds the same widgets so state below survives.
class Pose {
  const Pose({
    this.dx = 0,
    this.dy = 0,
    this.fx = 0,
    this.fy = 0,
    this.sx = 1,
    this.sy = 1,
    this.rot = 0,
    this.skew = 0,
    this.turn = 0,
    this.opacity = 1,
    this.bright = 1,
    this.saturation = 1,
    this.sepia = 0,
  });
  static const rest = Pose();

  /// Pixels, then fractions of the element's own size.
  final double dx, dy, fx, fy;
  final double sx, sy, opacity;

  /// Colour changes: 1, 1 and 0 leave the element as it is.
  final double bright, saturation, sepia;

  /// Degrees.
  final double rot, skew;

  /// Degrees around the upright axis, like a spinning coin.
  final double turn;

  static Pose lerp(Pose a, Pose b, double t) {
    double l(double x, double y) => x + (y - x) * t;
    return Pose(
      dx: l(a.dx, b.dx),
      dy: l(a.dy, b.dy),
      fx: l(a.fx, b.fx),
      fy: l(a.fy, b.fy),
      sx: l(a.sx, b.sx),
      sy: l(a.sy, b.sy),
      rot: l(a.rot, b.rot),
      skew: l(a.skew, b.skew),
      turn: l(a.turn, b.turn),
      opacity: l(a.opacity, b.opacity),
      bright: l(a.bright, b.bright),
      saturation: l(a.saturation, b.saturation),
      sepia: l(a.sepia, b.sepia),
    );
  }

  Widget apply(Widget child, [Alignment origin = Alignment.center]) => Opacity(
    opacity: opacity.clamp(0.0, 1.0),
    child: FractionalTranslation(
      translation: Offset(fx, fy),
      child: Transform(
        alignment: origin,
        transform: Matrix4.translationValues(dx, dy, 0)
          ..rotateZ(rot * 0.017453292519943295)
          ..multiply(Matrix4.skewX(skew * 0.017453292519943295))
          ..multiply(Matrix4.diagonal3Values(sx, sy, 1))
          ..rotateY(turn * 0.017453292519943295),
        child: Tint(
          bright: bright,
          saturation: saturation,
          sepia: sepia,
          child: child,
        ),
      ),
    ),
  );
}

/// Keyframes: positions 0..1 with a pose each. The curve applies between neighbouring frames.
class Frames {
  const Frames(this.stops);
  final List<(double, Pose)> stops;

  Pose at(double t, Curve curve) {
    if (t <= stops.first.$1) return stops.first.$2;
    for (var i = 1; i < stops.length; i++) {
      final (b, pose) = stops[i];
      if (t <= b) {
        final (a, prev) = stops[i - 1];
        return Pose.lerp(
          prev,
          pose,
          curve.transform(((t - a) / (b - a)).clamp(0, 1)),
        );
      }
    }
    return stops.last.$2;
  }
}

/// Plays keyframes once, several times or forever. Before its delay it shows the first frame.
class Anim extends StatefulWidget {
  const Anim({
    super.key,
    required this.frames,
    required this.duration,
    this.delay = 0,
    this.curve = popCurve,
    this.count = 1,
    this.alternate = false,
    this.origin = Alignment.center,
    this.enabled = true,
    this.replay,
    required this.child,
  });

  /// From [from] to rest.
  Anim.from(
    Pose from, {
    super.key,
    required this.duration,
    this.delay = 0,
    this.curve = popCurve,
    this.origin = Alignment.center,
    this.enabled = true,
    this.replay,
    required this.child,
  }) : frames = Frames([(0, from), (1, Pose.rest)]),
       count = 1,
       alternate = false;

  final Frames frames;

  /// Milliseconds. A negative [count] repeats forever.
  final num duration, delay;
  final Curve curve;
  final int count;
  final bool alternate, enabled;

  /// When set, the animation is idle at 0 and plays again every time this number changes.
  final int? replay;
  bool get _on => enabled && replay != 0;
  final Alignment origin;
  final Widget child;

  @override
  State<Anim> createState() => _AnimState();
}

class _AnimState extends State<Anim> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: ms(widget.duration),
  );
  Timer? _wait;
  bool _started = false, _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (!_started && widget._on) _start();
  }

  @override
  void didUpdateWidget(Anim old) {
    super.didUpdateWidget(old);
    if (widget._on && (!old._on || widget.replay != old.replay)) {
      _wait?.cancel();
      _c.reset();
      _start();
    }
    if (!widget._on && old._on) {
      _wait?.cancel();
      _c.reset();
      _started = false;
    }
  }

  void _start() {
    _started = true;
    if (_still) {
      _c.value = 1;
      return;
    }
    void go() => widget.count == 1
        ? _c.forward()
        : _c.repeat(
            reverse: widget.alternate,
            count: widget.count < 0 ? null : widget.count,
          );
    widget.delay > 0 ? _wait = Timer(ms(widget.delay), go) : go();
  }

  @override
  void dispose() {
    _wait?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (_, child) =>
        (widget._on ? widget.frames.at(_c.value, widget.curve) : Pose.rest)
            .apply(child!, widget.origin),
  );
}

/// Holds each value instead of blending.
class StepsCurve extends Curve {
  const StepsCurve(this.count);
  final int count;
  @override
  double transformInternal(double t) => (t * count).floor() / count;
}

/// Recolours its child. Costs nothing while the values are neutral.
class Tint extends SingleChildRenderObjectWidget {
  const Tint({
    super.key,
    this.bright = 1,
    this.saturation = 1,
    this.sepia = 0,
    super.child,
  });
  final double bright, saturation, sepia;
  ColorFilter? get _filter => bright == 1 && saturation == 1 && sepia == 0
      ? null
      : tintFilter(bright: bright, saturation: saturation, sepia: sepia);

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTint(_filter);
  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderTint).filter = _filter;
}

class _RenderTint extends RenderProxyBox {
  _RenderTint(this._filter);
  ColorFilter? _filter;
  set filter(ColorFilter? v) {
    if (v == _filter) return;
    if ((v == null) != (_filter == null)) markNeedsCompositingBitsUpdate();
    _filter = v;
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => _filter != null && child != null;
  @override
  void paint(PaintingContext context, Offset offset) {
    final f = _filter;
    if (f == null) {
      layer = null;
      super.paint(context, offset);
    } else {
      layer = context.pushColorFilter(
        offset,
        f,
        super.paint,
        oldLayer: layer as ColorFilterLayer?,
      );
    }
  }
}
