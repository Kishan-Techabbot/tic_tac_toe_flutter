import 'package:flutter/material.dart';

import '../art/vector.dart';
import '../model/game.dart';
import '../model/match.dart';
import '../model/rival.dart';
import '../model/world.dart';
import 'skins/beach.dart';
import 'skins/desert.dart';
import 'skins/devil.dart';
import 'skins/emoji.dart';
import 'skins/jungle.dart';
import 'skins/santa.dart';
import 'surface.dart';

class Palette {
  const Palette({
    required this.bg,
    required this.ink,
    required this.dim,
    required this.accent,
    required this.x,
    required this.o,
    required this.good,
    required this.bad,
    required this.easy,
    required this.medium,
    required this.hard,
  });
  final Color bg, ink, dim, accent, x, o, good, bad, easy, medium, hard;
  Color mark(Mark m) => m == Mark.x ? x : o;
  Color level(Difficulty d) => switch (d) {
    Difficulty.easy => easy,
    Difficulty.medium => medium,
    Difficulty.hard => hard,
  };
}

/// Text colour, shadows (top first) and letter spacing in ems.
class Tone {
  const Tone(this.color, [this.shades = const [], this.spacing = 0]);
  final Color? color;
  final List<Shade> shades;
  final double spacing;
}

enum ButtonKind { secondary, primary, play, danger }

enum PanelKind { plain, plate, plateActive, plateWinner, level, levelPicked }

enum AvatarTone { plain, x, o, picked }

/// A board that glows or flickers by itself.
enum BoardMotion { none, bulbs, smoulder }

/// The lettering of the TIC TAC TOE title. All lengths in ems.
class LogoTone {
  const LogoTone({
    this.ramp,
    this.colors,
    required this.shades,
    this.padding = EdgeInsets.zero,
    required this.tilt,
    required this.lift,
    this.gap = .24,
    this.scale = 1,
  });

  /// Fills the letters when set; [colors] per word otherwise.
  final Linear? ramp;
  final List<Color>? colors;
  final List<Shade> Function(double em) shades;
  final EdgeInsets padding;
  final List<double> tilt, lift;
  final double gap, scale;
}

/// An ornament pinned to the board, in shares of its size.
class Deco {
  const Deco(
    this.size, {
    this.left,
    this.right,
    this.top,
    this.bottom,
    this.turn = 0,
    this.scale = 1,
    this.flip = false,
  });
  final double size, turn, scale;
  final double? left, right, top, bottom;
  final bool flip;
}

/// A world's card on the Worlds screen. It looks the same whichever world is active.
class CardSkin {
  const CardSkin({
    required this.corners,
    required this.frame,
    required this.picked,
    required this.label,
    required this.font,
    required this.name,
    this.nameSize = 1.9,
    required this.chip,
    this.chipTone = const Tone(Colors.white),
    this.spills = false,
  });
  final Corners corners;
  final List<Shade> frame, picked;
  final Linear label;
  final String font;
  final Tone name, chipTone;
  final double nameSize;

  /// The little board's ornaments reach past its edge.
  final bool spills;
  final Look chip;
}

/// How one world looks. Every length is already in logical pixels for the given [rem].
abstract class Skin {
  Skin(this.rem);
  final double rem;

  static final _cache = <(WorldId, double), Skin>{};
  static Skin of(WorldId id, double rem) =>
      _cache[(id, rem)] ??= _make(id, rem);
  static Skin _make(WorldId id, double rem) => switch (id) {
    WorldId.jungle => JungleSkin(rem),
    WorldId.desert => DesertSkin(rem),
    WorldId.beach => BeachSkin(rem),
    WorldId.emoji => EmojiSkin(rem),
    WorldId.santa => SantaSkin(rem),
    WorldId.devil => DevilSkin(rem),
  };

  double r(double rems) => rems * rem;

  final _looks = <Object, Look>{};

  /// Builds a look once per [slot], so its picture can be reused.
  Look look(Object slot, Look Function() make) => _looks[slot] ??= make();

  WorldId get id;
  Palette get palette;
  String get font;

  /* ---------- text and icons ---------- */
  late final Tone title = makeTitle();
  Tone makeTitle();

  /// Titles that sit on the scene rather than on a panel.
  Tone get headTitle => title;
  Tone get dock;
  Tone get round;
  Tone get resultLine;
  Tone get versus;
  Tone buttonText(ButtonKind k);
  Tone ribbonText(Outcome o);
  LogoTone get logo;

  /// Colour of a plate's score; plain ink when null.
  Color? scoreColor(Mark m) => palette.mark(m);
  Color turnText(Color? tone) => palette.ink;
  Color turnTone(Mark m) => palette.mark(m);

  IconInk get icon;
  IconInk buttonIcon(ButtonKind k) => icon;
  Color? get tokenIcon => null;
  Color? get dangerIcon => null;
  Color? get medalIcon => null;

  /* ---------- surfaces ---------- */
  Look panel(PanelKind kind, Color mark);
  Look button(ButtonKind k);
  Look get iconButton;

  /// Menu tokens in dock order: modes, worlds, settings.
  List<Look> get tokens;
  double get tokenSize => r(3.2);
  EdgeInsets get tokenMargin => EdgeInsets.zero;

  double get avatarPadding => r(.2);
  Look avatar(AvatarTone tone);
  Look turn(Color? tone);
  Look badge(Color level);
  Look pip(bool on, Color level);
  Look get field;
  Look get medal;
  Color get ringTrack => well;
  Shade? get ringGlow => null;
  Color get well;
  double get wellRadius => r(1);
  Look switchTrack(bool on);
  Look switchKnob(bool on);
  Color get sliderFill => palette.accent;
  Color get sliderRest => rgba(0x00000088);
  Look get thumb;

  /* ---------- board ---------- */
  Look get board;
  Look get boardTrim;

  /// The trim lies over the cells.
  bool get trimOnTop => false;
  BoardMotion get boardMotion => BoardMotion.none;
  Look cell(int i);
  Look get winCell;
  double get dimCell => .45;
  double get dimSaturation => 1;

  /// Marks on the board, and on plates when [glowOnPlates].
  List<Shade> pieceGlow(Mark m);
  bool get glowOnPlates => false;
  List<Shade> get strikeGlow;

  /// The strike runs under the marks.
  bool get strikeBelow => false;
  List<Deco> decos({required bool compact});
  List<Shade> get decoShade;

  /* ---------- overlays ---------- */
  List<Fill> get backdrop;
  Look ribbon(Outcome o);

  /// Above and below its lettering.
  (double, double) get ribbonPadding => (r(.5), r(.6));
  Conic get rays;
  CardSkin get card;

  /* ---------- helpers ---------- */
  static Linear sheen(int top, double end) =>
      Linear([rgba(top), const Color(0x00ffffff)], stops: [0, end]);
  static Linear down(int a, int b) => Linear([rgb(a), rgb(b)]);

  /// Hard outline around letters: left, right and above by [w].
  static List<Shade> outline(double w, Color c, [double? up]) => [
    Shade(c, x: w),
    Shade(c, x: -w),
    Shade(c, y: -(up ?? w)),
  ];
  static Shade drop(double y, double blur, int color) =>
      Shade(rgba(color), y: y, blur: blur);
  static Rect Function(Rect) inset(
    double t,
    double l,
    double b, [
    double? rgt,
  ]) =>
      (h) => Rect.fromLTRB(
        h.left + l,
        h.top + t,
        h.right - (rgt ?? l),
        h.bottom - b,
      );
  Surface avatarFace(double w, Color c) => Surface(
    place: inset(avatarPadding, avatarPadding, avatarPadding),
    corners: Corners.circle,
    shades: [ring(w, c)],
  );

  /// Coloured edge down the left of a rival card.
  Linear edgeStripe(Color lv) => Linear(
    [lv, lv, lv.withValues(alpha: 0), lv.withValues(alpha: 0)],
    stops: [0, r(.5), r(.5), r(.5) + 1],
    angle: 90,
    px: true,
  );

  /// A ribbon's swallow-tailed ends.
  Path tails(Rect b) => Path()
    ..addPolygon([
      b.topLeft,
      b.topRight,
      Offset(b.right - r(.8), b.center.dy),
      b.bottomRight,
      b.bottomLeft,
      Offset(b.left + r(.8), b.center.dy),
    ], true);
}
