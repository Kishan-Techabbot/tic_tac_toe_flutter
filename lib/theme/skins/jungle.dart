import 'package:flutter/material.dart';

import '../../art/vector.dart';
import '../../art/worlds/sprites.dart';
import '../../model/game.dart';
import '../../model/match.dart';
import '../../model/world.dart';
import '../skin.dart';
import '../surface.dart';
import '../textures.dart';

/// Carved wood, gold inlay, leaves. Soft irregular shapes, thick physical edges.
class JungleSkin extends Skin {
  JungleSkin(super.rem);
  static final _edge = rgb(0x2e1405),
      _leafEdge = rgb(0x14380a),
      _ink = rgb(0x3a1a06);
  static const _grain = Grain(GrainTexture.wood, Size(420, 300));
  static final _wood = Skin.down(0x9a5f2b, 0x6f3f18);

  @override
  WorldId get id => WorldId.jungle;
  @override
  String get font => 'Lilita One';
  @override
  final palette = Palette(
    bg: rgb(0x0c2413),
    ink: rgb(0xfff6df),
    dim: rgb(0xdbe6bd),
    accent: rgb(0xffc83d),
    x: rgb(0xffb52e),
    o: rgb(0x55e6b4),
    good: rgb(0xa4e650),
    bad: rgb(0xff8f5e),
    easy: rgb(0x8fdc4a),
    medium: rgb(0xffb52e),
    hard: rgb(0xff6f4d),
  );

  @override
  Tone makeTitle() => Tone(rgb(0xfff3cf), [
    Shade(_ink, y: 2),
    Shade(_ink, y: 3),
    Shade(_ink, y: -1),
    Shade(_ink, x: 1),
    Shade(_ink, x: -1),
    Skin.drop(5, 8, 0x00000077),
  ], .01);
  @override
  Tone get dock =>
      Tone(null, [Shade(rgb(0x14240a), y: 1), Skin.drop(2, 4, 0x000000cc)]);
  @override
  Tone get round => Tone(palette.dim, [
    Skin.drop(1, 3, 0x000000ff),
    Skin.drop(0, 8, 0x000000aa),
  ]);
  @override
  Tone get resultLine => Tone(palette.ink, round.shades);
  @override
  Tone get versus => Tone(rgb(0xffd34e), [
    Shade(_ink, y: 2),
    Shade(_ink, y: 3),
    Skin.drop(0, 6, 0x000000aa),
  ]);
  @override
  Tone buttonText(ButtonKind k) => switch (k) {
    ButtonKind.primary || ButtonKind.play => Tone(rgb(0xfff3cf), [
      Shade(rgb(0x1b4a08), y: 2),
      glow(3, rgb(0x1b4a08)),
    ]),
    _ => Tone(rgb(0xfff3cf), [Shade(_edge, y: 2)]),
  };
  @override
  Tone ribbonText(Outcome o) {
    final c = o == Outcome.win ? _leafEdge : rgb(0x2e0c05);
    return Tone(rgb(0xfff8d8), [
      Shade(c, y: 2),
      Shade(c, y: 3),
      if (o == Outcome.win) glow(4, c),
    ]);
  }

  @override
  LogoTone get logo => LogoTone(
    ramp: Linear(
      [rgb(0xfffbe0), rgb(0xffd34e), rgb(0xff9a1f)],
      stops: const [.15, .52, .88],
    ),
    shades: (_) => [
      Shade(rgb(0x7a3806), y: 1),
      Shade(rgb(0x7a3806), y: 2),
      Shade(_ink, y: 2),
      Skin.drop(4, 5, 0x00000099),
    ],
    padding: const EdgeInsets.fromLTRB(.02, .04, .02, .1),
    tilt: const [-4, 0, 4],
    lift: const [0, -.06, 0],
  );
  @override
  Color? scoreColor(Mark m) => null;

  @override
  late final icon = IconInk(color: rgb(0xffd25e), edge: _edge);
  @override
  IconInk buttonIcon(ButtonKind k) =>
      k == ButtonKind.primary || k == ButtonKind.play
      ? icon.copyWith(color: rgb(0xfff6d0), bodyEdge: _leafEdge)
      : icon;

  @override
  Look panel(PanelKind kind, Color mark) => Look(
    under: [
      Surface(
        corners: Corners(
          [r(1.5), r(1.2), r(1.6), r(1.15)],
          [r(1.2), r(1.5), r(1.15), r(1.6)],
        ),
        fills: kind == PanelKind.level || kind == PanelKind.levelPicked
            ? [edgeStripe(mark), _grain, _wood]
            : [_grain, _wood],
        shades: switch (kind) {
          PanelKind.plateActive => [
            ring(3, _edge),
            ring(6, mark),
            glow(r(1.5), mark),
            ledge(r(.6), rgb(0x3b1b07), 2),
          ],
          PanelKind.plateWinner => [
            ring(3, _edge),
            ring(6, rgb(0xffe27a)),
            glow(r(2), rgb(0xffe27a)),
          ],
          PanelKind.levelPicked => [
            ring(3, _edge),
            ring(6, mark),
            glow(r(1.8), mark),
            ledge(r(.5), rgb(0x3b1b07), 5),
          ],
          _ => [
            ring(3, _edge),
            ledge(r(.38), rgb(0x3b1b07), 2),
            ledge(r(.38), _edge, 4),
            Skin.drop(r(.9), r(1.2), 0x00000088), //
            Shade(rgba(0xffd89a77), y: 2, inset: true),
            Shade(rgba(0x00000033), y: -3, inset: true),
          ],
        },
      ),
      Surface(
        place: Skin.inset(r(.32), r(.32), r(.32)),
        corners: Corners(
          [r(1.2), r(.95), r(1.3), r(.9)],
          [r(.95), r(1.2), r(.9), r(1.3)],
        ),
        fills: [
          Linear([rgba(0x3a1c08cc), rgba(0x3a1c0899)]),
        ],
        shades: [
          Shade(rgba(0x00000099), y: 2, blur: 5, inset: true),
          Shade(rgba(0xffd89a44), y: 1),
        ],
      ),
    ],
  );

  @override
  Look button(ButtonKind k) {
    final corners = Corners(
          [r(1.15), r(1.3), r(1.1), r(1.35)],
          [r(1.3), r(1.1), r(1.35), r(1.15)],
        ),
        danger = rgb(0x3d0f05);
    return switch (k) {
      ButtonKind.primary || ButtonKind.play => Look(
        under: [
          Surface(
            corners: corners,
            fills: [Skin.sheen(0xffffff55, .46), Skin.down(0x8fd93a, 0x3f971a)],
            shades: [
              ring(3, _leafEdge),
              ledge(r(.42), rgb(0x256312), 2),
              ledge(r(.42), _leafEdge, 5),
              Skin.drop(r(.9), r(1.2), 0x00000077), //
              Shade(rgb(0xe8ffb0), y: 2, inset: true),
              Shade(rgba(0x00000022), y: -4, inset: true),
            ],
          ),
        ],
        over: [
          if (k == ButtonKind.play)
            Surface(
              place: (h) => Rect.fromLTWH(
                h.right + r(1.5) - r(4.2),
                h.bottom + r(.5) - r(3.4),
                r(4.2),
                r(3.4),
              ),
              fills: const [Picture(leafSprout)],
            ),
        ],
      ),
      ButtonKind.danger => Look(
        under: [
          Surface(
            corners: corners,
            fills: [_grain, Skin.down(0xe8703c, 0xa8341a)],
            shades: [
              ring(3, danger),
              ledge(r(.32), rgb(0x6d1d0c), 2),
              ledge(r(.32), danger, 4),
              Shade(rgb(0xffd0a8), y: 2, inset: true),
            ],
          ),
        ],
      ),
      ButtonKind.secondary => Look(
        under: [
          Surface(
            corners: corners,
            fills: [_grain, Skin.down(0xb0743a, 0x7a4519)],
            shades: [
              ring(3, _edge),
              ledge(r(.32), rgb(0x4a240a), 2),
              ledge(r(.32), _edge, 4),
              Skin.drop(r(.6), r(.9), 0x00000066),
              Shade(rgba(0xffdca299), y: 2, inset: true),
            ],
          ),
        ],
      ),
    };
  }

  @override
  Look get iconButton => Look(
    under: [
      Surface(
        corners: const Corners.share([.48, .52, .5, .5]),
        fills: [_grain, Skin.down(0xb0743a, 0x7a4519)],
        shades: [
          ring(3, _edge),
          ledge(r(.28), _edge, 3),
          Shade(rgba(0xffdca299), y: 2, inset: true),
        ],
      ),
    ],
  );

  @override
  List<Look> get tokens => [
    for (final (deep, light) in const [
      (0x2c7a24, 0x7cc83e),
      (0x14695a, 0x41c4a0),
      (0x4a4a3a, 0x9a9674),
    ])
      Look(
        under: [
          Surface(
            corners: const Corners.share([.5, .48, .52, .5]),
            fills: [
              Radial([rgb(light), rgb(deep)], y: .3),
            ],
            shades: [
              ring(3, _edge),
              ring(r(.4), rgb(0xa9703a)),
              ring(r(.55), _edge),
              Skin.drop(r(.7), r(.8), 0x00000077),
              Shade(rgba(0xffffff55), y: 3, inset: true), //
            ],
          ),
        ],
      ),
  ];
  @override
  double get tokenSize => r(2.75);
  @override
  EdgeInsets get tokenMargin =>
      EdgeInsets.fromLTRB(r(.5), r(.5), r(.5), r(.55));

  @override
  double get avatarPadding => r(.22);
  @override
  Look avatar(AvatarTone tone) => Look(
    under: [
      Surface(
        corners: Corners.circle,
        fills: [
          switch (tone) {
            AvatarTone.plain => Skin.down(0xf3bd62, 0xa8641c),
            AvatarTone.x => Skin.down(0xffe07a, 0xf08a12),
            AvatarTone.o => Skin.down(0xa5ffd9, 0x16a47c),
            AvatarTone.picked => Skin.down(0xe8ffb0, 0x59b82a),
          },
        ],
        shades: tone == AvatarTone.picked
            ? [ring(3, _edge), ring(6, rgb(0xa4e650))]
            : [ring(2.5, _edge), ledge(r(.2), _edge, 2.5)],
      ),
      avatarFace(2, _edge),
    ],
  );

  @override
  Look turn(Color? tone) => Look(
    under: [
      Surface(
        corners: Corners([r(2), r(1.7), r(1.9), r(2.1)]),
        fills: [_grain, Skin.down(0x5c3213, 0x45230b)],
        shades: [
          ring(2.5, _edge),
          ring(4.5, tone ?? rgb(0xc58a44)),
          ring(6.5, _edge),
        ],
      ),
    ],
  );
  @override
  Look badge(Color level) => Look(
    under: [
      Surface(
        corners: Corners.all(r(1)),
        fills: [Flat(rgba(0x1f0e03cc))],
        shades: [ring(2, level)],
      ),
    ],
  );
  @override
  Look pip(bool on, Color level) => Look(
    under: [
      Surface(
        corners: const Corners.share([.5, .5, .5, 0]),
        turn: -45,
        fills: [Flat(on ? level : well)],
        shades: [ring(1.5, rgba(0x00000077))],
      ),
    ],
  );
  @override
  Look get field => Look(
    under: [
      Surface(
        corners: Corners.all(r(1)),
        fills: [Flat(well)],
        shades: [
          Shade(Colors.black, y: 2, blur: 5, inset: true),
          Shade(rgba(0xffd89a55), y: 1),
        ],
      ),
    ],
  );
  @override
  Look get medal => Look(
    under: [
      Surface(
        corners: Corners.circle,
        fills: [
          Radial([rgb(0x86d84a), rgb(0x2c7a24)], y: .25),
        ],
        shades: [
          ring(3, _edge),
          innerRing(r(.32), rgb(0xffc83d)),
          innerRing(r(.42), _edge),
          glow(r(1), rgba(0xffd95a88)),
        ],
      ),
    ],
  );
  @override
  Color get well => rgb(0x1f0e03);
  @override
  Look switchTrack(bool on) => Look(
    under: [
      Surface(
        corners: Corners.all(r(2)),
        fills: [on ? Skin.down(0x3f8a1c, 0x6fc02a) : Flat(well)],
        shades: [
          Shade(Colors.black, y: 2, blur: 5, inset: true),
          Shade(rgba(0xffd89a55), y: 1),
        ],
      ),
    ],
  );
  @override
  Look switchKnob(bool on) => Look(
    under: [
      Surface(
        corners: Corners.circle,
        fills: [
          on ? Skin.down(0xfff0a8, 0xf0a21e) : Skin.down(0xc9a272, 0x7a5128),
        ],
        shades: [ring(2, _edge)],
      ),
    ],
  );
  @override
  Look get thumb => Look(
    under: [
      Surface(
        corners: Corners.circle,
        fills: [Skin.down(0xfff0a8, 0xe8961a)],
        shades: [ring(3, _edge), ledge(3, _edge, 3)],
      ),
    ],
  );

  /* A carved slab with recessed cells. */
  @override
  Look get board => Look(
    under: [
      Surface(
        corners: const Corners.share(
          [.11, .095, .12, .09],
          [.095, .11, .09, .12],
        ),
        fills: [
          const Grain(GrainTexture.wood, Size(520, 380)),
          Radial([rgb(0xc98a48), rgb(0x8a5122)], stops: const [0, .75], y: .2),
        ],
        shades: [
          ring(4, _edge),
          ledge(r(.75), rgb(0x52290c), 1),
          ledge(r(.75), _edge, 5),
          Skin.drop(r(1.7), r(2), 0x000000aa), //
          Shade(rgba(0xffe0a8aa), y: 3, inset: true),
          Shade(rgba(0x00000044), y: -5, blur: 8, inset: true),
        ],
      ),
    ],
  );
  @override
  Look get boardTrim => Look(
    under: [
      Surface(
        place: (h) => h.deflate(h.width * .034),
        corners: const Corners.share([.085, .075, .09, .07]),
        stitch: Stitch(2, rgba(0xffd77a55), StitchStyle.dashed),
        shades: [ring(2, rgba(0x4a240a66))],
      ),
    ],
  );
  static const _cellCorners = Corners.share(
    [.24, .21, .25, .2],
    [.21, .24, .2, .25],
  );
  @override
  Look cell(int i) => Look(
    under: [
      Surface(
        corners: _cellCorners,
        fills: [
          Grain(
            GrainTexture.wood,
            const Size(300, 220),
            at: Offset(i * 57, i * -41),
          ),
          Radial([rgb(0x6b3b16), rgb(0x42210a)], stops: const [0, .8], y: .75),
        ],
        shades: [
          Shade(rgba(0x1a0a02e6), y: r(.5), blur: r(.7), inset: true),
          innerRing(2, rgb(0x2b1204)),
          Shade(rgba(0xffd89a88), y: 2),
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
          Radial([rgb(0xffe27a), rgb(0xc4761a)], stops: const [0, .78]),
        ],
        shades: [innerRing(3, rgb(0xfff0a8)), glow(r(1.5), rgb(0xffd95a))],
      ),
    ],
  );
  @override
  List<Shade> pieceGlow(Mark m) => [
    Skin.drop(3, 2, 0x00000099),
    glow(7, rgba(m == Mark.x ? 0xffae2e88 : 0x3ed3a088)),
  ];
  @override
  bool get glowOnPlates => true;
  @override
  List<Shade> get strikeGlow => [
    Skin.drop(3, 2, 0x00000088),
    glow(8, rgb(0xffd95a)),
  ];
  @override
  List<Deco> decos({required bool compact}) => const [
    Deco(.34, left: -.11, top: -.12),
    Deco(.34, right: -.13, bottom: -.14, scale: .92),
  ];
  @override
  List<Shade> get decoShade => [Skin.drop(4, 3, 0x00000077)];

  @override
  List<Fill> get backdrop => [
    Radial([rgba(0x0a2a14b8), rgba(0x030f06ee)], y: .4),
  ];
  @override
  Look ribbon(Outcome o) {
    final edge = switch (o) {
      Outcome.win => _leafEdge,
      Outcome.loss => rgb(0x2e0c05),
      Outcome.draw => _edge,
    };
    return Look(
      under: [
        Surface(
          place: Skin.inset(r(.7), r(-1.4), r(-.55)),
          clip: tails,
          fills: [
            switch (o) {
              Outcome.win => Skin.down(0x256312, 0x1a4a0c),
              Outcome.loss => Flat(rgb(0x4a1a0c)),
              Outcome.draw => Flat(rgb(0x6b3a0e)),
            },
          ],
        ),
        Surface(
          corners: Corners([r(.9), r(.7), r(1), r(.8)]),
          fills: [
            _grain,
            switch (o) {
              Outcome.win => Skin.down(0x7fce36, 0x37871a),
              Outcome.loss => Skin.down(0xa8623a, 0x6d2c18),
              Outcome.draw => Skin.down(0xe8a63c, 0xa8641a),
            },
          ],
          shades: [
            ring(3, edge),
            ledge(r(.38), edge, 3),
            Shade(
              rgb(switch (o) {
                Outcome.win => 0xdcff9a,
                Outcome.loss => 0xffcfa0,
                Outcome.draw => 0xfff0b8,
              }),
              y: 3,
              inset: true,
            ),
            if (o == Outcome.win) Skin.drop(r(1), r(1.2), 0x00000077),
          ],
        ),
      ],
    );
  }

  @override
  Conic get rays => Conic(
    [rgba(0xffe27a55), rgba(0xffe27a55), rgba(0xffe27a00), rgba(0xffe27a00)],
    degrees: const [0, 9, 9, 24],
  );

  @override
  CardSkin get card => CardSkin(
    corners: Corners([r(1.8), r(1.5), r(1.9), r(1.4)]),
    frame: [
      ring(r(.3), rgb(0xa5682c)),
      ring(r(.48), _edge),
      Shade(rgba(0x00000088), y: r(.8), blur: r(1.2), spread: r(.3)),
    ],
    picked: [
      ring(r(.3), rgb(0xffc83d)),
      ring(r(.48), _edge),
      glow(r(2), rgb(0xffd95a), r(.4)),
    ],
    label: Linear([rgba(0x061a0b00), rgba(0x061a0be6)], stops: const [0, .6]),
    font: font,
    name: Tone(rgb(0xffe08a)),
    chip: Look(
      under: [
        Surface(
          corners: Corners.all(r(1)),
          fills: [Skin.down(0x8fd93a, 0x3f971a)],
          shades: [ring(2.5, _leafEdge), ledge(4, _leafEdge, 2)],
        ),
      ],
    ),
    chipTone: Tone(Colors.white, [Shade(_leafEdge, y: 1, blur: 2)]),
  );
}
