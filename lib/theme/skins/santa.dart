import 'package:flutter/material.dart';

import '../../art/vector.dart';
import '../../model/game.dart';
import '../../model/match.dart';
import '../../model/world.dart';
import '../skin.dart';
import '../surface.dart';

/// Pine-green enamel, candy-cane stripes and snow settling on every ledge.
class SantaSkin extends Skin {
  SantaSkin(super.rem);
  static final _edge = rgb(0x06251d),
      _pine = Skin.down(0x1c7352, 0x0e4a37),
      _wine = rgb(0x7a0c1a),
      _dark = rgb(0x4a0710),
      _night = rgb(0x06142c);
  static final _frost = rgba(0xd9f0e499);

  @override
  WorldId get id => WorldId.santa;
  @override
  String get font => 'Titan One';
  @override
  final palette = Palette(
    bg: rgb(0x0b2145),
    ink: rgb(0xffffff),
    dim: rgb(0xcfe8dc),
    accent: rgb(0xffd35c),
    x: rgb(0xff9a94),
    o: rgb(0x8ff0b4),
    good: rgb(0x8ff0b4),
    bad: rgb(0xffaaa5),
    easy: rgb(0x8ff0b4),
    medium: rgb(0xffd35c),
    hard: rgb(0xff9a94),
  );

  @override
  Tone makeTitle() => Tone(Colors.white, [
    Shade(rgb(0xa30f20), y: 2),
    Shade(_dark, y: 3),
    ...Skin.outline(1.5, _wine, 1),
    Skin.drop(5, 8, 0x00000088),
  ]);
  @override
  Tone get dock => Tone(null, [Shade(_night, y: 1, blur: 2), glow(6, _night)]);
  @override
  Tone get round =>
      Tone(Colors.white, [Shade(_night, y: 1, blur: 3), glow(8, _night)]);
  @override
  Tone get resultLine => round;
  @override
  Tone get versus => Tone(rgb(0xffd35c), [
    Shade(_wine, y: 2),
    Shade(_dark, y: 3),
    Shade(_wine, x: 1.5),
    Shade(_wine, x: -1.5),
    Skin.drop(0, r(.6), 0x00000099),
  ]);
  @override
  Tone buttonText(ButtonKind k) => Tone(Colors.white, [
    Shade(switch (k) {
      ButtonKind.secondary => rgb(0x083323),
      ButtonKind.danger => _dark,
      _ => _wine,
    }, y: 2),
  ]);
  @override
  Tone ribbonText(Outcome o) {
    final (a, b) = switch (o) {
      Outcome.win => (_wine, _dark),
      Outcome.loss => (rgb(0x1c3d5c), rgb(0x10263c)),
      Outcome.draw => (rgb(0x083323), rgb(0x062a21)),
    };
    return Tone(Colors.white, [Shade(a, y: 2), Shade(b, y: 3)]);
  }

  @override
  LogoTone get logo => LogoTone(
    colors: [Colors.white, rgb(0xffe08a), Colors.white],
    shades: (em) => [
      Shade(_wine, y: -1.5),
      Shade(_wine, x: 1.5),
      Shade(_wine, x: -1.5),
      Shade(rgb(0xe3202e), y: .04 * em),
      Shade(rgb(0xc4162a), y: .08 * em),
      Shade(_wine, y: .12 * em), //
      Shade(rgba(0x00000099), y: .2 * em, blur: .25 * em),
    ],
    tilt: const [-4, 0, 4],
    lift: const [0, -.07, 0],
  );
  @override
  Color? scoreColor(Mark m) => Colors.white;
  @override
  Color turnText(Color? tone) => Colors.white;
  @override
  Color turnTone(Mark m) => rgb(m == Mark.x ? 0xe3202e : 0x23995f);

  @override
  late final icon = IconInk(color: rgb(0xffd35c), edge: _edge);
  @override
  IconInk buttonIcon(ButtonKind k) =>
      k == ButtonKind.primary || k == ButtonKind.play
      ? icon.copyWith(color: rgb(0xffe08a))
      : icon;
  @override
  Color? get tokenIcon => Colors.white;
  @override
  Color? get dangerIcon => palette.bad;
  @override
  Color? get medalIcon => rgb(0xfff3c0);

  /// Snow lying along a top edge, with a scalloped hem.
  Surface _snow({
    required double top,
    required double side,
    required double height,
    required double radius,
    required Size bump,
    required double pitch,
    required double bank,
    required double hem,
    List<Shade> shade = const [],
  }) => Surface(
    place: (h) => Rect.fromLTRB(
      h.left + side,
      h.top + top,
      h.right - side,
      h.top + top + height,
    ),
    corners: Corners([radius, radius, 0, 0]),
    silhouette: shade,
    fills: [
      Radial(
        const [Colors.white, Color(0x00ffffff)],
        stops: const [.95, 1],
        y: 0,
        circle: false,
        radius: bump,
        tile: Size(pitch, hem),
        at: Offset(0, bank * .9),
        repeatY: false,
      ),
      Linear(
        const [Colors.white, Colors.white],
        tile: Size(double.infinity, bank),
        repeatX: false,
        repeatY: false,
      ),
    ],
  );
  Surface _ledgeSnow(
    double top,
    double side,
    double radius, [
    List<Shade> shade = const [],
  ]) => _snow(
    top: r(top),
    side: r(side),
    height: r(.85),
    radius: r(radius),
    bump: Size(r(.78), r(.5)),
    pitch: r(1.55),
    bank: r(.34),
    hem: r(.55),
    shade: shade,
  );

  @override
  Look panel(PanelKind kind, Color mark) {
    final level = kind == PanelKind.level || kind == PanelKind.levelPicked;
    final Fill inside = switch (kind) {
      PanelKind.plateWinner => Skin.down(0xc81f30, 0x8e1022),
      PanelKind.levelPicked => Linear(
        [mix(mark, .4, rgb(0x0e4a37)), rgb(0x1c7352)],
        stops: const [0, .75],
        angle: 90,
      ),
      _ => _pine,
    };
    return Look(
      under: [
        Surface(
          corners: Corners.all(r(1.2)),
          fills: [
            level ? edgeStripe(mark) : Skin.sheen(0xffffff1f, .45),
            inside,
          ],
          shades: switch (kind) {
            PanelKind.plateActive => [
              ring(2.5, Colors.white),
              ring(6, mark),
              glow(r(1.5), mark, 2),
            ],
            PanelKind.plateWinner => [
              ring(2.5, Colors.white),
              ring(6, rgb(0xffd35c)),
              glow(r(2), rgb(0xffd35c)),
            ],
            PanelKind.levelPicked => [
              ring(2.5, Colors.white),
              ring(6, mark),
              glow(r(1.6), mark),
            ],
            _ => [
              ring(2.5, rgb(0xd9f0e4)),
              ledge(r(.34), rgb(0x7fae9a), 2.5),
              Skin.drop(r(.9), r(1.2), 0x00000077),
            ],
          },
        ),
        _ledgeSnow(-.34, .75, .5, [Skin.drop(2, 1, 0x00000033)]),
      ],
    );
  }

  @override
  Look button(ButtonKind k) => switch (k) {
    ButtonKind.primary || ButtonKind.play => Look(
      under: [
        Surface(
          corners: Corners.all(r(1.6)),
          fills: [Skin.sheen(0xffffff4d, .46), Skin.down(0xf23a48, 0xb9132a)],
          shades: [
            ring(3, Colors.white),
            ledge(r(.42), rgb(0xc3d9e6), 3),
            Skin.drop(r(1), r(1.2), 0x00000077),
          ],
        ),
        _ledgeSnow(-.4, 1.1, .6),
      ],
    ),
    _ => Look(
      under: [
        Surface(
          corners: Corners.all(r(1.1)),
          fills: k == ButtonKind.danger
              ? [Skin.sheen(0xffffff33, .48), Skin.down(0xa8283a, 0x6d0f20)]
              : [Skin.sheen(0xffffff40, .48), Skin.down(0x2f9a6a, 0x14603f)],
          shades: [
            ring(2.5, Colors.white),
            ledge(r(.32), rgb(0xa9cfc0), 2.5),
            Skin.drop(r(.7), r(.9), 0x00000066),
          ],
        ),
      ],
    ),
  };
  @override
  Look get iconButton => Look(
    under: [
      Surface(
        corners: Corners.circle,
        fills: [Skin.sheen(0xffffff40, .5), Skin.down(0xe8303f, 0xa81024)],
        shades: [
          ring(3, Colors.white),
          ledge(r(.26), rgb(0xc3d9e6), 3),
          Skin.drop(r(.5), r(.6), 0x00000066),
        ],
      ),
    ],
  );

  /// Glass baubles with a cap.
  @override
  List<Look> get tokens => [
    for (final (deep, light) in const [
      (0xa80f22, 0xff5a62),
      (0x14603f, 0x4cc48a),
      (0x6a3a9c, 0xb98ae8),
    ])
      Look(
        under: [
          Surface(
            corners: Corners.circle,
            fills: [
              const Radial(
                [Colors.white, Colors.white, Color(0x00ffffff)],
                stops: [0, .07, .16],
                x: .32,
                y: .26,
              ),
              Radial(
                [rgb(light), rgb(deep)],
                stops: const [0, .72],
                x: .42,
                y: .34,
              ),
            ],
            shades: [
              ring(2, rgba(0xffffffb3)),
              Skin.drop(r(.5), r(.7), 0x00000077),
            ],
          ),
          Surface(
            place: (h) => Rect.fromLTWH(
              h.center.dx - r(.475),
              h.top - r(.42),
              r(.95),
              r(.5),
            ),
            corners: Corners([r(.2), r(.2), 0, 0]),
            fills: [
              Linear(
                [rgb(0xb8791a), rgb(0xffe08a), rgb(0xb8791a)],
                stops: const [0, .45, 1],
                angle: 90,
              ),
            ],
          ),
        ],
      ),
  ];

  @override
  double get avatarPadding => r(.24);
  Linear _cane([Size? tile]) => Linear(
    [rgb(0xe3202e), rgb(0xe3202e), Colors.white, Colors.white],
    stops: [0, r(.7), r(.7), r(1.4)],
    angle: -45,
    px: true,
    repeating: true,
    tile: tile,
  );
  @override
  Look avatar(AvatarTone tone) => Look(
    under: [
      Surface(
        corners: Corners.circle,
        // The mark rims are tiled in the same squares as the candy cane.
        fills: [
          switch (tone) {
            AvatarTone.plain => _cane(Size.square(r(1.98))),
            AvatarTone.x => _rim(0xff7a7a, 0xc4162a),
            AvatarTone.o => _rim(0x8ff0b4, 0x1c8a54),
            AvatarTone.picked => _rim(0xfff0a8, 0xffbf33),
          },
        ],
        shades: tone == AvatarTone.picked
            ? [
                ring(2, Colors.white),
                ring(5, rgb(0xffd35c)),
                glow(r(1.1), rgb(0xffd35c)),
              ]
            : [
                ring(2, Colors.white),
                Shade(rgba(0x00000077), y: r(.2), blur: r(.35), spread: 1),
              ],
      ),
      avatarFace(2, Colors.white),
    ],
  );
  Linear _rim(int a, int b) =>
      Linear([rgb(a), rgb(b)], tile: Size.square(r(1.98)));

  @override
  Look turn(Color? tone) => Look(
    under: [
      Surface(
        corners: Corners.all(r(2)),
        fills: [Flat(rgba(0x0a2b3df2))],
        shades: [
          ring(2.5, Colors.white),
          ring(5, tone ?? rgb(0xffd35c)),
          Shade(rgba(0x00000055), y: r(.4), blur: r(.8), spread: 3),
        ],
      ),
    ],
  );
  @override
  Look badge(Color level) => Look(
    under: [
      Surface(
        corners: Corners.all(r(1)),
        fills: [Flat(rgba(0x0a2b3de6))],
        shades: [ring(2, level)],
      ),
    ],
  );
  @override
  Look pip(bool on, Color level) => Look(
    under: [
      Surface(
        corners: Corners.circle,
        fills: [Flat(on ? level : well)],
        shades: [on ? glow(r(.4), level) : innerRing(1.5, rgba(0xd9f0e480))],
      ),
    ],
  );
  @override
  Look get field => Look(
    under: [
      Surface(
        corners: Corners.all(r(1)),
        fills: [Flat(well)],
        shades: [innerRing(2, _frost)],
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
            [rgb(0xffb0ac), rgb(0xe3202e), rgb(0xa30f20)],
            stops: const [0, .45, 1],
            x: .34,
            y: .26,
          ),
        ],
        shades: [
          ring(2.5, Colors.white),
          innerRing(r(.3), rgb(0xffd35c)),
          glow(r(1), rgba(0xffd35c99)),
        ],
      ),
    ],
  );
  @override
  Color get well => rgb(0x062a21);
  @override
  Look switchTrack(bool on) => Look(
    under: [
      Surface(
        corners: Corners.all(r(2)),
        fills: [on ? Skin.down(0xb9132a, 0xf23a48) : Flat(well)],
        shades: [innerRing(2, on ? Colors.white : _frost)],
      ),
    ],
  );
  @override
  Look switchKnob(bool on) => Look(
    under: [
      on
          ? Surface(
              corners: Corners.circle,
              fills: [
                Radial([Colors.white, rgb(0xd6e8f2)], x: .4, y: .32),
              ],
              shades: [Skin.drop(1, 3, 0x00000066)],
            )
          : Surface(corners: Corners.circle, fills: [Flat(rgb(0x9fc0b2))]),
    ],
  );
  @override
  Look get thumb => Look(
    under: [
      Surface(
        corners: Corners.circle,
        fills: [
          Radial(
            [rgb(0xff9a94), rgb(0xe3202e), rgb(0xa30f20)],
            stops: const [0, .55, 1],
            x: .38,
            y: .3,
          ),
        ],
        shades: [
          ring(3, Colors.white),
          Shade(rgba(0x00000066), y: 2, blur: 5, spread: 3),
        ],
      ),
    ],
  );

  /* A candy-cane frame holding nine panes of fresh snow. */
  @override
  Look get board => Look(
    under: [
      Surface(
        corners: const Corners.share([.09]),
        padding: .042,
        fills: [Flat(rgb(0x0d4a37)), _cane()],
        shades: [
          ring(r(.22), Colors.white),
          ledge(r(.7), rgb(0xb9d2e2), r(.22)),
          Skin.drop(r(1.7), r(2), 0x00000099),
          innerRing(r(.14), rgba(0x7a0c1a66)),
        ],
      ),
    ],
  );
  @override
  Look get boardTrim => Look(
    under: [
      Surface(
        place: (h) => Rect.fromLTRB(
          h.left + h.width * .07,
          h.top - r(.6),
          h.right - h.width * .07,
          h.top + r(.75),
        ),
        corners: Corners([r(1), r(1), 0, 0]),
        silhouette: [Skin.drop(3, 2, 0x00000044)],
        fills: [
          Radial(
            const [Colors.white, Color(0x00ffffff)],
            stops: const [.96, 1],
            y: 0,
            circle: false,
            radius: Size(r(1.2), r(.7)),
            tile: Size(r(2.4), r(.75)),
            at: Offset(0, r(.6)),
            repeatY: false,
          ),
          Linear(
            const [Colors.white, Colors.white],
            tile: Size(double.infinity, r(.64)),
            repeatX: false,
            repeatY: false,
          ),
        ],
      ),
    ],
  );
  @override
  bool get trimOnTop => true;
  @override
  Look cell(int i) => Look(
    under: [
      Surface(
        corners: const Corners.share([.18]),
        fills: [
          Radial(
            [Colors.white, rgb(0xe6f3fc), rgb(0xb9d9ee)],
            stops: const [0, .6, 1],
            y: .3,
          ),
        ],
        shades: [
          ring(r(.14), _edge),
          Shade(rgba(0x6fa3c466), y: r(.28), blur: r(.5), inset: true),
          innerRing(r(.14), Colors.white),
        ],
      ),
    ],
  );
  @override
  Look get winCell => Look(
    under: [
      Surface(
        corners: const Corners.share([.18]),
        fills: [
          Radial([rgb(0xfffbe0), rgb(0xffd35c)]),
        ],
        shades: [ring(r(.16), Colors.white), glow(r(1.6), rgb(0xffd35c))],
      ),
    ],
  );
  @override
  List<Shade> pieceGlow(Mark m) => [Skin.drop(4, 2, 0x1b4a6a66)];
  @override
  List<Shade> get strikeGlow => [
    Skin.drop(2, 2, 0x00000055),
    glow(8, rgb(0xffe08a)),
  ];
  @override
  List<Deco> decos({required bool compact}) => const [
    Deco(.3, left: -.1, top: -.13),
    Deco(.27, right: -.09, bottom: -.12),
  ];
  @override
  List<Shade> get decoShade => [Skin.drop(5, 4, 0x00000088)];

  @override
  List<Fill> get backdrop => [
    Radial([rgba(0x1c4a78d9), rgba(0x050f22f2)], stops: const [0, .78], y: .38),
  ];
  @override
  Look ribbon(Outcome o) => Look(
    under: [
      Surface(
        place: Skin.inset(r(.7), r(-1.4), r(-.6)),
        clip: tails,
        fills: [
          switch (o) {
            Outcome.win => _pine,
            Outcome.loss => Flat(rgb(0x1c3d5c)),
            Outcome.draw => Flat(rgb(0x8e1022)),
          },
        ],
      ),
      Surface(
        corners: Corners.all(r(1)),
        fills: [
          Skin.sheen(0xffffff40, .46),
          switch (o) {
            Outcome.win => Skin.down(0xf23a48, 0xb9132a),
            Outcome.loss => Skin.down(0x5f8fb5, 0x2f5a80),
            Outcome.draw => Skin.down(0x2f9a6a, 0x14603f),
          },
        ],
        shades: [
          ring(3, Colors.white),
          ledge(r(.38), rgb(0xc3d9e6), 3),
          Skin.drop(r(1), r(1.3), 0x00000088),
        ],
      ),
    ],
  );
  @override
  Conic get rays => Conic(
    [rgba(0xffe9a855), rgba(0xffe9a855), rgba(0xffe9a800), rgba(0xffe9a800)],
    degrees: const [0, 9, 9, 24],
  );
  @override
  CardSkin get card => CardSkin(
    spills: true,
    corners: Corners.all(r(1.5)),
    frame: [
      ring(r(.3), Colors.white),
      ring(r(.5), rgb(0xe3202e)),
      Shade(rgba(0x00000088), y: r(.8), blur: r(1.2), spread: r(.3)),
    ],
    picked: [
      ring(r(.3), rgb(0xffe08a)),
      ring(r(.5), rgb(0xe3202e)),
      glow(r(2), rgb(0xffd35c), r(.45)),
    ],
    label: Linear([rgba(0x06142c00), rgba(0x06142ce6)], stops: const [0, .6]),
    font: font,
    name: Tone(Colors.white, [Shade(rgb(0xc4162a), y: 2)]),
    chip: Look(
      under: [
        Surface(
          corners: Corners.all(r(2)),
          fills: [Skin.down(0xf23a48, 0xb9132a)],
          shades: [ring(2.5, Colors.white)],
        ),
      ],
    ),
  );
}
