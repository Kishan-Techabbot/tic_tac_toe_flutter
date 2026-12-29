import 'package:flutter/material.dart';

import '../../art/vector.dart';
import '../../theme/raster.dart';
import '../../theme/skin.dart';
import '../../theme/surface.dart';
import '../effects/anim.dart';
import 'art_widgets.dart';
import 'dress.dart';
import 'text.dart';

/// The game's emblem and lettering.
class Logo extends StatelessWidget {
  const Logo({
    super.key,
    this.iconWidth,
    required this.titleSize,
    this.gap = .3,
    this.intro = false,
  });

  /// Pixels. Without a width the emblem is left out.
  final double? iconWidth;
  final double titleSize, gap;

  /// Plays the splash entrance.
  final bool intro;

  @override
  Widget build(BuildContext context) {
    final art = context.art.logo;
    return Semantics(
      header: true,
      label: 'Tic Tac Toe',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (iconWidth != null) ...[
            SizedBox(
              width: iconWidth,
              height: iconWidth! / art.ratio,
              child: intro ? _IntroEmblem(art) : ArtBox(art),
            ),
            SizedBox(height: context.r(gap)),
          ],
          _Lettering(titleSize, intro),
        ],
      ),
    );
  }
}

class _Lettering extends StatelessWidget {
  const _Lettering(this.size, this.intro);
  final double size;
  final bool intro;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin, logo = skin.logo, em = size * logo.scale;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, word) in const ['TIC', 'TAC', 'TOE'].indexed) ...[
          if (i > 0) SizedBox(width: logo.gap * size),
          Anim.from(
            Pose(dy: context.r(1.4), sx: .5, sy: .5, opacity: 0),
            duration: 500,
            delay: 1400 + i * 120,
            enabled: intro,
            child: Pose(rot: logo.tilt[i]).apply(
              Transform.translate(
                offset: Offset(0, logo.lift[i] * em),
                child: _Word(word, i, em, logo, ('logo', skin.id, i, em)),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Word extends StatelessWidget {
  const _Word(this.text, this.index, this.em, this.logo, this.id);
  final String text;
  final int index;
  final double em;
  final LogoTone logo;
  final Object id;

  @override
  Widget build(BuildContext context) {
    final style = letters(
      size: em,
      color: logo.colors?[index] ?? Colors.white,
      font: context.skin.font,
      weight: FontWeight.w400,
      line: 1,
    );
    final measured = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: TextScaler.noScaling,
    )..layout();
    final size = (logo.padding * em).inflateSize(measured.size);
    measured.dispose();
    return CustomPaint(
      size: size,
      painter: _WordPainter(
        this,
        style,
        MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _WordPainter extends CustomPainter {
  _WordPainter(this.word, this.style, this.dpr);
  final _Word word;
  final TextStyle style;
  final double dpr;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size,
        logo = word.logo,
        shades = logo.shades(word.em),
        margin = word.em * .6 + 30;
    RasterCache.instance.paint(canvas, word.id, box, margin, dpr * 1.05, (c) {
      final ramp = logo.ramp;
      final filled = ramp == null
          ? style.copyWith(shadows: letterShadows(shades))
          : TextStyle(
              fontFamily: style.fontFamily,
              fontSize: style.fontSize,
              height: 1,
              leadingDistribution: style.leadingDistribution,
              fontWeight: style.fontWeight,
              letterSpacing: 0,
              foreground: Paint()..shader = shaderOf(ramp, size),
            );
      final text = TextPainter(
        text: TextSpan(text: word.text, style: filled),
        textDirection: TextDirection.ltr,
      )..layout();
      paintSilhouette(
        c,
        box.inflate(margin),
        ramp == null ? const [] : shades,
        (c) => text.paint(c, (logo.padding * word.em).topLeft),
      );
      text.dispose();
    });
  }

  @override
  bool shouldRepaint(_WordPainter old) =>
      old.word.id != word.id || old.dpr != dpr;
}

/// Three rings drop in one by one, a line strikes through them, and the emblem thumps.
class _IntroEmblem extends StatefulWidget {
  const _IntroEmblem(this.art);
  final Art art;
  @override
  State<_IntroEmblem> createState() => _IntroEmblemState();
}

class _IntroEmblemState extends State<_IntroEmblem>
    with SingleTickerProviderStateMixin {
  static const _length = 1950;
  static const _drop = Frames([
    (0, Pose(dy: -160, sx: .5, sy: .5, rot: -120, opacity: 0)),
    (.65, Pose(dy: 8, sx: 1.06, sy: .92)),
    (1, Pose.rest),
  ]);
  static const _thump = Frames([
    (0, Pose.rest),
    (.3, Pose(sx: 1.09, sy: 1.09)),
    (1, Pose.rest),
  ]);
  late final _c = AnimationController(vsync: this, duration: ms(_length));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    MediaQuery.disableAnimationsOf(context) ? _c.value = 1 : _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, _) {
      final now = _c.value * _length;
      return _thump
          .at(((now - 1450) / 500).clamp(0, 1), popCurve)
          .apply(
            CustomPaint(
              size: Size.infinite,
              painter: _EmblemPainter(widget.art, now),
            ),
          );
    },
  );

  static Tweak? pose(ArtNode n, double now) {
    final ring = n.part.index - Part.ring0.index;
    if (ring >= 0 && ring < 3) {
      final p = _drop.at(
        ((now - 150 - ring * 200) / 600).clamp(0, 1),
        outCurve,
      );
      return Tweak(
        opacity: p.opacity.clamp(0, 1),
        move: (c, b) => c
          ..translate(b.center.dx, b.center.dy + p.dy)
          ..scale(p.sx, p.sy)
          ..rotate(p.rot * 0.017453292519943295)
          ..translate(-b.center.dx, -b.center.dy),
      );
    }
    if (n.part != Part.strike) return null;
    final t = ((now - 1080) / 420).clamp(0.0, 1.0);
    if (t == 0) return Tweak.hidden;
    final (seen, opacity) = drawnLong(t, const Cubic(.7, 0, .3, 1));
    return Tweak(draw: seen, opacity: opacity);
  }
}

class _EmblemPainter extends CustomPainter {
  _EmblemPainter(this.art, this.now);
  final Art art;
  final double now;
  @override
  void paint(Canvas canvas, Size size) => paintArt(
    canvas,
    art,
    Offset.zero & size,
    animate: (n) => _IntroEmblemState.pose(n, now),
  );
  @override
  bool shouldRepaint(_EmblemPainter old) => old.now != now || old.art != art;
}
