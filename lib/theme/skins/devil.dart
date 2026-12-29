import 'package:flutter/material.dart';

import '../../art/vector.dart';
import '../../model/game.dart';
import '../../model/match.dart';
import '../../model/world.dart';
import '../skin.dart';
import '../surface.dart';

/// Black basalt lit from below. Every surface grows a pair of horns at its top corners.
class DevilSkin extends Skin {
  DevilSkin(super.rem);
  static final _well = rgb(0x120306),
      _blood = rgb(0x5c0810),
      _bone = rgb(0xffe9c9),
      _coal = rgb(0x2a0608),
      _trim = rgb(0xa3402a),
      _rockEnd = rgb(0x210910);

  @override
  WorldId get id => WorldId.devil;
  @override
  String get font => 'New Rocker';
  @override
  final palette = Palette(
    bg: rgb(0x170407),
    ink: rgb(0xfff0e2),
    dim: rgb(0xecc0ad),
    accent: rgb(0xffab3d),
    x: rgb(0xff8a4d),
    o: rgb(0xcf9bff),
    good: rgb(0xa6e86f),
    bad: rgb(0xff8a80),
    easy: rgb(0xa6e86f),
    medium: rgb(0xffab3d),
    hard: rgb(0xff7a6b),
  );

  @override
  Tone makeTitle() => Tone(_bone, [
    Shade(rgb(0x7a0a12), y: 2),
    Shade(_well, y: 3),
    ...Skin.outline(1.5, _well, 1),
    glow(r(1.1), rgba(0xff4a1f99)),
  ], .01);
  @override
  Tone get dock => Tone(null, [Shade(_well, y: 1, blur: 2), glow(6, _well)]);
  @override
  Tone get round => Tone(rgb(0xffe9d6), [
    Skin.drop(1, 3, 0x000000ff),
    Skin.drop(0, 8, 0x000000ff),
  ]);
  @override
  Tone get resultLine => round;
  @override
  Tone get versus => Tone(rgb(0xff8a2e), [
    Shade(_blood, y: 2),
    Shade(_well, y: 3),
    Shade(_well, x: 1.5),
    Shade(_well, x: -1.5),
    glow(r(.8), rgb(0xff4a1f)),
  ]);
  @override
  Tone buttonText(ButtonKind k) =>
      k == ButtonKind.primary || k == ButtonKind.play
      ? Tone(_coal, [Shade(rgb(0xffe9a8), y: 1)])
      : Tone(_bone, [Shade(_well, y: 2)]);
  @override
  Tone ribbonText(Outcome o) => switch (o) {
    Outcome.win => Tone(_coal, [Shade(rgb(0xffe9a8), y: 1)]),
    Outcome.loss => Tone(rgb(0xffe0cc), [Shade(_well, y: 2)]),
    Outcome.draw => Tone(Colors.white, [Shade(rgb(0x1c0638), y: 2)]),
  };
  @override
  LogoTone get logo => LogoTone(
    ramp: Linear(
      [rgb(0xfff3b0), rgb(0xffb03b), rgb(0xf0401a)],
      stops: const [.1, .45, .85],
    ),
    shades: (_) => [
      Shade(_blood, y: 1),
      Shade(_blood, y: 2),
      Shade(_well, y: 2),
      glow(8, rgba(0xff4a1fb3)),
    ],
    padding: const EdgeInsets.fromLTRB(.03, .04, .03, .12),
    tilt: const [-5, 0, 5],
    lift: const [0, .06, 0],
    gap: .16,
    scale: .86,
  );
  @override
  Color turnText(Color? tone) => tone ?? _bone;

  @override
  late final icon = IconInk(color: rgb(0xffab3d), edge: _well);
  @override
  IconInk buttonIcon(ButtonKind k) =>
      k == ButtonKind.primary || k == ButtonKind.play
      ? icon.copyWith(color: rgb(0x8e0f16), outlined: false)
      : icon;
  @override
  Color? get tokenIcon => rgb(0xfff0dc);
  @override
  Color? get dangerIcon => palette.bad;
  @override
  Color? get medalIcon => rgb(0xfff0a8);

  /// Horned outline: [h] is the horns' height, [c] the cut of the lower corners.
  Path Function(Rect) _horns(double h, double c) =>
      (b) => Path()
        ..addPolygon([
          b.topLeft,
          Offset(b.left + r(1.2), b.top + h),
          Offset(b.right - r(1.2), b.top + h),
          b.topRight, //
          Offset(b.right, b.bottom - c),
          Offset(b.right - c, b.bottom),
          Offset(b.left + c, b.bottom),
          Offset(b.left, b.bottom - c),
        ], true);

  /// A molten edge with rock inside it.
  List<Surface> _slab(
    double h,
    double c,
    Fill rim,
    List<Fill> inside, {
    double top = 4.5,
    double side = 2.5,
  }) => [
    Surface(place: Skin.inset(-h, 0, 0), clip: _horns(h, c), fills: [rim]),
    Surface(
      place: Skin.inset(top - h, side, side),
      clip: _horns(h, c),
      fills: inside,
    ),
  ];
  static final _molten = Linear(
    [rgb(0xff9a3d), rgb(0xa3201c), rgb(0xff6a1f)],
    stops: const [0, .4, 1],
  );
  static final _embers = Radial(
    [rgba(0xff4a1f3d), rgba(0xff4a1f00)],
    circle: false,
    reach: const Size(.9, .6),
    y: 1.1,
  );

  @override
  Look panel(PanelKind kind, Color mark) {
    final (Fill rim, Fill rock, Color aura) = switch (kind) {
      PanelKind.plateActive => (
        Flat(mark),
        Linear([mix(mark, .4, _rockEnd), rgb(0x2c0d14)], angle: 0),
        mark,
      ),
      PanelKind.plateWinner => (
        Skin.down(0xfff6c4, 0xffc13b),
        Skin.down(0xa3281c, 0x5c0a12),
        rgb(0xffc13b),
      ),
      PanelKind.level => (
        Linear([mark, rgb(0xa3201c)], stops: const [0, .6], angle: 90),
        Skin.down(0x3b1219, 0x210910),
        rgba(0xff4a1f33),
      ),
      PanelKind.levelPicked => (
        Flat(mark),
        Linear(
          [mix(mark, .36, _rockEnd), rgb(0x330e16)],
          stops: const [0, .75],
          angle: 90,
        ),
        mark,
      ),
      _ => (_molten, Skin.down(0x3b1219, 0x210910), rgba(0xff4a1f33)),
    };
    return Look(
      silhouette: [Skin.drop(r(.3), r(.4), 0x000000aa), glow(r(.3), aura)],
      under: _slab(r(.5), r(.7), rim, [_embers, rock]),
    );
  }

  @override
  Look button(ButtonKind k) => switch (k) {
    ButtonKind.primary || ButtonKind.play => Look(
      silhouette: [
        Skin.drop(r(.3), r(.3), 0x000000aa),
        glow(r(.7), rgba(0xff6a1f99)),
      ],
      under: _slab(r(.6), r(.55), Skin.down(0xfff6c4, 0xff9a1f), [
        Skin.sheen(0xffffff66, .42),
        Linear(
          [rgb(0xffd75e), rgb(0xff8a1f), rgb(0xf0501a)],
          stops: const [0, .55, 1],
        ),
      ]),
    ),
    ButtonKind.danger => Look(
      silhouette: [Skin.drop(r(.25), r(.3), 0x000000aa)],
      under: _slab(r(.4), r(.55), Flat(rgb(0xff8a7a)), [
        _embers,
        Skin.down(0xc4161c, 0x6d0a12),
      ]),
    ),
    ButtonKind.secondary => Look(
      silhouette: [Skin.drop(r(.25), r(.3), 0x000000aa)],
      under: _slab(r(.4), r(.55), _molten, [
        _embers,
        Skin.down(0x5c1a24, 0x330c14),
      ]),
    ),
  };
  @override
  Look get iconButton => Look(
    under: [
      Surface(
        corners: Corners.circle,
        fills: [
          Radial(
            [rgb(0xff6a1f), rgb(0x5c1019), rgb(0x2a0910)],
            stops: const [0, .55, 1],
            y: .95,
          ),
        ],
        shades: [
          ring(2.5, rgb(0xff8a2e)),
          ring(4.5, _well),
          glow(r(.8), rgba(0xff4a1f66), 3),
        ],
      ),
    ],
  );

  /// Tokens sit on small horned heads.
  @override
  List<Look> get tokens => [
    for (final (deep, light) in const [
      (0x8e1a14, 0xff7a2e),
      (0x4a1a7a, 0xb97aff),
      (0x4a3a3e, 0xb59a98),
    ])
      Look(
        under: [
          Surface(
            place: (h) => Rect.fromLTWH(
              h.left + r(.1),
              h.top - r(.42),
              h.width - r(.2),
              r(.95),
            ),
            clip: _tokenHorns,
            fills: [Flat(rgb(0xffe3c2))],
          ),
          Surface(
            corners: Corners.circle,
            fills: [
              Radial(
                [rgb(light), rgb(deep), rgb(0x1a060a)],
                stops: const [0, .62, 1],
                y: 1,
              ),
            ],
            shades: [
              ring(2, rgb(light)),
              ring(4, _well),
              glow(r(.9), rgb(deep)),
            ],
          ),
        ],
      ),
  ];
  static Path _tokenHorns(Rect b) {
    Offset at(double x, double y) =>
        Offset(b.left + b.width * x, b.top + b.height * y);
    return Path()
      ..addPolygon([at(0, 0), at(.34, .6), at(.18, 1), at(.04, .7)], true)
      ..addPolygon([at(1, 0), at(.96, .7), at(.82, 1), at(.66, .6)], true);
  }

  @override
  Look avatar(AvatarTone tone) => Look(
    under: [
      Surface(
        corners: Corners.circle,
        fills: [
          switch (tone) {
            AvatarTone.plain => Linear(
              [rgb(0xffc13b), rgb(0xff6a1f), rgb(0xc4161c)],
              stops: const [0, .45, 1],
            ),
            AvatarTone.x => Skin.down(0xffc13b, 0xe8321c),
            AvatarTone.o => Skin.down(0xe6c4ff, 0x7a2fd0),
            AvatarTone.picked => Skin.down(0xfff6c4, 0xffb03b),
          },
        ],
        shades: tone == AvatarTone.picked
            ? [
                ring(2, _well),
                ring(4.5, rgb(0xffb03b)),
                glow(r(1.2), rgb(0xff6a1f)),
              ]
            : [ring(2, _well), glow(r(.7), rgba(0xff4a1f55))],
      ),
      avatarFace(2, _well),
    ],
  );
  @override
  Look turn(Color? tone) {
    final c = tone ?? rgb(0xff8a2e);
    return Look(
      silhouette: [glow(1, c), glow(r(.45), c.withValues(alpha: .7))],
      under: [
        Surface(
          place: Skin.inset(0, r(-.6), 0),
          clip: (b) => Path()
            ..addPolygon([
              b.centerLeft,
              Offset(b.left + rem, b.top),
              Offset(b.right - rem, b.top),
              b.centerRight,
              Offset(b.right - rem, b.bottom),
              Offset(b.left + rem, b.bottom),
            ], true),
          fills: [Flat(rgba(0x1a060af2))],
        ),
      ],
    );
  }

  @override
  Look badge(Color level) => Look(
    under: [
      Surface(
        corners: Corners.all(r(.4)),
        fills: [Flat(rgba(0x1a060ae6))],
        shades: [ring(1.5, level)],
      ),
    ],
  );
  @override
  Look pip(bool on, Color level) => Look(
    under: [
      Surface(
        turn: 135,
        corners: const Corners.share([.5, .5, .5, 0]),
        fills: [Flat(on ? level : _well)],
        shades: [on ? glow(r(.4), level) : innerRing(1.5, _trim)],
      ),
    ],
  );
  @override
  Look get field => Look(
    under: [
      Surface(
        corners: Corners.all(r(.4)),
        fills: [Flat(_well)],
        shades: [innerRing(2, _trim)],
      ),
    ],
  );
  @override
  Look get medal => Look(
    under: [
      Surface(
        corners: Corners.circle,
        fills: [
          Radial(
            [rgb(0xff9a1f), rgb(0xa3141a), rgb(0x5c0a12)],
            stops: const [0, .6, 1],
            y: 1,
          ),
        ],
        shades: [
          ring(2.5, rgb(0xffc13b)),
          innerRing(r(.26), rgb(0x2a0910)),
          glow(r(1.1), rgb(0xff6a1f)),
        ],
      ),
    ],
  );
  @override
  Color get well => _well;
  @override
  Shade? get ringGlow => glow(4, rgba(0xff6a1f66));
  @override
  double get wellRadius => r(.3);
  @override
  Look switchTrack(bool on) => Look(
    under: [
      Surface(
        corners: Corners.all(r(.5)),
        fills: [
          on ? Linear([rgb(0x7a0f14), rgb(0xff6a1f)], angle: 90) : Flat(_well),
        ],
        shades: [
          innerRing(2, on ? rgb(0xffb03b) : _trim),
          if (on) glow(r(.8), rgba(0xff4a1f80)),
        ],
      ),
    ],
  );
  @override
  Look switchKnob(bool on) => Look(
    under: [
      Surface(
        corners: Corners.all(r(.35)),
        fills: [on ? Skin.down(0xfff6c4, 0xffc13b) : Flat(rgb(0x8a5a54))],
      ),
    ],
  );
  @override
  Look get thumb => Look(
    under: [
      Surface(
        corners: const Corners.share([.5, .5, .5, 0]),
        fills: [
          Radial(
            [rgb(0xfff0a8), rgb(0xff8a1f), rgb(0xc4161c)],
            stops: const [0, .6, 1],
            y: .35,
          ),
        ],
        shades: [ring(2, _well), glow(12, rgb(0xff6a1f))],
      ),
    ],
  );

  /* A basalt altar over a lava pit, light leaking between the slabs. */
  @override
  Look get board => Look(
    under: [
      Surface(
        corners: const Corners.share([.05]),
        fills: [
          Radial(
            [rgb(0xffd75e), rgb(0xff6a1f), rgb(0xa3141a)],
            stops: const [0, .38, .78],
          ),
        ],
        shades: [
          ring(r(.5), rgb(0x2a0d14)),
          ring(r(.66), rgb(0xff7a2e)),
          ring(r(.85), _well),
          ledge(r(.8), rgb(0x0b0204), r(.85)),
          glow(r(3.4), rgba(0xff4a1f80), r(1)), //
        ],
      ),
    ],
  );
  @override
  Look get boardTrim => Look.none;
  @override
  BoardMotion get boardMotion => BoardMotion.smoulder;
  static const _cellCorners = Corners.share(
    [.09, .13, .08, .12],
    [.12, .08, .13, .09],
  );
  @override
  Look cell(int i) => Look(
    under: [
      Surface(
        corners: _cellCorners,
        fills: [
          Radial(
            [rgba(0xff5a1f40), rgba(0xff5a1f00)],
            stops: const [0, .6],
            y: 1.2,
          ),
          Linear(
            [rgb(0x3a1a22), rgb(0x1a080d)],
            stops: const [0, .7],
            angle: 150,
          ),
        ],
        shades: [
          ring(r(.1), rgb(0x0b0204)),
          Shade(rgba(0xffffff1f), y: r(.12), inset: true),
          Shade(rgba(0x00000099), y: r(-.3), blur: r(.6), inset: true), //
        ],
      ),
    ],
  );
  @override
  Look get winCell => Look(
    under: [
      Surface(
        corners: _cellCorners,
        fills: [
          Radial([rgb(0xffd75e), rgb(0xc4301a)], stops: const [0, .8]),
        ],
        shades: [innerRing(r(.16), rgb(0xfff0a8)), glow(r(1.6), rgb(0xff9a1f))],
      ),
    ],
  );
  @override
  List<Shade> pieceGlow(Mark m) => [
    Skin.drop(3, 2, 0x000000aa),
    glow(7, rgba(m == Mark.x ? 0xff5a1fb3 : 0xa04affb3)),
  ];
  @override
  List<Shade> get strikeGlow => [
    glow(6, rgb(0xffc13b)),
    glow(16, rgb(0xff4a1f)),
  ];

  /// The horns shrink where the board touches the header.
  @override
  List<Deco> decos({required bool compact}) => [
    for (final right in const [false, true])
      Deco(
        compact ? .15 : .25,
        left: right ? null : -.06,
        right: right ? -.06 : null,
        top: compact ? -.08 : -.2,
        flip: right,
      ),
  ];
  @override
  List<Shade> get decoShade => [Skin.drop(4, 4, 0x000000aa)];

  @override
  List<Fill> get backdrop => [
    Radial(
      [rgba(0xff4a1f73), rgba(0xff4a1f00)],
      circle: false,
      reach: const Size(.9, .6),
      y: 1.05,
    ),
    Radial([rgba(0x5c0a14d9), rgba(0x0b0204f5)], stops: const [0, .78], y: .38),
  ];
  @override
  Look ribbon(Outcome o) => Look(
    silhouette: [
      Skin.drop(r(.5), r(.6), 0x000000aa),
      glow(r(.9), rgb(0xff6a1f)),
    ],
    under: _slab(
      r(.8),
      r(.8),
      Flat(
        rgb(switch (o) {
          Outcome.win => 0xfff0a8,
          Outcome.loss => 0xff6a4a,
          Outcome.draw => 0xd9b3ff,
        }),
      ),
      [
        Skin.sheen(0xffffff59, .45),
        switch (o) {
          Outcome.win => Skin.down(0xffd75e, 0xff7a1f),
          Outcome.loss => Skin.down(0xa3141a, 0x4a0810),
          Outcome.draw => Skin.down(0x8a3fe0, 0x45158a),
        },
      ],
      top: 5,
      side: 3,
    ),
  );
  @override
  Conic get rays => Conic(
    [
      rgba(0xffb03b4d),
      rgba(0xffb03b4d),
      rgba(0xffb03b00),
      rgba(0xffb03b00),
      rgba(0xff3b1f40),
      rgba(0xff3b1f40),
      rgba(0xff3b1f00),
      rgba(0xff3b1f00), //
    ],
    degrees: const [0, 6, 6, 18, 18, 26, 26, 36],
  );
  @override
  CardSkin get card => CardSkin(
    spills: true,
    corners: Corners.all(r(.6)),
    frame: [
      ring(r(.22), rgb(0x2a0d14)),
      ring(r(.4), rgb(0xff6a1f)),
      Shade(rgba(0x00000099), y: r(.8), blur: r(1.2), spread: r(.3)),
    ],
    picked: [
      ring(r(.22), rgb(0x2a0d14)),
      ring(r(.46), rgb(0xffc13b)),
      glow(r(2.2), rgb(0xff4a1f), r(.5)),
    ],
    label: Linear([rgba(0x12030600), rgba(0x120306ee)], stops: const [0, .6]),
    font: font,
    name: Tone(rgb(0xffc13b), [
      Shade(rgb(0x7a0a12), y: 2),
      glow(r(.8), rgb(0xff4a1f)),
    ]),
    nameSize: 2.1,
    chip: Look(
      under: [
        Surface(
          corners: Corners.all(r(.4)),
          fills: [Skin.down(0xffd75e, 0xff7a1f)],
          shades: [ring(2, _well), glow(r(.8), rgb(0xff6a1f))],
        ),
      ],
    ),
    chipTone: Tone(_coal),
  );
}
