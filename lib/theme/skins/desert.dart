import 'package:flutter/material.dart';

import '../../art/vector.dart';
import '../../art/worlds/sprites.dart';
import '../../model/game.dart';
import '../../model/match.dart';
import '../../model/world.dart';
import '../skin.dart';
import '../surface.dart';

/// Glazed lapis tiles framed in brass, terracotta buttons, a sandstone board.
class DesertSkin extends Skin {
  DesertSkin(super.rem);
  static final _edge = rgb(0x062a3d),
      _brass = rgb(0xf2bd4e),
      _rust = rgb(0x5a1f0a),
      _brown = rgb(0x5a2a08),
      _title = rgb(0x5a2410);
  static final _tile = Skin.down(0x1b7396, 0x0d4866),
      _clay = Skin.down(0xdd7a42, 0xa9471f);

  @override
  WorldId get id => WorldId.desert;
  @override
  String get font => 'Kavoon';
  @override
  final palette = Palette(
    bg: rgb(0xb5632c),
    ink: rgb(0xfff5df),
    dim: rgb(0xc4e4ea),
    accent: rgb(0xffcf57),
    x: rgb(0xa9ea74),
    o: rgb(0xffa97c),
    good: rgb(0xa9ea74),
    bad: rgb(0xffa595),
    easy: rgb(0xa9ea74),
    medium: rgb(0xffcf57),
    hard: rgb(0xff9a78),
  );

  @override
  Tone makeTitle() => Tone(rgb(0xfff0c8), [
    Shade(rgb(0x7a3212), y: 2),
    Shade(rgb(0x4a1c08), y: 3),
    ...Skin.outline(1.5, _title),
    Skin.drop(5, 8, 0x3a140688),
  ]);
  @override
  Tone get dock =>
      Tone(null, [Shade(_title, y: 1), glow(4, _title), glow(4, _title)]);
  @override
  Tone get round => Tone(rgb(0xfff5df), [
    Shade(_title, y: 1),
    glow(5, _title),
    glow(5, _title),
  ]);
  @override
  Tone get resultLine => Tone(rgb(0xfff5df), [Skin.drop(1, 3, 0x2a0f06ff)]);
  @override
  Tone get versus => Tone(rgb(0xffcf57), [
    Shade(_rust, y: 2),
    Shade(_rust, y: 3),
    ...Skin.outline(1.5, _rust, 1),
  ]);
  @override
  Tone buttonText(ButtonKind k) =>
      k == ButtonKind.primary || k == ButtonKind.play
      ? Tone(rgb(0x4a1c08), [Shade(rgb(0xfff3b8), y: 1)])
      : Tone(rgb(0xfff5df), [Shade(_rust, y: 2)]);
  @override
  Tone ribbonText(Outcome o) => Tone(rgb(0xfff8e0), [
    Shade(_edge, y: 2),
    Shade(_edge, y: 3),
    glow(4, _edge),
  ]);
  @override
  LogoTone get logo => LogoTone(
    ramp: Linear(
      [rgb(0xfffbe0), rgb(0xffd75e), rgb(0xf2872a)],
      stops: const [.12, .48, .88],
    ),
    shades: (_) => [
      Shade(_rust, x: 1.5),
      Shade(_rust, x: -1.5),
      Shade(_rust, y: -1),
      Shade(_rust, y: 3),
      Skin.drop(4, 5, 0x3a140688),
    ],
    padding: const EdgeInsets.fromLTRB(.04, .05, .04, .14),
    tilt: const [-4, 0, 4],
    lift: const [0, -.07, 0],
  );

  @override
  late final icon = IconInk(color: rgb(0xffcf57), edge: _edge);
  @override
  IconInk buttonIcon(ButtonKind k) =>
      k == ButtonKind.primary || k == ButtonKind.play
      ? icon.copyWith(color: rgb(0x17809a), bodyEdge: rgb(0xfff3c8))
      : icon.copyWith(color: rgb(0xffdf8a));
  @override
  Color? get tokenIcon => rgb(0xfff3cf);

  @override
  Look panel(PanelKind kind, Color mark) {
    final level = kind == PanelKind.level || kind == PanelKind.levelPicked,
        won = kind == PanelKind.plateWinner;
    return Look(
      under: [
        Surface(
          corners: Corners.all(r(1)),
          fills: won
              ? [Skin.sheen(0xffffff33, .46), Skin.down(0xc96a24, 0x8a3a12)]
              : [
                  if (level) edgeStripe(mark),
                  Skin.sheen(0xffffff26, .46),
                  _tile,
                ],
          shades: switch (kind) {
            PanelKind.plateActive => [
              ring(3, mark),
              ring(5, _edge),
              glow(r(1.4), mark),
              ledge(r(.36), rgb(0x8a4f16), 5),
            ],
            PanelKind.plateWinner => [
              ring(3, rgb(0xffe27a)),
              ring(5, _brown),
              glow(r(2), rgb(0xffe27a)),
            ],
            PanelKind.levelPicked => [
              ring(3, mark),
              ring(5, _edge),
              glow(r(1.6), mark),
              ledge(r(.36), rgb(0x8a4f16), 5),
            ],
            _ => [
              ring(2.5, _brass),
              ring(4.5, rgb(0x6b3a0e)),
              ledge(r(.36), rgb(0x8a4f16), 4.5),
              Skin.drop(r(.95), r(1.2), 0x3a140677),
            ],
          },
        ),
        Surface(
          place: Skin.inset(r(.3), level ? r(.8) : r(.3), r(.3), r(.3)),
          corners: Corners.all(r(.7)),
          fills: [
            for (final (x, y) in const [
              (0.0, 0.0),
              (1.0, 0.0),
              (0.0, 1.0),
              (1.0, 1.0),
            ])
              Radial(
                [_brass, _brass.withValues(alpha: 0)],
                stops: [r(.42), r(.46)],
                px: true,
                x: x,
                y: y,
                radius: Size.square(r(.5)),
              ),
          ],
          shades: [innerRing(1.5, rgba(0xf2bd4e66))],
        ),
      ],
    );
  }

  @override
  Look button(ButtonKind k) {
    final corners = Corners.all(r(1)), danger = rgb(0x450810);
    return switch (k) {
      ButtonKind.primary || ButtonKind.play => Look(
        under: [
          Surface(
            corners: corners,
            fills: [Skin.sheen(0xffffff88, .46), Skin.down(0xffdc66, 0xf39a22)],
            shades: [
              ring(3, _brown),
              ledge(r(.42), rgb(0xb4620f), 1),
              ledge(r(.42), _brown, 4),
              Skin.drop(r(1), r(1.2), 0x3a140666),
              Shade(rgb(0xfffbe0), y: 2, inset: true),
            ],
          ),
        ],
        over: [
          if (k == ButtonKind.play)
            Surface(
              place: (h) => Rect.fromLTWH(
                h.right + r(.9) - r(3.4),
                h.top - r(1.5),
                r(3.4),
                r(3.4),
              ),
              fills: const [Picture(cactusFlower)],
            ),
        ],
      ),
      ButtonKind.danger => Look(
        under: [
          Surface(
            corners: corners,
            fills: [Skin.sheen(0xffffff2e, .48), Skin.down(0xcf3a34, 0x8e1620)],
            shades: [
              ring(2.5, danger),
              ledge(r(.3), rgb(0x5e0d16), 1),
              ledge(r(.3), danger, 3.5),
              Shade(rgb(0xffb8a8), y: 2, inset: true),
            ],
          ),
        ],
      ),
      ButtonKind.secondary => Look(
        under: [
          Surface(
            corners: corners,
            fills: [Skin.sheen(0xffffff33, .48), _clay],
            shades: [
              ring(2.5, _rust),
              ledge(r(.3), rgb(0x742c10), 1),
              ledge(r(.3), _rust, 3.5),
              Skin.drop(r(.7), r(.9), 0x3a140655),
              Shade(rgb(0xffcf9e), y: 2, inset: true),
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
        fills: [Skin.sheen(0xffffff2e, .48), _clay],
        shades: [
          ring(2.5, _brass),
          ring(4.5, _rust),
          ledge(r(.24), _rust, 4.5),
        ],
      ),
    ],
  );
  @override
  List<Look> get tokens => [
    for (final (deep, light) in const [
      (0xa9471f, 0xef9152),
      (0x0d6a78, 0x2fc0b4),
      (0x5a2f86, 0xa878d8),
    ])
      Look(
        under: [
          Surface(
            turn: 45,
            scale: .84,
            corners: Corners.all(r(.8)),
            fills: [
              Linear(
                [rgba(0xffffff44), rgba(0xffffff00)],
                stops: const [0, .5],
                angle: 135,
              ),
              Linear([rgb(light), rgb(deep)], angle: 135),
            ],
            shades: [
              ring(2.5, _brass),
              ring(4.5, rgb(0x6b3a0e)),
              Shade(rgba(0x3a140688), x: r(.3), y: r(.3), blur: r(.7)),
            ],
          ),
        ],
      ),
  ];
  @override
  double get tokenSize => r(3);
  @override
  EdgeInsets get tokenMargin => EdgeInsets.fromLTRB(r(.5), r(.4), r(.5), r(.5));

  @override
  Look avatar(AvatarTone tone) => Look(
    under: [
      Surface(
        corners: Corners.circle,
        fills: [
          switch (tone) {
            AvatarTone.plain => Skin.down(0xffe08a, 0xc47a1a),
            AvatarTone.x => Skin.down(0xc8ff96, 0x2f9a44),
            AvatarTone.o => Skin.down(0xffc08a, 0xd94a1c),
            AvatarTone.picked => Skin.down(0xaefff0, 0x1f9a94),
          },
        ],
        shades: tone == AvatarTone.picked
            ? [ring(2.5, _edge), ring(6, rgb(0x6fe3d2))]
            : [ring(2.5, _brown)],
      ),
      avatarFace(2, _brown),
    ],
  );
  @override
  Look turn(Color? tone) => Look(
    under: [
      Surface(
        corners: Corners.all(r(2)),
        fills: [_tile],
        shades: [ring(2.5, tone ?? _brass), ring(4.5, _edge)],
      ),
    ],
  );
  @override
  Look badge(Color level) => Look(
    under: [
      Surface(
        corners: Corners.all(r(1)),
        fills: [Flat(rgb(0x0a3d57))],
        shades: [ring(2, level)],
      ),
    ],
  );
  @override
  Look pip(bool on, Color level) => Look(
    under: [
      Surface(
        turn: 45,
        scale: .85,
        corners: Corners.all(2),
        fills: [Flat(on ? level : well)],
        shades: [ring(1.5, rgb(0x041d2b))],
      ),
    ],
  );
  @override
  Look get field => Look(
    under: [
      Surface(
        corners: Corners.all(r(.9)),
        fills: [Flat(well)],
        shades: [
          innerRing(1.5, rgba(0xf2bd4e88)),
          Shade(rgb(0x041d2b), y: 3, blur: 5, inset: true),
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
          Radial([rgb(0x45d0c2), rgb(0x0d6a78)], y: .25),
        ],
        shades: [
          ring(2.5, _brown),
          innerRing(r(.3), _brass),
          glow(r(1), rgba(0xffe27a88)),
        ],
      ),
    ],
  );
  @override
  Color get well => rgb(0x07324a);
  @override
  Look switchTrack(bool on) => Look(
    under: [
      Surface(
        corners: Corners.all(r(2)),
        fills: [on ? Skin.down(0x17808a, 0x2fc0b4) : Flat(well)],
        shades: [innerRing(2, rgba(0xf2bd4e88))],
      ),
    ],
  );
  @override
  Look switchKnob(bool on) => Look(
    under: [
      Surface(
        corners: Corners.circle,
        fills: [
          on ? Skin.down(0xfff0a8, 0xf2a92e) : Skin.down(0xb8ccd4, 0x6f8f9c),
        ],
        shades: [ring(2, rgb(0x041d2b))],
      ),
    ],
  );
  @override
  Look get thumb => Look(
    under: [
      Surface(
        corners: Corners.circle,
        fills: [
          Radial(
            [rgb(0xfff3b8), rgb(0xf2a92e), rgb(0xb86a14)],
            stops: const [0, .65, 1],
            x: .38,
            y: .3,
          ),
        ],
        shades: [ring(3, _edge)],
      ),
    ],
  );

  /* A sandstone slab studded with turquoise, each cell a shallow bed of raked sand. */
  @override
  Look get board => Look(
    under: [
      Surface(
        corners: const Corners.share([.1]),
        fills: [
          Radial([rgb(0xf7d79c), rgb(0xdca25c)], stops: const [0, .85], y: .12),
        ],
        shades: [
          ring(r(.22), _brass),
          ring(r(.42), rgb(0x5a2a10)),
          ledge(r(.8), rgb(0xa9652c), r(.2)),
          ledge(r(.8), rgb(0x5a2a10), r(.42)),
          Skin.drop(r(1.8), r(1.8), 0x3a140677),
          Shade(rgb(0xfff3cf), y: 2, inset: true), //
        ],
      ),
    ],
  );
  @override
  Look get boardTrim => Look(
    under: [
      Surface(
        place: (h) => h.deflate(h.width * .012),
        corners: const Corners.share([.09]),
        stitch: Stitch(r(.34), rgb(0x14808f), StitchStyle.dotted),
      ),
    ],
  );
  @override
  Look cell(int i) => Look(
    under: [
      Surface(
        corners: const Corners.share([.2]),
        fills: [
          const Picture(sandRipples, cover: true),
          Radial([rgb(0xfff0c8), rgb(0xf0cb8c)], stops: const [0, .85], y: .78),
        ],
        shades: [
          Shade(rgba(0x8a4f2299), y: r(.45), blur: r(.6), inset: true),
          innerRing(2.5, rgb(0x8a4f22)),
          Shade(rgb(0xfff0c8), y: 2), //
        ],
      ),
    ],
  );
  @override
  Look get winCell => Look(
    under: [
      Surface(
        corners: const Corners.share([.2]),
        fills: [
          Radial([rgb(0xfffbe0), rgb(0xffcf57)], stops: const [0, .78]),
        ],
        shades: [innerRing(3, Colors.white), glow(r(1.5), rgb(0xffe27a))],
      ),
    ],
  );
  @override
  List<Shade> pieceGlow(Mark m) => [Skin.drop(4, 2, 0x5a2a1066)];
  @override
  bool get glowOnPlates => true;
  @override
  List<Shade> get strikeGlow => [Skin.drop(3, 2, 0x062a3d77)];
  @override
  List<Deco> decos({required bool compact}) => const [
    Deco(.33, left: -.11, top: -.17),
    Deco(.33, right: -.11, bottom: -.12),
  ];
  @override
  List<Shade> get decoShade => [Skin.drop(4, 3, 0x3a140666)];

  @override
  List<Fill> get backdrop => [
    Radial([rgba(0x6b2f1ccc), rgba(0x1c0c14f0)], y: .4),
  ];
  @override
  Look ribbon(Outcome o) => Look(
    under: [
      Surface(
        place: Skin.inset(r(.9), r(-1.5), r(-.5)),
        clip: tails,
        fills: [Skin.down(0xc4612a, 0x8a3a12)],
      ),
      Surface(
        corners: Corners.all(r(1)),
        fills: [
          Skin.sheen(o == Outcome.win ? 0xffffff40 : 0xffffff2e, .48),
          switch (o) {
            Outcome.win => Skin.down(0x22a39f, 0x0d5f74),
            Outcome.loss => Skin.down(0xb8804a, 0x6b4020),
            Outcome.draw => Skin.down(0x8a5ab0, 0x4a2a78),
          },
        ],
        shades: [
          ring(3, _brass),
          ring(5.5, _brown),
          ledge(r(.4), _brown, 5.5),
          Skin.drop(r(1.2), r(1.2), 0x00000066),
        ],
      ),
    ],
  );
  @override
  Conic get rays => Conic(
    [rgba(0xffe27a4d), rgba(0xffe27a4d), rgba(0xffe27a00), rgba(0xffe27a00)],
    degrees: const [0, 9, 9, 24],
  );
  @override
  CardSkin get card => CardSkin(
    corners: Corners.all(r(1.4)),
    frame: [
      ring(r(.26), _brass),
      ring(r(.44), rgb(0x5a2a10)),
      Shade(rgba(0x00000066), y: r(.8), blur: r(1.2), spread: r(.3)),
    ],
    picked: [
      ring(r(.3), rgb(0x6fe3d2)),
      ring(r(.48), _edge),
      glow(r(2), rgb(0xffe27a), r(.4)),
    ],
    label: Linear([rgba(0x2a120800), rgba(0x2a1208e6)], stops: const [0, .62]),
    font: font,
    name: Tone(rgb(0xffdc7a)),
    chip: Look(
      under: [
        Surface(
          corners: Corners.all(r(.9)),
          fills: [Skin.down(0xffdc66, 0xf39a22)],
          shades: [ring(2.5, _brown)],
        ),
      ],
    ),
    chipTone: Tone(rgb(0x4a1c08)),
  );
}
