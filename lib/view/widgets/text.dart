import 'dart:math';

import 'package:flutter/material.dart';

import '../../theme/skin.dart';
import '../../theme/surface.dart';
import 'dress.dart';

const bodyFont = 'Baloo 2';

/// Shades listed top first, as letter shadows.
List<Shadow> letterShadows(List<Shade> shades) => [
  for (final s in shades.reversed)
    // Flutter turns a radius into a blur of radius * 0.57735 + 0.5; undo that to get the exact softness.
    Shadow(
      color: s.color,
      offset: Offset(s.x, s.y),
      blurRadius: max(0, (s.blur / 2 - .5) / .57735),
    ),
];

TextStyle letters({
  required double size,
  required Color color,
  String font = bodyFont,
  FontWeight weight = FontWeight.w600,
  double line = 1.25,
  Tone? tone,
}) => TextStyle(
  fontFamily: font,
  fontSize: size,
  height: line,
  leadingDistribution: TextLeadingDistribution.even,
  fontWeight: weight,
  color: tone?.color ?? color,
  letterSpacing: tone == null || tone.spacing == 0 ? 0 : tone.spacing * size,
  shadows: tone == null || tone.shades.isEmpty
      ? null
      : letterShadows(tone.shades),
  decoration: TextDecoration.none,
);

/// Body text. [size] in rems.
class Txt extends StatelessWidget {
  const Txt(
    this.text, {
    super.key,
    this.size = 1,
    this.color,
    this.weight = FontWeight.w600,
    this.line = 1.25,
    this.align,
    this.tone,
    this.ellipsis = false,
  }) : _title = false,
       px = null;

  /// Quiet small print.
  const Txt.small(
    this.text, {
    super.key,
    this.size = .82,
    this.color,
    this.weight = FontWeight.w600,
    this.line = 1.25,
    this.align,
    this.tone,
    this.ellipsis = false,
  }) : _title = false,
       px = null;

  /// Lettering in the world's own font. [px] overrides [size].
  const Txt.title(
    this.text, {
    super.key,
    this.size = 1,
    this.px,
    this.color,
    this.line = 1.05,
    this.align,
    this.tone,
    this.ellipsis = false,
  }) : _title = true,
       weight = FontWeight.w400;

  final String text;
  final double size, line;
  final double? px;
  final Color? color;
  final FontWeight weight;
  final TextAlign? align;
  final Tone? tone;
  final bool ellipsis, _title;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Text(
      text,
      textAlign: align,
      maxLines: ellipsis ? 1 : null,
      softWrap: ellipsis ? false : null,
      overflow: ellipsis ? TextOverflow.ellipsis : null,
      style: letters(
        size: px ?? context.r(size),
        color: color ?? skin.palette.ink,
        font: _title ? skin.font : bodyFont,
        weight: weight,
        line: line,
        tone: tone,
      ),
    );
  }
}
