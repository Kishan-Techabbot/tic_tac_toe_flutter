import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../art/worlds/icons.dart';
import '../../model/game.dart';
import '../../model/match.dart';
import '../../theme/raster.dart';
import '../../theme/skin.dart';
import '../../theme/surface.dart';
import '../../view_model/navigation_view_model.dart';
import '../../view_model/overlay_view_model.dart';
import '../../view_model/save_view_model.dart';
import '../effects/anim.dart';
import '../effects/effects.dart';
import '../effects/win_show.dart';
import '../widgets/art_widgets.dart';
import '../widgets/controls.dart';
import '../widgets/dress.dart';
import '../widgets/layout.dart';
import '../widgets/paint_box.dart';
import '../widgets/text.dart';

/// Props and particles behind the card when somebody wins.
class ResultShow extends ConsumerStatefulWidget {
  const ResultShow(this.result, {super.key, required this.closing});
  final RoundResult result;
  final bool closing;
  @override
  ConsumerState<ResultShow> createState() => _ResultShowState();
}

class _ResultShowState extends ConsumerState<ResultShow> {
  late final Effects _fx;
  bool get _win => widget.result.mood == Outcome.win;

  @override
  void initState() {
    super.initState();
    _fx = ref.read(effectsProvider);
    if (_win) _fx.celebrate();
  }

  @override
  void didUpdateWidget(ResultShow old) {
    super.didUpdateWidget(old);
    if (widget.closing && !old.closing) _fx.calm();
  }

  @override
  void dispose() {
    _fx.calm();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      !_win || MediaQuery.disableAnimationsOf(context)
      ? const SizedBox()
      : WinShow(context.world, ending: widget.closing);
}

/// Who won, the score so far and what to do next.
class ResultCard extends ConsumerWidget {
  const ResultCard(this.content, {super.key});
  final ResultContent content;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.metrics,
        r = m.r,
        skin = context.skin,
        result = content.result,
        mood = result.mood,
        world = ref.watch(worldProvider),
        nav = ref.read(navigationProvider.notifier);
    final winner = result.players[result.winner];
    final (title, line) = switch (mood) {
      Outcome.win => world.win,
      Outcome.loss => world.loss,
      Outcome.draw => world.draw,
    };
    final sub = mood == Outcome.win && !result.versusCpu
        ? '${winner!.name} takes the round'
        : line;
    final next = mood == Outcome.win && result.versusCpu
        ? result.setup.difficulty.next
        : null;

    final ribbon = Overlap(
      by: r(1.3),
      child: Anim.from(
        const Pose(sx: .2, opacity: 0),
        duration: 500,
        delay: 300,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: LookBox(
            skin.look(('ribbon', mood), () => skin.ribbon(mood)),
            padding: EdgeInsets.fromLTRB(
              m.ribbonSide,
              skin.ribbonPadding.$1,
              m.ribbonSide,
              skin.ribbonPadding.$2,
            ),
            child: Semantics(
              header: true,
              liveRegion: true,
              child: Txt.title(
                title,
                px: m.ribbonText,
                tone: skin.ribbonText(mood),
              ),
            ),
          ),
        ),
      ),
    );
    final text = Txt(
      sub,
      size: 1.08,
      weight: FontWeight.w700,
      tone: skin.resultLine,
      align: TextAlign.center,
    );
    final score = Anim.from(
      Pose(dy: r(1.6), sx: .94, sy: .94, opacity: 0),
      duration: 450,
      delay: 450,
      child: _Score(result),
    );

    final small = m.shortResult ? 1.0 : null,
        height = m.landscape
            ? 3.1
            : m.shortResult
            ? 3.0
            : null;
    final rematch = SkinButton(
      'Rematch',
      kind: ButtonKind.primary,
      glyph: Glyph.restart,
      onTap: content.onRematch,
      size: small,
      minHeight: height,
    );
    final others = Row(
      children: gapped(r(.7), axis: Axis.horizontal, [
        Expanded(
          child: SkinButton(
            'Menu',
            glyph: Glyph.home,
            onTap: nav.home,
            size: small,
            minHeight: height,
          ),
        ),
        if (next != null)
          Expanded(
            child: SkinButton(
              'Try ${next.label}',
              glyph: next.glyph,
              onTap: () => content.onHarder(next),
              size: small,
              minHeight: height,
            ),
          ),
      ]),
    );
    final actions = Anim.from(
      Pose(dy: r(1.6), sx: .94, sy: .94, opacity: 0),
      duration: 450,
      delay: 600,
      child: m.landscape
          ? Row(
              children: [
                Expanded(flex: 100, child: rematch),
                SizedBox(width: r(.65)),
                Expanded(flex: 115, child: others),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                rematch,
                SizedBox(height: r(m.shortResult ? .5 : .65)),
                others,
              ],
            ),
    );

    final gap = m.resultGap, portrait = _Portrait(result);
    // Built upwards so the ribbon is painted last and casts its shadow over what is below it.
    Widget above(List<Widget> children) => Column(
      mainAxisSize: MainAxisSize.min,
      verticalDirection: VerticalDirection.up,
      children: gapped(gap, children.reversed.toList()),
    );
    if (m.landscape) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                flex: 100,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    portrait,
                    SizedBox(height: gap),
                    above([ribbon, text]),
                  ],
                ),
              ),
              SizedBox(width: r(1.4)),
              Expanded(flex: 115, child: score),
            ],
          ),
          SizedBox(height: gap + r(.5)),
          actions,
        ],
      );
    }
    return Padding(
      padding: EdgeInsets.only(top: m.shortResult ? r(1.4) : 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          portrait,
          SizedBox(height: gap),
          above([ribbon, text, SizedBox(width: double.infinity, child: score)]),
          SizedBox(height: gap + r(.3)),
          SizedBox(width: double.infinity, child: actions),
        ],
      ),
    );
  }
}

/// The winner with a crown, the sad loser, or both players after a draw.
class _Portrait extends StatelessWidget {
  const _Portrait(this.result);
  final RoundResult result;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics,
        r = m.r,
        mood = result.mood,
        x = result.players[Mark.x]!,
        o = result.players[Mark.o]!;
    Widget face(Player p, double size, [Pose? tint]) => Avatar(
      p.avatar,
      size: size,
      tone: p.mark == Mark.x ? AvatarTone.x : AvatarTone.o,
      tint: tint,
    );
    final art = switch (mood) {
      Outcome.draw => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Anim.from(
            Pose(dx: r(-8), rot: -30),
            duration: 550,
            delay: 200,
            child: face(x, m.pairPortrait),
          ),
          SizedBox(width: r(.6)),
          Anim.from(
            Pose(dx: r(8), rot: 30),
            duration: 550,
            delay: 200,
            child: face(o, m.pairPortrait),
          ),
        ],
      ),
      Outcome.loss => Anim(
        frames: const Frames([(0, Pose(rot: -3)), (1, Pose(dy: 5, rot: -7))]),
        duration: 2600,
        curve: Curves.easeInOut,
        count: -1,
        alternate: true,
        child: face(
          x,
          m.heroPortrait,
          const Pose(saturation: .55, bright: .85),
        ),
      ),
      Outcome.win => _Cheer(
        child: face(result.players[result.winner]!, m.heroPortrait),
      ),
    };
    final crown = Positioned(
      left: 0,
      right: 0,
      top: r(m.shortResult ? -1.9 : -2.3),
      child: Center(
        child: Anim.from(
          Pose(dy: r(-4), rot: -30, opacity: 0),
          duration: 550,
          delay: 700,
          child: const SkinIcon(Glyph.crown, size: 3.8),
        ),
      ),
    );
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        if (mood == Outcome.win)
          Positioned.fill(
            child: OverflowBox(
              maxWidth: r(46),
              maxHeight: r(46),
              child: IgnorePointer(
                child: SizedBox.square(dimension: r(46), child: const _Rays()),
              ),
            ),
          ),
        Anim.from(
          Pose(dy: r(-5), sx: .4, sy: .4, rot: -20, opacity: 0),
          duration: 700,
          delay: 100,
          child: Stack(
            clipBehavior: Clip.none,
            children: [art, if (mood == Outcome.win) crown],
          ),
        ),
      ],
    );
  }
}

/// Rocks from side to side once the entrance is over.
class _Cheer extends StatelessWidget {
  const _Cheer({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: IntTween(begin: 0, end: 1),
    duration: ms(1000),
    curve: const Threshold(.999),
    child: child,
    builder: (_, on, child) => Anim(
      frames: const Frames([(0, Pose(rot: -4)), (1, Pose(dy: -6, rot: 4))]),
      duration: 700,
      curve: Curves.easeInOut,
      count: -1,
      alternate: true,
      enabled: on == 1,
      child: child!,
    ),
  );
}

class _Rays extends StatefulWidget {
  const _Rays();
  @override
  State<_Rays> createState() => _RaysState();
}

class _RaysState extends State<_Rays> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 26),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _c.stop() : _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: RotationTransition(
      turns: _c,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _RaysPainter(
            context.skin,
            MediaQuery.devicePixelRatioOf(context),
          ),
        ),
      ),
    ),
  );
}

class _RaysPainter extends CustomPainter {
  _RaysPainter(this.skin, this.dpr);
  final Skin skin;
  final double dpr;
  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    RasterCache.instance.paint(canvas, ('rays', skin.id), box, 0, min(dpr, 2), (
      c,
    ) {
      c.saveLayer(box, Paint());
      paintFill(c, skin.rays, box);
      // They fade out before the corners.
      c.drawRect(
        box,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = RadialGradient(
            radius: sqrt1_2,
            colors: const [Colors.black, Colors.transparent],
            stops: const [.1, .62],
          ).createShader(box),
      );
      c.restore();
    });
  }

  @override
  bool shouldRepaint(_RaysPainter old) => old.skin != skin;
}

class _Score extends StatelessWidget {
  const _Score(this.result);
  final RoundResult result;
  @override
  Widget build(BuildContext context) {
    final m = context.metrics, r = m.r, p = context.skin.palette;
    Widget side(Mark k) => Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Txt.small(result.players[k]!.name, color: p.dim, ellipsis: true),
          Txt.title(
            '${result.scores[k]}',
            size: m.shortResult ? 2.2 : 2.8,
            line: 1,
            color: p.mark(k),
          ),
        ],
      ),
    );
    return Panel(
      padding: m.landscape
          ? EdgeInsets.fromLTRB(r(1.1), r(.7), r(1.1), r(.8))
          : m.shortResult
          ? EdgeInsets.fromLTRB(r(1.1), r(.6), r(1.1), r(.8))
          : EdgeInsets.fromLTRB(r(1.1), r(.95), r(1.1), r(1.1)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          side(Mark.x),
          const Txt.title(':', size: 2, line: 1.3),
          side(Mark.o),
        ],
      ),
    );
  }
}
