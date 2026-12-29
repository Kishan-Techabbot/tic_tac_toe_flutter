import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../art/worlds/icons.dart';
import '../../model/world.dart';
import '../../theme/skin.dart';
import '../../view_model/navigation_view_model.dart';
import '../../view_model/save_view_model.dart';
import '../../view_model/screen_view_models.dart';
import '../effects/anim.dart';
import '../widgets/art_widgets.dart';
import '../widgets/board_view.dart';
import '../widgets/controls.dart';
import '../widgets/dress.dart';
import '../widgets/layout.dart';
import '../widgets/logo.dart';
import '../widgets/paint_box.dart';
import '../widgets/text.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.metrics, r = m.r, gap = m.homeGap;
    final logo = Logo(
      iconWidth: m.showLogoIcon ? m.logoIcon : null,
      titleSize: m.logoTitle(compact: context.world == WorldId.beach),
    );
    final page = m.landscape
        ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              _SideBySide(
                gap: m.homeColumnGap,
                hero: const _HeroBoard(),
                side: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: gapped(gap, [
                    logo,
                    const _Profile(),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: r(.3)),
                      child: const _Play(),
                    ),
                  ]),
                ),
              ),
              SizedBox(height: gap + r(.1)),
              SizedBox(width: r(24), child: const _Dock()),
            ],
          )
        : Column(
            children: [
              const _Profile(),
              SizedBox(height: gap),
              logo,
              SizedBox(height: gap + r(.3)),
              Expanded(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: r(5.7)),
                  child: const _HeroBoard(),
                ),
              ),
              SizedBox(height: gap),
              Overlap(by: m.playOverlap, child: const _Play()),
              SizedBox(height: gap + r(.1)),
              const _Dock(),
            ],
          );
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: m.homeWidth),
        child: page,
      ),
    );
  }
}

/// The board on the left takes its height from the column on the right.
class _SideBySide extends StatelessWidget {
  const _SideBySide({
    required this.gap,
    required this.hero,
    required this.side,
  });
  final double gap;
  final Widget hero, side;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final left = (box.maxWidth - gap) / 2.05;
      return Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(left: left + gap),
            child: side,
          ),
          Positioned(left: 0, top: 0, bottom: 0, width: left, child: hero),
        ],
      );
    },
  );
}

class _Profile extends ConsumerWidget {
  const _Profile();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.r, me = ref.watch(saveProvider.select((s) => s.profile));
    return Press(
      onTap: (_) => ref.go(Place.profile),
      label: 'Edit profile, ${me.name}',
      child: Panel(
        padding: context.metrics.profilePadding,
        child: Row(
          children: [
            Avatar(me.avatar, size: r(3.2)),
            SizedBox(width: r(.9)),
            Expanded(
              child: Txt(me.name, weight: FontWeight.w800, ellipsis: true),
            ),
            SizedBox(width: r(.9)),
            const SkinIcon(Glyph.pencil, size: 1.4),
          ],
        ),
      ),
    );
  }
}

/// A board that floats and plays by itself.
class _HeroBoard extends ConsumerWidget {
  const _HeroBoard();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(demoProvider),
        line = ref.read(demoProvider.notifier).showsLine ? game.line : null;
    return LayoutBuilder(
      builder: (context, box) {
        final size = max(0.0, context.metrics.heroBoard(box.biggest));
        return ExcludeSemantics(
          child: Center(
            child: _Float(
              size: size,
              child: RepaintBoundary(
                child: BoardView(size: size, board: game.board, line: line),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Float extends StatefulWidget {
  const _Float({required this.size, required this.child});
  final double size;
  final Widget child;
  @override
  State<_Float> createState() => _FloatState();
}

class _FloatState extends State<_Float> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: ms(5000));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context)
        ? _c.stop()
        : _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (_, child) {
      final t = Curves.easeInOut.transform(_c.value);
      return Transform(
        alignment: Alignment.center,
        transform: tilted(
          10 - 4 * t,
          -7 + 14 * t,
          dy: widget.size * (-.015 + .03 * t),
        ),
        child: child,
      );
    },
  );
}

/// Leaning in space, seen from 1000 pixels away. Degrees.
Matrix4 tilted(double x, double y, {double dy = 0}) => Matrix4.identity()
  ..setEntry(3, 2, -.001)
  ..rotateX(x * pi / 180)
  ..rotateY(y * pi / 180)
  ..multiply(Matrix4.translationValues(0, dy, 0));

class _Play extends ConsumerWidget {
  const _Play();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.metrics,
        r = m.r,
        skin = context.skin,
        tone = skin.buttonText(ButtonKind.play),
        rival = ref.watch(playLabelProvider);
    return Center(
      heightFactor: 1,
      child: Anim(
        frames: const Frames([
          (0, Pose.rest),
          (.5, Pose(sx: 1.045, sy: 1.045)),
          (1, Pose.rest),
        ]),
        duration: 2200,
        curve: Curves.easeInOut,
        count: -1,
        child: Press(
          onTap: (_) => ref.read(navigationProvider.notifier).quickPlay(),
          label: 'Play $rival',
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: r(13.5),
              minHeight: m.playHeight,
            ),
            child: LookBox(
              skin.buttonLook(ButtonKind.play),
              padding: EdgeInsets.fromLTRB(r(1.8), r(.45), r(1.8), r(.55)),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SkinIcon(
                      Glyph.play,
                      size: m.playIcon / m.rem,
                      ink: skin.buttonIcon(ButtonKind.play),
                    ),
                    SizedBox(width: r(.8)),
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Txt.title('Play', px: m.playText, tone: tone),
                          if (context.world == WorldId.devil)
                            SizedBox(height: r(.3)),
                          Txt.small(
                            rival,
                            weight: FontWeight.w700,
                            line: 1.1,
                            tone: Tone(tone.color, tone.shades),
                            ellipsis: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Dock extends ConsumerWidget {
  const _Dock();
  static const _items = [
    (Place.modes, Glyph.gamepad, 'Modes'),
    (Place.worlds, Glyph.palette, 'Themes'),
    (Place.settings, Glyph.gear, 'Settings'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.metrics, r = m.r, skin = context.skin;
    return Row(
      children: [
        for (final (i, (place, glyph, label)) in _items.indexed)
          Expanded(
            child: Lift(
              delay: 90 + i * 45,
              child: Press(
                onTap: (_) => ref.go(place),
                label: label,
                builder: (sink) {
                  final token = Padding(
                    padding: m.flat
                        ? EdgeInsets.symmetric(
                            vertical: r(.35),
                            horizontal: r(.5),
                          )
                        : skin.tokenMargin,
                    child: sink(
                      SizedBox.square(
                        dimension: m.flat ? r(2.3) : skin.tokenSize,
                        child: LookBox(
                          skin.tokenLook(i),
                          child: Center(
                            child: SkinIcon(
                              glyph,
                              size: m.flat ? 1.3 : 1.75,
                              color: skin.tokenIcon,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                  final text = Txt(
                    label,
                    size: .84,
                    weight: context.world == WorldId.beach
                        ? FontWeight.w800
                        : FontWeight.w700,
                    tone: skin.dock,
                  );
                  return ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: m.flat
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [token, text],
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              token,
                              SizedBox(height: r(.2)),
                              text,
                            ],
                          ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}
