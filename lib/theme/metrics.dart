import 'dart:math';

import 'package:flutter/widgets.dart';

/// Every size that depends on the screen. One rem scales the whole interface
/// between a 320 px phone and a large tablet; the shape of the screen picks the layout.
class Metrics {
  /// [banner] is the height an ad takes from the bottom of the screen.
  Metrics(this.size, EdgeInsets safe, {double banner = 0})
    : safe = safe + EdgeInsets.only(bottom: banner),
      _free = size.height - banner,
      rem = (11.4 + 1.15 * size.shortestSide / 100).clamp(14, 22).toDouble();
  final Size size;
  final EdgeInsets safe;
  final double rem, _free;
  double r(double rems) => rems * rem;

  double get w => size.width;
  double get h => size.height;

  /* ---------- screen shapes ---------- */
  late final bool landscape = w > h;
  late final bool portrait = !landscape;

  /// Phone on its side: everything vertical is compact.
  late final bool flat = landscape && _free <= 500;
  late final bool short = portrait && _free <= 620;
  late final bool tiny = w <= 359;
  late final bool tabletPortrait = portrait && w >= 600;

  /// Room for cards side by side.
  late final bool wide = w >= 680;
  late final bool large = w >= 1000 && h >= 700;
  late final bool tall = portrait && w <= 599 && _free >= 740;
  late final bool shortResult = portrait && h <= 700;

  /* ---------- pages ---------- */
  late final EdgeInsets page =
      safe +
      (large
          ? EdgeInsets.symmetric(vertical: r(1.2), horizontal: r(2.4))
          : EdgeInsets.fromLTRB(
              r(tabletPortrait ? 2 : .9),
              r(.6),
              r(tabletPortrait ? 2 : .9),
              r(.7),
            ));
  late final double contentWidth = r(wide ? 52 : 44);

  /* ---------- home ---------- */
  late final double homeWidth = r(
    landscape
        ? 74
        : tabletPortrait
        ? 36
        : 34,
  );
  late final double homeGap = r(
    large
        ? 1.1
        : flat
        ? .35
        : landscape
        ? .5
        : tabletPortrait
        ? .9
        : short
        ? .4
        : .55,
  );
  late final double homeColumnGap = r(
    large
        ? 2.6
        : flat
        ? 1.2
        : 1.6,
  );
  late final double playOverlap = r(short ? 1 : 1.3);
  late final bool showLogoIcon = !short && !flat;
  late final double logoIcon = r(
    large
        ? 13
        : tabletPortrait
        ? 11
        : 9,
  );
  double logoTitle({required bool compact}) {
    if (large) return r(compact ? 3.7 : 4.4);
    if (flat) return r(2.3);
    if (tabletPortrait) return r(4);
    return _titleClamp;
  }

  /// The title where the home rules do not reach, as in the About dialog.
  late final double plainLogoTitle = flat ? r(2.3) : _titleClamp;
  late final double _titleClamp = (.115 * size.shortestSide)
      .clamp(r(2.35), r(3.5))
      .toDouble();
  late final double splashIcon = min(.74 * size.shortestSide, r(30));
  late final double splashTitle = (.145 * size.shortestSide)
      .clamp(r(2.8), r(6))
      .toDouble();
  double heroBoard(Size hero) => landscape
      ? [.8 * hero.width, .9 * hero.height, r(32)].reduce(min)
      : tabletPortrait
      ? [.8 * hero.width, .94 * hero.height, r(30)].reduce(min)
      : [.74 * hero.width, .96 * hero.height, r(25)].reduce(min);
  late final EdgeInsets profilePadding = EdgeInsets.fromLTRB(
    r(.6),
    r(
      short
          ? .3
          : flat
          ? .25
          : .5,
    ),
    r(.9),
    r(
      short
          ? .35
          : flat
          ? .3
          : .55,
    ),
  );
  late final double playHeight = r(
    flat
        ? 3.2
        : short
        ? 3.8
        : 4.3,
  );
  late final double playText = r(flat ? 1.6 : 2.1);
  late final double playIcon = r(flat ? 1.7 : 2.3);

  /* ---------- game ---------- */
  late final double gameWidth = r(landscape ? 82 : 42);
  late final double gameGap = r(
    landscape
        ? .5
        : tall
        ? .95
        : tabletPortrait
        ? 1
        : .6,
  );
  late final double gameColumnGap = r(
    landscape
        ? 1.2
        : tall
        ? .7
        : tabletPortrait
        ? 1
        : .6,
  );
  double get stageWidth => max(
    0,
    [
      .56 * w,
      h - r(flat ? 4.8 : 6.2) - safe.vertical,
      if (!flat) w - r(26.6) - safe.horizontal,
    ].reduce(min),
  );
  double stageBoard(Size stage) => landscape
      ? min(.95 * stage.width, .93 * stage.height)
      : [.97 * stage.width, .95 * stage.height, r(39)].reduce(min);

  late final EdgeInsets platePadding = () {
    if (large) return EdgeInsets.fromLTRB(r(.7), r(1.6), r(.7), r(1.7));
    if (flat) return EdgeInsets.all(r(.6));
    if (landscape) return EdgeInsets.fromLTRB(r(.8), r(1), r(.8), r(1.1));
    if (tabletPortrait) return EdgeInsets.fromLTRB(r(.8), r(.8), r(1.1), r(.9));
    final (left, right) = tiny ? (.45, .55) : (.55, .7);
    return EdgeInsets.fromLTRB(
      r(left),
      r(tall ? .75 : .5),
      r(right),
      r(tall ? .85 : .55),
    );
  }();
  late final double plateGap = r(
    large
        ? .8
        : flat
        ? .25
        : landscape
        ? .45
        : tiny
        ? .4
        : .55,
  );
  late final double plateAvatar = r(
    large
        ? 7.5
        : flat
        ? 3.1
        : landscape
        ? 4.4
        : tabletPortrait
        ? 4.2
        : tall
        ? 3.3
        : 2.9,
  );
  late final double plateName = r(
    large
        ? 1.12
        : tabletPortrait
        ? 1.2
        : .98,
  );
  late final double plateMark = r(large ? 2.2 : 1.35);
  late final double plateScore = r(
    large
        ? 4
        : flat
        ? 1.9
        : landscape || tabletPortrait
        ? 2.6
        : tall
        ? 2.2
        : 1.9,
  );

  /* ---------- result ---------- */
  late final double resultGap = r(
    landscape
        ? .4
        : shortResult
        ? .35
        : .55,
  );
  late final double heroPortrait = r(
    shortResult
        ? 6
        : landscape
        ? 7
        : 8.6,
  );
  late final double pairPortrait = r(shortResult ? 4.8 : 6);
  late final double ribbonText = r(
    shortResult
        ? 2.1
        : landscape
        ? 1.9
        : 2.5,
  );
  late final double ribbonSide = r(landscape ? 1.4 : 2.4);
}
