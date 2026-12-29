import 'package:flutter/material.dart';

import '../../model/game.dart';
import '../../model/world.dart';
import '../../theme/color_math.dart';
import '../../theme/skin.dart';
import '../../theme/surface.dart';
import '../effects/anim.dart';
import 'art_widgets.dart';
import 'dress.dart';
import 'paint_box.dart';

/// The board and its nine cells. It draws what it is told and reports taps.
class BoardView extends StatelessWidget {
  const BoardView({
    super.key,
    required this.size,
    required this.board,
    this.line,
    this.deal,
    this.lit,
    this.dim,
    this.rejected = (-1, 0),
    this.faded = false,
    this.compactDeco = false,
    this.onTap,
  });
  final double size;
  final Board board;

  /// The strike to show.
  final List<int>? line;

  /// Changes whenever an empty board is dealt.
  final int? deal;
  final bool Function(int cell)? lit, dim;
  final (int, int) rejected;

  /// After a draw the marks fade.
  final bool faded, compactDeco;
  final void Function(int cell)? onTap;

  static const inset = .065, gap = .026, _side = (1 - 2 * inset - 2 * gap) / 3;

  /// Middle of a cell, in shares of the board.
  static Offset centerOf(int i) => Offset(
    inset + _side / 2 + (i % 3) * (_side + gap),
    inset + _side / 2 + (i ~/ 3) * (_side + gap),
  );

  @override
  Widget build(BuildContext context) {
    final skin = context.skin,
        trim = _Motion(
          skin.trimLook,
          skin.boardMotion == BoardMotion.bulbs
              ? BoardMotion.bulbs
              : BoardMotion.none,
        );
    final strike = line == null
        ? null
        : Positioned.fill(
            key: const ValueKey('strike'),
            child: Padding(
              padding: EdgeInsets.all(size * inset),
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: Strike(line!, key: ValueKey(line.hashCode)),
                ),
              ),
            ),
          );
    Widget cell(int i) => Positioned(
      key: ValueKey(i),
      left: size * (inset + (i % 3) * (_side + gap)),
      top: size * (inset + (i ~/ 3) * (_side + gap)),
      width: size * _side,
      height: size * _side,
      child: _Cell(this, i),
    );
    bool won(int i) => lit?.call(i) ?? false;
    final below = skin.strikeBelow;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            key: const ValueKey('base'),
            child: _Motion(
              skin.boardLook,
              skin.boardMotion == BoardMotion.smoulder
                  ? BoardMotion.smoulder
                  : BoardMotion.none,
            ),
          ),
          if (!skin.trimOnTop)
            Positioned.fill(key: const ValueKey('trim'), child: trim),
          for (var i = 0; i < 9; i++)
            if (!below || !won(i)) cell(i),
          if (below && strike != null) strike,
          for (var i = 0; i < 9; i++)
            if (below && won(i)) cell(i),
          if (skin.trimOnTop)
            Positioned.fill(
              key: const ValueKey('trim'),
              child: IgnorePointer(child: trim),
            ),
          for (final (i, d) in skin.decos(compact: compactDeco).indexed)
            _deco(context, d, i),
          if (!below && strike != null) strike,
        ],
      ),
    );
  }

  Widget _deco(BuildContext context, Deco d, int i) {
    double? px(double? share) => share == null ? null : share * size;
    return Positioned(
      key: ValueKey('deco$i'),
      left: px(d.left),
      right: px(d.right),
      top: px(d.top),
      bottom: px(d.bottom),
      width: size * d.size,
      height: size * d.size,
      child: IgnorePointer(
        child: Pose(rot: d.turn, sx: d.scale, sy: d.scale).apply(
          ArtBox(
            context.art.deco[i],
            shades: context.skin.decoShade,
            flip: d.flip,
          ),
        ),
      ),
    );
  }
}

/// Board layers that glow like embers or flicker like marquee bulbs.
class _Motion extends StatefulWidget {
  const _Motion(this.look, this.motion);
  final Look look;
  final BoardMotion motion;
  @override
  State<_Motion> createState() => _MotionState();
}

class _MotionState extends State<_Motion> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(_Motion old) {
    super.didUpdateWidget(old);
    if (old.motion != widget.motion) _run();
  }

  void _run() {
    if (MediaQuery.disableAnimationsOf(context) ||
        widget.motion == BoardMotion.none) {
      return _c.stop();
    }
    final bulbs = widget.motion == BoardMotion.bulbs;
    _c.repeat(reverse: !bulbs, period: ms(bulbs ? 1300 : 2600));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Paint _paint(double t) {
    if (widget.motion == BoardMotion.smoulder) {
      return Paint()
        ..colorFilter = tintFilter(
          bright: .86 + .26 * Curves.easeInOut.transform(t),
        );
    }
    // Bulbs dip to just over half brightness for the second half of the beat.
    return Paint()
      ..color = Color.fromRGBO(0, 0, 0, 1 - .45 * ((t - .45) / .1).clamp(0, 1));
  }

  @override
  Widget build(BuildContext context) {
    final still =
        widget.motion == BoardMotion.none ||
        MediaQuery.disableAnimationsOf(context);
    return RepaintBoundary(
      child: LookBox(widget.look, pulse: still ? null : _c, pulsePaint: _paint),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell(this.board, this.i);
  final BoardView board;
  final int i;

  static const _nope = Frames([
    (0, Pose.rest),
    (.25, Pose(dx: -5)),
    (.5, Pose(dx: 5)),
    (.75, Pose(dx: -5)),
    (1, Pose.rest),
  ]);

  @override
  Widget build(BuildContext context) {
    final skin = context.skin,
        mark = board.board[i],
        won = board.lit?.call(i) ?? false,
        dim = board.dim?.call(i) ?? false;
    final (bad, count) = board.rejected;
    final (frames, length, curve, times, origin) = _winMoves[skin.id]!;
    Widget cell = LookBox(
      won ? skin.winCellLook : skin.cellLook(i),
      child: Center(
        child: FractionallySizedBox(
          widthFactor: .82,
          heightFactor: .82,
          child: mark == null
              ? null
              : AnimatedOpacity(
                  opacity: board.faded ? .5 : 1,
                  duration: ms(600),
                  child: Anim(
                    key: ValueKey(mark),
                    frames: frames,
                    duration: length,
                    delay: 100,
                    curve: curve,
                    count: times,
                    origin: origin,
                    enabled: won,
                    child: Piece(mark, draw: true),
                  ),
                ),
        ),
      ),
    );
    cell = AnimatedOpacity(
      opacity: dim ? skin.dimCell : 1,
      duration: ms(400),
      curve: Curves.ease,
      child: Tint(saturation: dim ? skin.dimSaturation : 1, child: cell),
    );
    cell = Anim(
      frames: _nope,
      duration: 300,
      curve: Curves.ease,
      replay: bad == i ? count : 0,
      child: cell,
    );
    cell = Anim(
      frames: const Frames([(0, Pose(sx: .72, sy: .72)), (1, Pose.rest)]),
      duration: 400,
      delay: i * 32,
      replay: (board.deal ?? -1) + 1,
      child: cell,
    );
    if (board.onTap == null) return cell;
    return Semantics(
      button: true,
      label:
          'Row ${i ~/ 3 + 1}, column ${i % 3 + 1}, ${mark?.letter ?? 'empty'}',
      onTap: () => board.onTap!(i),
      // Marks land on touch, not on release.
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (e) => _first(e) ? board.onTap!(i) : null,
        onPointerUp: _lift,
        onPointerCancel: _lift,
        child: cell,
      ),
    );
  }

  /// Only one finger plays at a time.
  static int? _finger;
  static bool _first(PointerDownEvent e) {
    if (_finger != null) return false;
    _finger = e.pointer;
    return true;
  }

  static void _lift(PointerEvent e) {
    if (e.pointer == _finger) _finger = null;
  }
}

/// How the three winning marks celebrate in each world.
const _winMoves = <WorldId, (Frames, int, Curve, int, Alignment)>{
  WorldId.jungle: (
    Frames([
      (0, Pose.rest),
      (.2, Pose(rot: 18)),
      (.45, Pose(rot: -14)),
      (.7, Pose(rot: 8)),
      (.88, Pose(rot: -3)),
      (1, Pose.rest),
    ]),
    1100,
    Curves.easeInOut,
    1,
    Alignment.topCenter,
  ),
  WorldId.desert: (
    Frames([
      (0, Pose.rest),
      (.5, Pose(sx: 1.2, sy: 1.2, turn: 180)),
      (1, Pose(turn: 360)),
    ]),
    1000,
    Cubic(.4, 0, .2, 1),
    1,
    Alignment.center,
  ),
  WorldId.beach: (
    Frames([
      (0, Pose.rest),
      (.25, Pose(fy: -.16, rot: -12)),
      (.5, Pose(fy: .06, rot: 9)),
      (.75, Pose(fy: -.08, rot: -5)),
      (1, Pose.rest),
    ]),
    1200,
    Curves.easeInOut,
    1,
    Alignment.center,
  ),
  WorldId.emoji: (
    Frames([
      (0, Pose.rest),
      (.25, Pose(sx: 1.14, sy: .84)),
      (.6, Pose(fy: -.14, sx: .92, sy: 1.12)),
      (1, Pose.rest),
    ]),
    420,
    Curves.easeInOut,
    3,
    Alignment(0, .8),
  ),
  WorldId.santa: (
    Frames([
      (0, Pose.rest),
      (.1, Pose(rot: 16, sx: 1.08, sy: 1.08)),
      (.3, Pose(rot: -16, sx: 1.08, sy: 1.08)),
      (.5, Pose(rot: 16, sx: 1.08, sy: 1.08)), //
      (.7, Pose(rot: -16, sx: 1.08, sy: 1.08)),
      (.85, Pose(rot: 6)),
      (1, Pose.rest),
    ]),
    1000,
    Curves.linear,
    1,
    Alignment(0, -.8),
  ),
  WorldId.devil: (
    Frames([
      (0, Pose.rest),
      (.2, Pose(sx: 1.22, sy: 1.22, bright: 1.8)),
      (.4, Pose(sx: 1.04, sy: 1.04, bright: 1.1)),
      (.6, Pose(sx: 1.22, sy: 1.22, bright: 1.8)),
      (1, Pose.rest),
    ]),
    1100,
    Curves.easeInOut,
    1,
    Alignment.center,
  ),
};

/// What a defeat does to the board in each world.
const lossMoves = <WorldId, (Frames, int, Curve)>{
  WorldId.beach: (
    Frames([
      (0, Pose.rest),
      (.25, Pose(dy: 8, rot: -3)),
      (.55, Pose(dy: -6, rot: 2.4)),
      (.8, Pose(dy: 3, rot: -1)),
      (1, Pose.rest),
    ]),
    1000,
    Curves.easeInOut,
  ),
  WorldId.emoji: (
    Frames([
      (0, Pose(bright: .35)),
      (.15, Pose.rest),
      (.3, Pose(bright: .35)),
      (.45, Pose.rest),
      (.6, Pose(bright: .35)),
      (.8, Pose.rest),
      (1, Pose.rest),
    ]),
    900,
    StepsCurve(1),
  ),
  WorldId.desert: (
    Frames([
      (0, Pose.rest),
      (.2, Pose(dx: 8, skew: -3, sepia: .7, bright: 1.15)),
      (.4, Pose(dx: -6, skew: 2, sepia: .9, bright: .85)), //
      (.6, Pose(dx: 8, skew: -3, sepia: .7, bright: 1.15)),
      (.8, Pose(dx: -6, skew: 2, sepia: .9, bright: .85)),
      (1, Pose.rest),
    ]),
    1000,
    Curves.easeInOut,
  ),
  WorldId.santa: (
    Frames([
      (0, Pose.rest),
      (.1, Pose(dx: -4)),
      (.2, Pose(dx: 4, bright: 1.15, saturation: .4)),
      (.3, Pose(dx: -4)),
      (.4, Pose(dx: 4, bright: 1.15, saturation: .4)),
      (.5, Pose(dx: -4)), //
      (.6, Pose(dx: 4, bright: 1.15, saturation: .4)),
      (.7, Pose(dx: -4)),
      (.8, Pose(dx: 4, bright: 1.15, saturation: .4)),
      (.9, Pose(dx: -4)),
      (1, Pose.rest),
    ]),
    800,
    Curves.linear,
  ),
  WorldId.devil: (
    Frames([
      (0, Pose.rest),
      (.25, Pose(sx: 1.03, sy: 1.03, bright: 1.9, saturation: 1.4)),
      (.45, Pose(bright: .5)),
      (.65, Pose(sx: 1.03, sy: 1.03, bright: 1.9, saturation: 1.4)),
      (1, Pose.rest),
    ]),
    1000,
    Curves.easeInOut,
  ),
};
