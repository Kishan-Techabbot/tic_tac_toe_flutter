import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../art/worlds/icons.dart';
import '../../model/game.dart';
import '../../model/world.dart';
import '../../theme/skin.dart';
import '../../view_model/match_view_model.dart';
import '../../view_model/navigation_view_model.dart';
import '../../view_model/save_view_model.dart';
import '../../view_model/screen_view_models.dart';
import '../../view_model/timers.dart';
import '../effects/anim.dart';
import '../effects/effects.dart';
import '../widgets/art_widgets.dart';
import '../widgets/board_view.dart';
import '../widgets/controls.dart';
import '../widgets/dress.dart';
import '../widgets/layout.dart';
import '../widgets/paint_box.dart';
import '../widgets/text.dart';
import 'home_screen.dart' show tilted;

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key, required this.visit});
  final Visit visit;
  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  final _board = GlobalKey(), _timers = Timers();

  /// Degrees the board leans towards the last mark.
  Offset _lean = Offset.zero;

  @override
  void dispose() {
    _timers.cancel();
    super.dispose();
  }

  void _burst(
    int cell,
    int count,
    double power,
    List<int> colors, [
    (double, double) size = (8, 20),
  ]) {
    final box = _board.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final at = BoardView.centerOf(cell);
    ref
        .read(effectsProvider)
        .burst(
          box.localToGlobal(
            Offset(at.dx * box.size.width, at.dy * box.size.height),
          ),
          count: count,
          power: power,
          colors: colors,
          size: size,
        );
  }

  /// Sparks and board motion that follow what happened in the match.
  void _react(MatchState? old, MatchState now) {
    if (old == null) return;
    final skin = context.skin, spark = ref.read(worldProvider).spark;
    if (now.game.moves.length == old.game.moves.length + 1) {
      final move = now.game.moves.last;
      _burst(
        move.index,
        12,
        230,
        [skin.palette.mark(move.mark).toARGB32(), spark],
        (6, 16),
      );
      setState(
        () =>
            _lean = Offset((1 - move.index ~/ 3) * 5, (move.index % 3 - 1) * 5),
      );
      _timers.after(170, () => setState(() => _lean = Offset.zero));
    }
    if (now.lit > old.lit) {
      _burst(now.game.line![now.lit - 1], 14, 260, [
        spark,
        skin.palette.mark(now.game.winner!).toARGB32(),
      ]);
    }
    if (now.defeat && !old.defeat) ref.read(effectsProvider).lament();
  }

  @override
  Widget build(BuildContext context) {
    final provider = matchProvider(widget.visit),
        s = ref.watch(provider),
        vm = ref.read(provider.notifier),
        m = context.metrics,
        r = m.r;
    ref.listen(provider, _react);
    final head = _Head(s, onPause: vm.openPause),
        turn = _Turn(s),
        x = _Plate(s, Mark.x),
        o = _Plate(s, Mark.o);
    final round = Txt(
      'Round ${s.round}',
      weight: FontWeight.w800,
      tone: context.skin.round,
    );
    Widget button(String label, Glyph g, VoidCallback onTap) => SkinButton(
      label,
      glyph: g,
      onTap: onTap,
      side: .6,
      size: m.tiny ? 1 : null,
      minHeight: m.flat ? 2.75 : null,
    );
    final restart = button('Restart', Glyph.restart, vm.restart),
        exit = button('Exit', Glyph.home, vm.askExit);

    final page = m.landscape
        ? Column(
            children: [
              head,
              SizedBox(height: m.gameGap),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _Side(
                        plate: x,
                        foot: Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: EdgeInsets.only(bottom: r(.6)),
                            child: turn,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: m.gameColumnGap),
                    SizedBox(width: m.stageWidth, child: _stage(s, vm)),
                    SizedBox(width: m.gameColumnGap),
                    Expanded(
                      child: _Side(
                        plate: o,
                        foot: Padding(
                          padding: EdgeInsets.only(bottom: r(.4)),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              restart,
                              SizedBox(height: r(m.flat ? .45 : .6)),
                              exit,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          )
        : Column(
            children: [
              head,
              SizedBox(height: m.gameGap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: x),
                    SizedBox(width: m.gameColumnGap),
                    Expanded(child: o),
                  ],
                ),
              ),
              SizedBox(height: m.gameGap),
              turn,
              SizedBox(height: m.gameGap),
              Expanded(child: _stage(s, vm)),
              SizedBox(height: m.gameGap),
              Row(
                children: [
                  Expanded(child: restart),
                  SizedBox(width: r(.7)),
                  round,
                  SizedBox(width: r(.7)),
                  Expanded(child: exit),
                ],
              ),
            ],
          );
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: m.gameWidth),
        child: page,
      ),
    );
  }

  static const _quake = Frames([
    (0, Pose.rest),
    (.15, Pose(dx: -9, dy: 4)),
    (.35, Pose(dx: 9, dy: -4)),
    (.55, Pose(dx: -9, dy: 4)),
    (.75, Pose(dx: 9, dy: -4)),
    (1, Pose.rest),
  ]);
  static const _settle = Frames([
    (0, Pose.rest),
    (.2, Pose(rot: -2)),
    (.4, Pose(rot: 2)),
    (.6, Pose(rot: -2)),
    (.8, Pose(rot: 2)),
    (1, Pose.rest),
  ]);

  Widget _stage(MatchState s, MatchViewModel vm) => LayoutBuilder(
    builder: (context, box) {
      final m = context.metrics,
          size = m.stageBoard(box.biggest),
          loss = lossMoves[context.world];
      Widget board = BoardView(
        key: _board,
        size: size,
        board: s.game.board,
        line: s.strike ? s.game.line : null,
        deal: s.deal,
        lit: s.isLit,
        dim: s.isDim,
        rejected: s.rejected,
        faded: s.standOff,
        compactDeco: m.landscape && context.world == WorldId.devil,
        onTap: vm.play,
      );
      if (loss != null) {
        board = Anim(
          frames: loss.$1,
          duration: loss.$2,
          curve: loss.$3,
          enabled: s.defeat,
          child: board,
        );
      }
      board = Anim(
        frames: _settle,
        duration: 800,
        curve: Curves.ease,
        enabled: s.standOff,
        child: board,
      );
      return Anim(
        frames: _quake,
        duration: 500,
        curve: Curves.ease,
        enabled: s.defeat,
        child: Center(
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: 'Game board',
            child: TweenAnimationBuilder(
              tween: Tween(begin: Offset.zero, end: _lean),
              duration: ms(MediaQuery.disableAnimationsOf(context) ? 0 : 350),
              curve: outCurve,
              child: board,
              builder: (_, lean, child) => Transform(
                alignment: Alignment.center,
                transform: tilted(lean.dx, lean.dy),
                child: child,
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// A side column in landscape: the plate in the middle, controls at the bottom.
/// Both columns give their foot the height of two buttons, so the plates stay level.
class _Side extends StatelessWidget {
  const _Side({required this.plate, required this.foot});
  final Widget plate, foot;
  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (_, box) => Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(width: box.maxWidth, child: plate),
              ),
            ),
          ),
        ),
        SizedBox(height: m.gameGap),
        SizedBox(
          width: double.infinity,
          height: m.r(m.flat ? 2 * 2.75 + .45 + .4 : 2 * 3.1 + .6 + .4),
          child: foot,
        ),
      ],
    );
  }
}

class _Head extends ConsumerWidget {
  const _Head(this.s, {required this.onPause});
  final MatchState s;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.metrics,
        r = m.r,
        skin = context.skin,
        d = s.setup.difficulty,
        color = s.versusCpu ? skin.palette.level(d) : skin.palette.accent;
    final title = Semantics(
      header: true,
      child: Txt.title(
        s.versusCpu ? 'Vs computer' : 'Vs friend',
        size: 1.35,
        tone: skin.headTitle,
      ),
    );
    final badge = LookBox(
      skin.badgeLook(color),
      padding: EdgeInsets.symmetric(vertical: r(.15), horizontal: r(.7)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SkinIcon(s.versusCpu ? d.glyph : Glyph.users, size: 1, color: color),
          SizedBox(width: r(.3)),
          Txt(
            s.versusCpu ? d.label : '2 players',
            size: .84,
            weight: FontWeight.w800,
            color: color,
          ),
        ],
      ),
    );
    return Row(
      children: [
        IconPress(Glyph.back, label: 'Leave match', onTap: () => goBack(ref)),
        Expanded(
          child: m.flat
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    title,
                    SizedBox(width: r(.8)),
                    badge,
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    title,
                    SizedBox(height: r(.25)),
                    badge,
                  ],
                ),
        ),
        IconPress(Glyph.pause, label: 'Pause', onTap: onPause),
      ],
    );
  }
}

/// A player's name, mark and score.
class _Plate extends StatelessWidget {
  const _Plate(this.s, this.mark);
  final MatchState s;
  final Mark mark;

  static const _nod = Frames([(0, Pose.rest), (1, Pose(dy: -3, rot: -4))]);
  static const _bump = Frames([
    (0, Pose.rest),
    (.4, Pose(sx: 1.7, sy: 1.7)),
    (1, Pose.rest),
  ]);

  @override
  Widget build(BuildContext context) {
    final m = context.metrics,
        r = m.r,
        skin = context.skin,
        me = s.players[mark]!,
        active = s.game.playing && s.game.turn == mark,
        winner = s.game.winner == mark,
        right = mark == Mark.o;
    final upright = m.landscape, score = s.shownScores[mark]!;
    final face = Anim(
      frames: _nod,
      duration: 1100,
      curve: Curves.easeInOut,
      count: -1,
      alternate: true,
      enabled: active,
      child: Avatar(
        me.avatar,
        size: m.plateAvatar,
        tone: right ? AvatarTone.o : AvatarTone.x,
      ),
    );
    final name = Txt(
      me.name,
      size: m.plateName / m.rem,
      weight: FontWeight.w800,
      ellipsis: true,
      align: upright ? TextAlign.center : null,
    );
    final info = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: upright
          ? CrossAxisAlignment.center
          : right
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        name,
        SizedBox(height: r(.1)),
        SizedBox.square(
          dimension: m.plateMark,
          child: Piece(mark, glow: skin.glowOnPlates),
        ),
      ],
    );
    final points = Anim(
      frames: _bump,
      duration: 500,
      enabled: s.shownScores != s.scores || score > 0,
      replay: score,
      child: Semantics(
        label: '${me.name} score $score',
        excludeSemantics: true,
        child: Txt.title(
          '$score',
          px: m.plateScore,
          line: 1,
          color: skin.scoreColor(mark),
        ),
      ),
    );
    final parts = upright
        ? [face, info, points]
        : [face, Expanded(child: info), points];
    final kind = winner
        ? PanelKind.plateWinner
        : active
        ? PanelKind.plateActive
        : PanelKind.plate;
    final padding = m.platePadding;
    return AnimatedOpacity(
      opacity: active || winner ? 1 : .82,
      duration: ms(300),
      curve: Curves.ease,
      child: AnimatedContainer(
        duration: ms(300),
        curve: popCurve,
        transformAlignment: Alignment.center,
        transform: active
            ? (Matrix4.translationValues(0, -3, 0)
                ..multiply(Matrix4.diagonal3Values(1.03, 1.03, 1)))
            : Matrix4.identity(),
        child: Panel(
          kind: kind,
          mark: skin.palette.mark(mark),
          padding: padding,
          child: upright
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: gapped(m.plateGap, parts),
                )
              : Row(
                  children: gapped(
                    m.plateGap,
                    axis: Axis.horizontal,
                    right ? parts.reversed.toList() : parts,
                  ),
                ),
        ),
      ),
    );
  }
}

/// Whose turn it is, or how the round ended.
class _Turn extends StatelessWidget {
  const _Turn(this.s);
  final MatchState s;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics,
        r = m.r,
        skin = context.skin,
        mark = s.bannerMark,
        tone = mark == null ? null : skin.turnTone(mark),
        color = skin.turnText(tone);
    return Center(
      heightFactor: 1,
      child: Anim.from(
        Pose(dy: r(-.7), sx: .8, sy: .8, opacity: 0),
        key: ValueKey((s.banner, s.deal, s.game.moves.length)),
        duration: 340,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: r(2.2)),
          child: LookBox(
            skin.turnLook(tone),
            padding: EdgeInsets.symmetric(
              vertical: r(.3),
              horizontal: r(m.landscape ? 1 : 1.3),
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Semantics(
                liveRegion: true,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: gapped(r(.28), axis: Axis.horizontal, [
                    Flexible(
                      child: Txt(
                        s.banner,
                        size: m.landscape ? .95 : 1.05,
                        weight: FontWeight.w800,
                        color: color,
                        align: TextAlign.center,
                      ),
                    ),
                    if (s.cpuTurn)
                      for (var i = 0; i < 3; i++)
                        Anim(
                          frames: Frames([
                            (0, Pose.rest),
                            (.4, Pose(dy: r(-.35))),
                            (1, Pose.rest),
                          ]),
                          duration: 900,
                          delay: i * 150,
                          curve: Curves.ease,
                          count: -1,
                          child: Container(
                            width: r(.38),
                            height: r(.38),
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
