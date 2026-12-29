import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../art/worlds/art.dart';
import '../../art/worlds/icons.dart';
import '../../model/world.dart';
import '../../theme/skin.dart';
import '../../theme/surface.dart';
import '../../view_model/portal_view_model.dart';
import '../../view_model/save_view_model.dart';
import '../scene/scene_view.dart';
import '../widgets/art_widgets.dart';
import '../widgets/controls.dart';
import '../widgets/dress.dart';
import '../widgets/layout.dart';
import '../widgets/paint_box.dart';
import '../widgets/text.dart';

class WorldsScreen extends ConsumerWidget {
  const WorldsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.metrics, r = m.r, active = ref.watch(worldIdProvider);
    return PageFrame(
      title: 'Worlds',
      child: CenteredScroll(
        top: true,
        padding: contentPadding(context, side: .6),
        builder: (context, room) {
          final rows = m.wide ? 3 : 6,
              row = max(r(13), (room.height - r(1) * (rows - 1)) / rows),
              height = m.wide ? min(row, r(34)) : row;
          final cards = [
            for (final id in WorldId.values)
              Lift(
                delay: 90 + id.index * 45,
                child: Press(
                  silent: true,
                  selected: id == active,
                  label: '${World.of(id).name}. ${World.of(id).tagline}',
                  onTap: (at) =>
                      ref.read(portalProvider.notifier).travel(id, at),
                  child: SizedBox(
                    height: height,
                    child: _WorldCard(id, id == active),
                  ),
                ),
              ),
          ];
          if (!m.wide) return Column(children: gapped(r(1), cards));
          return Column(
            children: gapped(r(1), [
              for (var i = 0; i < 6; i += 2)
                SizedBox(
                  height: row,
                  child: Row(
                    children: gapped(r(1), axis: Axis.horizontal, [
                      Expanded(child: cards[i]),
                      Expanded(child: cards[i + 1]),
                    ]),
                  ),
                ),
            ]),
          );
        },
      ),
    );
  }
}

class _WorldCard extends StatelessWidget {
  const _WorldCard(this.id, this.on);
  final WorldId id;
  final bool on;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics,
        r = m.r,
        skin = Skin.of(id, m.rem),
        style = skin.card,
        world = World.of(id);
    final frame = skin.look(
      ('card', on),
      () => Look(
        under: [
          Surface(
            corners: style.corners,
            shades: on ? style.picked : style.frame,
          ),
        ],
      ),
    );
    final label = skin.look(
      'card-label',
      () => Look(
        under: [
          Surface(fills: [style.label]),
        ],
      ),
    );
    final chip = skin.look('card-chip', () => style.chip);
    TextStyle text(
      double size, {
      FontWeight weight = FontWeight.w600,
      Tone tone = const Tone(Colors.white),
      String font = bodyFont,
      double line = 1.25,
    }) => letters(
      size: r(size),
      color: Colors.white,
      weight: weight,
      tone: tone,
      font: font,
      line: line,
    );
    return LookBox(
      frame,
      child: ClipPath(
        clipper: _CardClip(style.corners),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // A hair larger than the card, so no seam shows inside the frame.
            Positioned(
              left: -1,
              top: -1,
              right: -1,
              bottom: -1,
              child: SceneView(id, still: true),
            ),
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, box) {
                  final width = m.wide
                      ? min(.74 * box.maxHeight, .62 * box.maxWidth)
                      : min(.46 * box.maxWidth, r(11.5));
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: box.maxWidth / 2 - width / 2,
                        top: box.maxHeight * .43 - width / 2,
                        width: width,
                        height: width,
                        child: Transform.rotate(
                          angle: -5 * pi / 180,
                          child: ClipRect(
                            clipBehavior: style.spills
                                ? Clip.none
                                : Clip.hardEdge,
                            child: ArtBox(artOf(id).mini),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: LookBox(
                label,
                padding: EdgeInsets.fromLTRB(r(1.1), r(2.4), r(1.1), r(.9)),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            world.name,
                            style: text(
                              style.nameSize,
                              weight: FontWeight.w400,
                              tone: style.name,
                              font: style.font,
                              line: 1.05,
                            ),
                          ),
                          Text(world.tagline, style: text(.82)),
                        ],
                      ),
                    ),
                    SizedBox(width: r(1)),
                    LookBox(
                      chip,
                      padding: EdgeInsets.symmetric(
                        vertical: r(.45),
                        horizontal: r(1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (on) ...[
                            SkinIcon(
                              Glyph.check,
                              size: 1.1,
                              ink: skin.icon.copyWith(
                                color: style.chipTone.color,
                                lineWidth: 4,
                              ),
                            ),
                            SizedBox(width: r(.3)),
                          ],
                          Text(
                            on ? 'Playing' : 'Travel',
                            style: text(
                              1,
                              weight: FontWeight.w800,
                              tone: style.chipTone,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardClip extends CustomClipper<Path> {
  _CardClip(this.corners);
  final Corners corners;
  @override
  Path getClip(Size size) =>
      Path()..addRRect(corners.on(Offset.zero & size).inflate(.5));
  @override
  bool shouldReclip(_CardClip old) => old.corners != corners;
}
