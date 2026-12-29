import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../art/worlds/icons.dart';
import '../../model/rival.dart';
import '../../model/save_data.dart';
import '../../theme/surface.dart';
import '../../view_model/save_view_model.dart';
import '../widgets/art_widgets.dart';
import '../widgets/controls.dart';
import '../widgets/dress.dart';
import '../widgets/layout.dart';
import '../widgets/paint_box.dart';
import '../widgets/text.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.metrics,
        r = m.r,
        p = context.skin.palette,
        s = ref.watch(saveProvider.select((s) => s.stats)),
        all = s.overall;
    Widget fact(Glyph g, int n, String label) => Row(
      children: [
        SkinIcon(g, size: 1.9),
        SizedBox(width: r(.7)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Txt.title('$n', size: 1.5, line: 1), Txt.small(label)],
          ),
        ),
      ],
    );
    Widget tally(String label, int n, Color c) => Expanded(
      child: Panel(
        padding: EdgeInsets.all(r(.7)),
        child: Center(
          heightFactor: 1,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Txt.title('$n', size: 2, line: 1, color: c),
              Txt.small(label),
            ],
          ),
        ),
      ),
    );
    return PageFrame(
      title: 'Your record',
      child: CenteredScroll(
        top: true,
        padding: contentPadding(context),
        builder: (context, _) => Column(
          children: gapped(r(.8), [
            Panel(
              padding: EdgeInsets.all(r(1)),
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: r(m.tiny ? 8.6 : 10),
                    child: CustomPaint(
                      painter: _RingPainter(
                        all,
                        [p.good, p.accent, p.bad],
                        context.skin.ringTrack,
                        context.skin.ringGlow,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Txt.title('${all.winRate}%', size: 2.2, line: 1),
                            const Txt.small('win rate'),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: r(1.1)),
                  Expanded(
                    child: Column(
                      children: gapped(r(.7), [
                        fact(Glyph.flame, s.streak, 'win streak'),
                        fact(Glyph.crown, s.bestStreak, 'best streak'),
                        fact(Glyph.gamepad, s.games, 'total games'),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: gapped(r(.65), axis: Axis.horizontal, [
                tally('Wins', all.wins, p.good),
                tally('Draws', all.draws, p.accent),
                tally('Losses', all.losses, p.bad),
              ]),
            ),
            Panel(
              padding: EdgeInsets.all(r(1)),
              child: Column(
                children: gapped(r(.95), [
                  for (final d in Difficulty.values)
                    _Split(
                      Avatar(d.name, size: r(3.2)),
                      d.label,
                      _line(s.of(d)),
                      s.of(d),
                    ),
                  _Split(
                    SizedBox(
                      width: r(3.2),
                      child: const Center(
                        heightFactor: 1,
                        child: SkinIcon(Glyph.users, size: 2.2),
                      ),
                    ),
                    'Friend matches',
                    "${s.friendGames} played. These don't affect your win rate.",
                  ),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  static String _line(Tally t) => t.total == 0
      ? 'Not played yet'
      : '${t.wins} won, ${t.losses} lost, ${t.draws} drawn';
}

class _Split extends StatelessWidget {
  const _Split(this.lead, this.title, this.text, [this.tally]);
  final Widget lead;
  final String title, text;
  final Tally? tally;
  @override
  Widget build(BuildContext context) {
    final r = context.r, skin = context.skin, p = skin.palette, t = tally;
    return Row(
      children: [
        lead,
        SizedBox(width: r(.85)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: gapped(r(.15), [
              Txt(title, weight: FontWeight.w800),
              Txt.small(text, color: p.dim),
              if (t != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(skin.wellRadius),
                  child: Container(
                    height: r(.65),
                    color: skin.well,
                    child: Row(
                      children: gapped(2, axis: Axis.horizontal, [
                        for (final (n, c) in [
                          (t.wins, p.good),
                          (t.draws, p.accent),
                          (t.losses, p.bad),
                        ])
                          if (n > 0)
                            Expanded(
                              flex: n,
                              child: ColoredBox(
                                color: c,
                                child: const SizedBox.expand(),
                              ),
                            ),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      ],
    );
  }
}

/// Wins, draws and losses as one ring.
class _RingPainter extends CustomPainter {
  _RingPainter(this.tally, this.colors, this.track, this.glow);
  final Tally tally;
  final List<Color> colors;
  final Color track;
  final Shade? glow;

  @override
  void paint(Canvas canvas, Size size) {
    const radius = 52.0, length = 2 * pi * radius;
    final circle = Rect.fromCircle(
      center: const Offset(70, 70),
      radius: radius,
    );
    Paint line(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 15;
    canvas
      ..save()
      ..scale(size.width / 140)
      ..drawOval(circle, line(track));
    var at = 0.0;
    for (final (i, n) in [tally.wins, tally.draws, tally.losses].indexed) {
      if (n == 0) continue;
      final part = n / tally.total * length,
          start = -pi / 2 + at / radius,
          sweep = max(0.0, part - 3) / radius;
      paintSilhouette(
        canvas,
        circle.inflate(20),
        [if (glow != null) glow!],
        (c) => c.drawArc(circle, start, sweep, false, line(colors[i])),
      );
      at += part;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.tally != tally || old.track != track;
}
