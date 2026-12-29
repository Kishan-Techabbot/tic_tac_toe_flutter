import 'package:flutter/material.dart';

import '../../theme/raster.dart';
import '../../theme/skin.dart';
import '../../theme/surface.dart';
import 'dress.dart';

/// Paints a [Look] behind and in front of its child, from cached pictures.
class LookBox extends StatelessWidget {
  const LookBox(
    this.look, {
    super.key,
    this.padding = EdgeInsets.zero,
    this.pulse,
    this.pulsePaint,
    this.child,
  });
  final Look look;
  final EdgeInsetsGeometry padding;

  /// Repaints with [pulsePaint] on every tick, for surfaces that glow by themselves.
  final Animation<double>? pulse;
  final Paint Function(double t)? pulsePaint;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return CustomPaint(
      painter: _LookPainter(look, dpr, false, pulse, pulsePaint),
      foregroundPainter: look.over.isEmpty
          ? null
          : _LookPainter(look, dpr, true, null, null),
      child: Padding(padding: padding, child: child ?? const SizedBox.expand()),
    );
  }
}

class _LookPainter extends CustomPainter {
  _LookPainter(this.look, this.dpr, this.over, this.pulse, this.pulsePaint)
    : super(repaint: pulse);
  final Look look;
  final double dpr;
  final bool over;
  final Animation<double>? pulse;
  final Paint Function(double t)? pulsePaint;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || (over ? look.over : look.under).isEmpty) return;
    final box = Offset.zero & size, t = pulse;
    RasterCache.instance.paint(
      canvas,
      (look, over),
      box,
      look.reach,
      dpr,
      (c) => over ? look.paintOver(c, box) : look.paintUnder(c, box),
      paint: t == null ? null : pulsePaint!(t.value),
    );
  }

  @override
  bool shouldRepaint(_LookPainter old) => old.look != look || old.dpr != dpr;
  @override
  bool? hitTest(Offset position) => null;
}

extension LookSlots on Skin {
  Look panelLook(PanelKind kind, [Color mark = Colors.transparent]) =>
      look(('panel', kind, mark), () => panel(kind, mark));
  Look buttonLook(ButtonKind k) => look(('button', k), () => button(k));
  Look get iconButtonLook => look('icon-button', () => iconButton);
  Look tokenLook(int i) => look(('token', i), () => tokens[i]);
  Look avatarLook(AvatarTone tone) =>
      look(('avatar', tone), () => avatar(tone));
  Look turnLook(Color? tone) => look(('turn', tone), () => turn(tone));
  Look badgeLook(Color level) => look(('badge', level), () => badge(level));
  Look pipLook(bool on, Color level) =>
      look(('pip', on, level), () => pip(on, level));
  Look get fieldLook => look('field', () => field);
  Look get medalLook => look('medal', () => medal);
  Look trackLook(bool on) => look(('track', on), () => switchTrack(on));
  Look knobLook(bool on) => look(('knob', on), () => switchKnob(on));
  Look get thumbLook => look('thumb', () => thumb);
  Look get boardLook => look('board', () => board);
  Look get trimLook => look('trim', () => boardTrim);
  Look cellLook(int i) => look(('cell', i), () => cell(i));
  Look get winCellLook => look('win-cell', () => winCell);
}

/// A plain panel with content.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    this.kind = PanelKind.plain,
    this.mark = Colors.transparent,
    required this.padding,
    required this.child,
  });
  final PanelKind kind;
  final Color mark;
  final EdgeInsets padding;
  final Widget child;
  @override
  Widget build(BuildContext context) => LookBox(
    context.skin.panelLook(kind, mark),
    padding: padding,
    child: child,
  );
}
