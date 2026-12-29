import 'package:flutter/material.dart';

import '../../art/vector.dart';
import '../../art/worlds/sprites.dart';
import '../../model/game.dart';
import '../../model/match.dart';
import '../../model/world.dart';
import '../skin.dart';
import '../surface.dart';
import '../textures.dart';

/// Sun-bleached card, rope stitching, deck-chair stripes, glossy tide pools. The one light world.
class BeachSkin extends Skin {
  BeachSkin(super.rem);
  static final _edge = rgb(0x0b2f52),
      _card = Skin.down(0xfffdf6, 0xfff3da),
      _coral = rgb(0x8c2208);

  @override
  WorldId get id => WorldId.beach;
  @override
  String get font => 'Shrikhand';
  @override
  final palette = Palette(
    bg: rgb(0x8fdcf2),
    ink: rgb(0x0b2f52),
    dim: rgb(0x3d5f7d),
    accent: rgb(0xc24e00),
    x: rgb(0xd63a16),
    o: rgb(0x1259b0),
    good: rgb(0x147a45),
    bad: rgb(0xc42a2a),
    easy: rgb(0x147a45),
    medium: rgb(0xb85a00),
    hard: rgb(0xc42a2a),
  );

  @override
  Tone makeTitle() => Tone(_edge, const [], .01);
  @override
  Tone get headTitle => Tone(Colors.white, [
    Shade(_edge, y: 2),
    Shade(_edge, y: 3),
    Shade(_edge, y: -1.5),
    Shade(_edge, x: 1.5),
    Shade(_edge, x: -1.5),
    Shade(_edge, x: 1.5, y: 1.5),
    Shade(_edge, x: -1.5, y: 1.5),
    Skin.drop(5, 8, 0x0b2f5255),
  ], .01);
  @override
  Tone get dock => Tone(_edge, [
    glow(4, rgb(0xfff3cf)),
    glow(4, rgb(0xfff3cf)),
    Shade(rgb(0xfff3cf), y: 1),
  ]);
  @override
  Tone get round =>
      Tone(_edge, [glow(5, rgb(0xfff3cf)), glow(5, rgb(0xfff3cf))]);
  @override
  Tone get resultLine => Tone(Colors.white, [Skin.drop(1, 3, 0x06324fff)]);
  @override
  Tone get versus => Tone(rgb(0xff6a3d), [
    Shade(_edge, y: 2),
    Shade(_edge, y: -1),
    Shade(_edge, x: 1.5),
    Shade(_edge, x: -1.5),
    Shade(_edge, y: 3),
  ]);
  @override
  Tone buttonText(ButtonKind k) => Tone(Colors.white, switch (k) {
    ButtonKind.secondary => [Shade(rgb(0x06455a), y: 2)],
    ButtonKind.danger => [Shade(rgb(0x6d0f16), y: 2)],
    _ => [Shade(_coral, y: 2), glow(4, _coral)],
  }, .01);
  @override
  Tone ribbonText(Outcome o) {
    final c = o == Outcome.win ? _coral : _edge;
    return Tone(Colors.white, [Shade(c, y: 2), Shade(c, y: 3), glow(4, c)]);
  }

  @override
  LogoTone get logo => LogoTone(
    ramp: Linear(
      [rgb(0xffe45c), rgb(0xff9a2e), rgb(0xf0441e)],
      stops: const [.12, .5, .88],
    ),
    shades: (_) => [
      const Shade(Colors.white, x: 1.5),
      const Shade(Colors.white, x: -1.5),
      const Shade(Colors.white, y: 1.5),
      const Shade(Colors.white, y: -1),
      Shade(_edge, y: 2.5),
      Skin.drop(4, 5, 0x0b2f5255),
    ],
    padding: const EdgeInsets.fromLTRB(.02, .06, .05, .12),
    tilt: const [-5, 0, 5],
    lift: const [.04, -.08, .04],
    gap: .16,
  );
  @override
  Color turnText(Color? tone) => tone ?? _edge;

  @override
  late final icon = IconInk(
    color: rgb(0xff6a3d),
    edge: _edge,
    hole: Colors.white,
  );
  @override
  IconInk buttonIcon(ButtonKind k) => icon.copyWith(
    color: k == ButtonKind.primary || k == ButtonKind.play
        ? Colors.white
        : rgb(0xffe08a),
  );
  @override
  Color? get tokenIcon => Colors.white;
  @override
  Color? get medalIcon => rgb(0xffe27a);

  @override
  Look panel(PanelKind kind, Color mark) {
    final level = kind == PanelKind.level || kind == PanelKind.levelPicked;
    return Look(
      under: [
        Surface(
          corners: Corners.all(r(1.5)),
          fills: kind == PanelKind.plateWinner
              ? [Skin.down(0xfffbe0, 0xffe27a)]
              : [if (level) edgeStripe(mark), _card],
          shades: switch (kind) {
            PanelKind.plateActive => [
              ring(2.5, _edge),
              ring(6, mark),
              ring(8, Colors.white),
              Skin.drop(r(.7), r(1.2), 0x0b2f5255),
            ],
            PanelKind.plateWinner => [
              ring(2.5, _edge),
              ring(6, rgb(0xffc92e)),
              glow(r(2), rgb(0xfff3b0)),
            ],
            PanelKind.levelPicked => [
              ring(2.5, _edge),
              ring(6, mark),
              ring(8, Colors.white),
              Skin.drop(r(.9), r(1.4), 0x0b2f5255),
            ],
            _ => [
              ring(2.5, _edge),
              ledge(r(.2), rgb(0xd8a95c), 1.5),
              ledge(r(.2), _edge, 3.5),
              Skin.drop(r(.8), r(1.1), 0x0b2f5233),
            ],
          },
        ),
        Surface(
          place: Skin.inset(r(.3), level ? r(.8) : r(.3), r(.3), r(.3)),
          corners: Corners.all(r(1.2)),
          stitch: Stitch(2, rgb(0xe6c184), StitchStyle.dashed),
        ),
      ],
    );
  }

  @override
  Look button(ButtonKind k) {
    final corners = Corners.all(r(2));
    return switch (k) {
      ButtonKind.primary || ButtonKind.play => Look(
        under: [
          Surface(
            corners: corners,
            fills: [Skin.sheen(0xffffff55, .46), Skin.down(0xff7a42, 0xde3f14)],
            shades: [
              ring(3, _edge),
              ledge(r(.42), rgb(0x97290a), 1),
              ledge(r(.42), _edge, 4),
              Skin.drop(r(1), r(1.2), 0x0b2f5244),
              Shade(rgb(0xffd9b8), y: 2, inset: true),
            ],
          ),
        ],
        over: [
          if (k == ButtonKind.play)
            Surface(
              place: (h) => Rect.fromLTWH(
                h.right + r(1.3) - r(3.6),
                h.top - r(1.1),
                r(3.6),
                r(3.6),
              ),
              fills: const [Picture(starfish)],
            ),
        ],
      ),
      ButtonKind.danger => Look(
        under: [
          Surface(
            corners: corners,
            fills: [Skin.sheen(0xffffff33, .48), Skin.down(0xdd4545, 0xa81c26)],
            shades: [
              ring(2.5, _edge),
              ledge(r(.3), rgb(0x6d0f16), 1),
              ledge(r(.3), _edge, 3.5),
              Shade(rgb(0xffc4bc), y: 2, inset: true),
            ],
          ),
        ],
      ),
      ButtonKind.secondary => Look(
        under: [
          Surface(
            corners: corners,
            fills: [Skin.sheen(0xffffff3d, .48), Skin.down(0x1494ad, 0x0b7088)],
            shades: [
              ring(2.5, _edge),
              ledge(r(.3), rgb(0x07495c), 1),
              ledge(r(.3), _edge, 3.5),
              Skin.drop(r(.7), r(.9), 0x0b2f5238),
              Shade(rgb(0xb9f3f7), y: 2, inset: true),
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
        corners: Corners.circle,
        fills: [Skin.down(0xffffff, 0xffeec8)],
        shades: [
          ring(2.5, _edge),
          ledge(r(.26), _edge, 2.5),
          Shade(rgb(0xf0d39a), y: -3, inset: true),
        ],
      ),
    ],
  );
  @override
  List<Look> get tokens => [
    for (final (deep, light) in const [
      (0x0b7c94, 0x3cc0d8),
      (0x8a4bc0, 0xbd8ae8),
      (0x1259b0, 0x5aa0e8),
    ])
      Look(
        under: [
          Surface(
            place: Skin.inset(r(-.42), r(-.42), r(-.42)),
            corners: Corners.circle,
            fills: [
              Conic(
                [Colors.white, Colors.white, rgb(0xff6a4d), rgb(0xff6a4d)],
                degrees: const [0, 45, 45, 90],
                from: 22.5,
              ),
            ],
            shades: [ring(2.5, _edge)],
          ),
          Surface(
            corners: Corners.circle,
            fills: [
              Radial([rgb(light), rgb(deep)], y: .28),
            ],
            shades: [
              ring(2.5, _edge),
              Skin.drop(r(.6), r(.8), 0x0b2f5240),
              Shade(rgba(0xffffff88), y: 3, inset: true),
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
  Look avatar(AvatarTone tone) => Look(
    under: [
      Surface(
        corners: Corners.circle,
        fills: [
          switch (tone) {
            AvatarTone.plain => const Flat(Colors.white),
            AvatarTone.x => Skin.down(0xffb21f, 0xec431c),
            AvatarTone.o => Conic(
              [Colors.white, Colors.white, rgb(0x1f74d4), rgb(0x1f74d4)],
              degrees: const [0, 45, 45, 90],
              from: 22.5,
            ),
            AvatarTone.picked => Skin.down(0xffd95a, 0xff7a2e),
          },
        ],
        shades: tone == AvatarTone.picked
            ? [ring(2.5, _edge), ring(6, rgb(0x1fb5c9))]
            : [ring(2.5, _edge), ledge(r(.2), _edge, 2.5)],
      ),
      avatarFace(2, _edge),
    ],
  );
  @override
  Look turn(Color? tone) => Look(
    under: [
      Surface(
        corners: Corners.all(r(2)),
        fills: [Flat(rgb(0xfffdf6))],
        shades: [
          ring(2.5, _edge),
          ring(5, tone ?? rgb(0xf0cd86)),
          ring(7, _edge),
        ],
      ),
    ],
  );
  @override
  Look badge(Color level) => Look(
    under: [
      Surface(
        corners: Corners.all(r(1)),
        fills: [Flat(rgb(0xfffdf6))],
        shades: [ring(2, level)],
      ),
    ],
  );
  @override
  Look pip(bool on, Color level) => Look(
    under: [
      Surface(
        corners: Corners.circle,
        fills: [Flat(on ? level : rgb(0xc4d6da))],
        shades: [ring(1.5, _edge)],
      ),
    ],
  );
  @override
  Look get field => Look(
    under: [
      Surface(
        corners: Corners.all(r(1)),
        fills: [Flat(rgb(0xdceef0))],
        shades: [
          innerRing(2, _edge),
          Shade(rgba(0x0b2f5222), y: 4, blur: 4, inset: true),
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
          Radial([rgb(0x6fe0e0), rgb(0x0f86a0)], y: .25),
        ],
        shades: [
          ring(2.5, _edge),
          innerRing(r(.3), rgb(0xffd34e)),
          innerRing(r(.4), _edge),
          glow(r(1), rgb(0xffe27a)),
        ],
      ),
    ],
  );
  @override
  Color get well => rgb(0xcfe2e5);
  @override
  Look switchTrack(bool on) => Look(
    under: [
      Surface(
        corners: Corners.all(r(2)),
        fills: [on ? Skin.down(0x0f96ae, 0x3cc8d4) : Flat(rgb(0xb3c9cf))],
        shades: [innerRing(2.5, _edge)],
      ),
    ],
  );
  @override
  Look switchKnob(bool on) => Look(
    under: [
      Surface(
        corners: Corners.circle,
        fills: [on ? Skin.down(0xffffff, 0xffe08a) : const Flat(Colors.white)],
        shades: [ring(2.5, _edge)],
      ),
    ],
  );
  @override
  Color get sliderFill => rgb(0xff7a3c);
  @override
  Color get sliderRest => rgb(0xb3c9cf);
  @override
  Look get thumb => Look(
    under: [
      Surface(
        corners: Corners.circle,
        fills: [Skin.down(0xffffff, 0xffe08a)],
        shades: [ring(3, _edge), ledge(3, _edge, 3)],
      ),
    ],
  );

  /* A sandbox edged with rope, each cell a tide pool. */
  @override
  Look get board => Look(
    under: [
      Surface(
        corners: const Corners.share([.12]),
        fills: [
          const Grain(GrainTexture.sand, Size(240, 240)),
          Radial([rgb(0xfbe6b4), rgb(0xeec67c)], stops: const [0, .85], y: .15),
        ],
        shades: [
          ring(r(.3), rgb(0xfffaf0)),
          ring(r(.46), _edge),
          ledge(r(.8), rgb(0xc99a4e), r(.2)),
          ledge(r(.8), _edge, r(.46)),
          Shade(rgba(0x0b2f5255), y: r(1.8), blur: r(1.8), spread: r(.2)), //
        ],
      ),
    ],
  );
  @override
  Look get boardTrim => Look(
    under: [
      Surface(
        place: (h) => h.deflate(h.width * .015),
        corners: const Corners.share([.105]),
        stitch: Stitch(r(.32), rgb(0xb97f3a), StitchStyle.dashed),
        shades: [ring(1.5, rgba(0x8a5a22aa)), innerRing(1.5, rgba(0x8a5a22aa))],
      ),
    ],
  );
  @override
  Look cell(int i) => Look(
    under: [
      Surface(
        corners: const Corners.share([.26]),
        fills: [
          const Picture(waterRipples, cover: true),
          Radial(
            [rgb(0xb2f3ef), rgb(0x55ced8), rgb(0x2fb0c4)],
            stops: const [0, .7, 1],
            y: .25,
          ),
        ],
        shades: [
          innerRing(r(.2), rgb(0xf2feff)),
          Shade(rgba(0x0b6f8a66), y: r(.55), blur: r(.7), inset: true),
          Shade(rgba(0xffffff99), y: 2),
          Shade(rgba(0xb9853f88), y: -1), //
        ],
      ),
    ],
  );
  @override
  Look get winCell => Look(
    under: [
      Surface(
        corners: const Corners.share([.26]),
        fills: [
          Radial([rgb(0xfffbe0), rgb(0xffd34e)], stops: const [0, .78]),
        ],
        shades: [innerRing(r(.2), Colors.white), glow(r(1.4), rgb(0xfff3b0))],
      ),
    ],
  );
  @override
  double get dimCell => .7;
  @override
  double get dimSaturation => .7;
  @override
  List<Shade> pieceGlow(Mark m) => [Skin.drop(4, 2, 0x0b2f5255)];
  @override
  bool get glowOnPlates => true;
  @override
  List<Shade> get strikeGlow => [Skin.drop(3, 2, 0x0b2f5266)];
  @override
  List<Deco> decos({required bool compact}) => const [
    Deco(.3, left: -.11, top: -.12),
    Deco(.3, right: -.1, bottom: -.12),
  ];
  @override
  List<Shade> get decoShade => [Skin.drop(4, 3, 0x0b2f5244)];

  @override
  List<Fill> get backdrop => [
    Radial([rgba(0x0f7ba0d0), rgba(0x06324ff2)], y: .4),
  ];
  @override
  Look ribbon(Outcome o) => Look(
    under: [
      Surface(
        place: Skin.inset(r(.9), r(-1.6), r(-.5)),
        clip: tails,
        fills: [
          Linear(
            [Colors.white, Colors.white, rgb(0x1fb5c9), rgb(0x1fb5c9)],
            stops: [0, r(.9), r(.9), r(1.8)],
            angle: 90,
            px: true,
            repeating: true,
          ),
        ],
      ),
      Surface(
        corners: Corners.all(r(1.2)),
        fills: [
          if (o == Outcome.win) Skin.sheen(0xffffff44, .48),
          switch (o) {
            Outcome.win => Skin.down(0xff7a42, 0xde3f14),
            Outcome.loss => Skin.down(0x5f88a8, 0x345a7c),
            Outcome.draw => Skin.down(0x1494ad, 0x0b7088),
          },
        ],
        shades: [
          ring(3, _edge),
          ring(6, Colors.white),
          ring(8.5, _edge),
          Skin.drop(r(1), r(1.2), 0x00000066),
        ],
      ),
    ],
  );
  @override
  Conic get rays => Conic(
    [rgba(0xfff3b066), rgba(0xfff3b066), rgba(0xfff3b000), rgba(0xfff3b000)],
    degrees: const [0, 9, 9, 24],
  );
  @override
  CardSkin get card => CardSkin(
    corners: Corners.all(r(1.8)),
    frame: [
      ring(r(.28), rgb(0xfffaf0)),
      ring(r(.44), _edge),
      Shade(rgba(0x00000066), y: r(.8), blur: r(1.2), spread: r(.3)),
    ],
    picked: [
      ring(r(.28), rgb(0xffc92e)),
      ring(r(.44), _edge),
      glow(r(2), rgb(0xfff3b0), r(.4)),
    ],
    label: Linear([rgba(0x06324f00), rgba(0x06324fe6)], stops: const [0, .62]),
    font: font,
    name: Tone(rgb(0xffe08a)),
    chip: Look(
      under: [
        Surface(
          corners: Corners.all(r(2)),
          fills: [Skin.down(0xf0602c, 0xd13a10)],
          shades: [ring(2.5, Colors.white)],
        ),
      ],
    ),
    chipTone: Tone(Colors.white, [Shade(rgb(0x6d1d04), y: 1, blur: 2)]),
  );
}
