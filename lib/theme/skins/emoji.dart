import 'package:flutter/material.dart';

import '../../art/vector.dart';
import '../../art/worlds/sprites.dart';
import '../../model/game.dart';
import '../../model/match.dart';
import '../../model/world.dart';
import '../skin.dart';
import '../surface.dart';

/// Velvet, gold trim, marquee bulbs, ticket-stub panels and film strip.
class EmojiSkin extends Skin {
  EmojiSkin(super.rem);
  static final _edge = rgb(0x1c040d),
      _gold = Skin.down(0xffe98a, 0xe8971a),
      _velvet = Skin.down(0x541632, 0x360a20),
      _trim = rgb(0xa8743a),
      _toffee = rgb(0x4a2200);
  static final _deep = rgb(0x360a20);

  @override
  WorldId get id => WorldId.emoji;
  @override
  String get font => 'Luckiest Guy';
  @override
  final palette = Palette(
    bg: rgb(0x2a0716),
    ink: rgb(0xfff6e0),
    dim: rgb(0xf0c9b8),
    accent: rgb(0xffd23d),
    x: rgb(0xff7a6b),
    o: rgb(0xffd23d),
    good: rgb(0x7be07a),
    bad: rgb(0xff8a7a),
    easy: rgb(0x7be07a),
    medium: rgb(0xffb03d),
    hard: rgb(0xff7a6b),
  );

  @override
  Tone makeTitle() => Tone(rgb(0xfff6e0), [
    Shade(rgb(0x4a0510), y: 2),
    Shade(_edge, y: 3),
    ...Skin.outline(1.5, _edge, 1),
    Skin.drop(4, 9, 0x000000aa),
  ], .03);
  @override
  Tone get dock =>
      Tone(null, [glow(5, _edge), Shade(_edge, y: 1, blur: 2), glow(5, _edge)]);
  @override
  Tone get round => Tone(rgb(0xfff6e0), [
    Skin.drop(1, 3, 0x000000ff),
    Skin.drop(0, 8, 0x000000ff),
  ]);
  @override
  Tone get resultLine => round;
  @override
  Tone get versus => Tone(rgb(0xffd23d), [
    Shade(rgb(0x7e0c22), y: 2),
    Shade(_edge, y: 3),
    Shade(_edge, x: 1.5),
    Shade(_edge, x: -1.5),
    Skin.drop(0, r(.6), 0x000000aa),
  ]);
  @override
  Tone buttonText(ButtonKind k) => switch (k) {
    ButtonKind.primary ||
    ButtonKind.play => Tone(_toffee, [Shade(rgb(0xfff3a8), y: 1)], .03),
    ButtonKind.danger => Tone(Colors.white, [Shade(rgb(0x5a0612), y: 2)], .03),
    ButtonKind.secondary => Tone(Colors.white, [
      Shade(rgb(0x0f2c60), y: 2),
    ], .03),
  };
  @override
  Tone ribbonText(Outcome o) => switch (o) {
    Outcome.win => Tone(rgb(0xffdb3d), [
      Shade(rgb(0x7e0c22), y: 2),
      glow(r(.5), rgba(0xffb03d99)),
    ]),
    Outcome.loss => Tone(rgb(0xff9a8a), [Shade(rgb(0x4a0510), y: 2)]),
    Outcome.draw => Tone(rgb(0x8fd8ff), [Shade(rgb(0x0f3270), y: 2)]),
  };
  @override
  LogoTone get logo => LogoTone(
    colors: [rgb(0xffdb3d), rgb(0xfff6e0), rgb(0xffdb3d)],
    shades: (em) {
      final c = rgb(0x4a0510);
      return [
        Shade(c, y: -1.5),
        Shade(c, x: 1.5),
        Shade(c, x: -1.5),
        Shade(rgb(0xe8283c), y: .03 * em),
        Shade(rgb(0xc3142d), y: .06 * em),
        Shade(rgb(0x7e0c22), y: .1 * em),
        Shade(_edge, y: .13 * em),
        glow(.5 * em, rgba(0xffb03d88)),
      ];
    },
    tilt: const [-4, 0, 4],
    lift: const [0, -.07, 0],
  );
  @override
  Color turnText(Color? tone) => tone ?? rgb(0xfff6e0);

  @override
  late final icon = IconInk(color: rgb(0xffd23d), edge: _edge);
  @override
  IconInk buttonIcon(ButtonKind k) => icon.copyWith(
    color: k == ButtonKind.primary || k == ButtonKind.play
        ? rgb(0xe8283c)
        : rgb(0xffe27a),
  );
  @override
  Color? get tokenIcon => Colors.white;
  @override
  Color? get dangerIcon => palette.bad;
  @override
  Color? get medalIcon => rgb(0xffe98a);

  /// The half-circles torn from a ticket's sides.
  Path Function(Rect) _stub(double radius, double out) =>
      (b) => Path()
        ..addOval(
          Rect.fromCircle(
            center: Offset(b.left - out, b.center.dy),
            radius: radius,
          ),
        )
        ..addOval(
          Rect.fromCircle(
            center: Offset(b.right + out, b.center.dy),
            radius: radius,
          ),
        );

  @override
  Look panel(PanelKind kind, Color mark) {
    final plate =
        kind == PanelKind.plate ||
        kind == PanelKind.plateActive ||
        kind == PanelKind.plateWinner;
    final Fill rim = switch (kind) {
      PanelKind.plateActive || PanelKind.levelPicked => Flat(mark),
      PanelKind.plateWinner => Skin.down(0xfffbe0, 0xffd23d),
      PanelKind.level => Linear(
        [mark, rgb(0xa86a10)],
        stops: const [0, .6],
        angle: 90,
      ),
      _ => _gold,
    };
    final Fill inside = switch (kind) {
      PanelKind.plateActive => Linear([
        mix(mark, .34, _deep),
        rgb(0x45102a),
      ], angle: 0),
      PanelKind.plateWinner => Skin.down(0xa81c3c, 0x6a0c26),
      PanelKind.levelPicked => Linear(
        [mix(mark, .38, _deep), rgb(0x45102a)],
        stops: const [0, .75],
        angle: 90,
      ),
      _ => _velvet,
    };
    return Look(
      silhouette: [
        switch (kind) {
          PanelKind.plateActive => glow(r(.6), mark.withValues(alpha: .7)),
          PanelKind.plateWinner => glow(r(1), rgb(0xffe27a)),
          PanelKind.levelPicked => glow(r(.7), mark),
          _ => Skin.drop(r(.3), r(.35), 0x00000099),
        },
      ],
      under: [
        Surface(
          corners: Corners.all(r(1)),
          fills: [rim],
          punch: plate ? null : _stub(r(.5), 0),
        ),
        Surface(
          place: Skin.inset(2.5, 2.5, 2.5),
          corners: Corners.all(r(.86)),
          fills: [Skin.sheen(0xffffff14, .4), inside],
          punch: plate ? null : _stub(r(.5) + 1, 2),
        ),
      ],
    );
  }

  @override
  Look button(ButtonKind k) => switch (k) {
    ButtonKind.primary || ButtonKind.play => Look(
      under: [
        Surface(
          corners: Corners.all(r(2.4)),
          fills: [Skin.sheen(0xffffff99, .44), Skin.down(0xffe34e, 0xffb41f)],
          shades: [
            ring(3, _toffee),
            ledge(r(.42), rgb(0xb86a08), 1),
            ledge(r(.42), _toffee, 4),
            Skin.drop(r(1), r(1.2), 0x00000088),
            Shade(rgb(0xfffbe0), y: 2, inset: true),
          ],
        ),
      ],
      over: [
        if (k == ButtonKind.play)
          Surface(
            place: (h) => Rect.fromLTWH(
              h.right + r(1.1) - r(3.4),
              h.top - r(1.3),
              r(3.4),
              r(3.6),
            ),
            fills: const [Picture(popcornBox)],
          ),
      ],
    ),
    ButtonKind.danger => Look(
      under: [
        Surface(
          corners: Corners.all(r(.95)),
          fills: [Skin.sheen(0xffffff33, .48), Skin.down(0xe8384a, 0xa80f28)],
          shades: [
            ring(2.5, _edge),
            ledge(r(.32), rgb(0x5a0612), 1),
            ledge(r(.32), _edge, 3.5),
            Shade(rgb(0xffb8b0), y: 2, inset: true),
          ],
        ),
      ],
    ),
    ButtonKind.secondary => Look(
      under: [
        Surface(
          corners: Corners.all(r(.95)),
          fills: [Skin.sheen(0xffffff38, .48), Skin.down(0x3a86e0, 0x1b52a8)],
          shades: [
            ring(2.5, _edge),
            ledge(r(.32), rgb(0x0f3270), 1),
            ledge(r(.32), _edge, 3.5),
            Skin.drop(r(.7), r(.9), 0x00000077),
            Shade(rgb(0xbfe4ff), y: 2, inset: true),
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
        fills: [Skin.sheen(0xffffff2e, .48), Skin.down(0xc21c36, 0x7e0c22)],
        shades: [
          ring(2, rgb(0xffc83d)),
          ring(4, _edge),
          Skin.drop(r(.3), r(.5), 0x00000099),
        ],
      ),
    ],
  );
  @override
  List<Look> get tokens => [
    for (final (deep, light) in const [
      (0xf08a12, 0xffc62e),
      (0x7a3fc4, 0xb98af0),
      (0x1b62b8, 0x6cc0ff),
    ])
      Look(
        under: [
          Surface(
            corners: Corners.circle,
            fills: [
              Radial(
                [rgb(0xfff6a8), rgb(light), rgb(deep)],
                stops: const [0, .45, 1],
                x: .42,
                y: .26,
              ),
            ],
            shades: [
              ring(2.5, _edge),
              Skin.drop(r(.5), r(.7), 0x00000088),
              Shade(rgba(0x00000033), y: -3, blur: 5, inset: true),
            ],
          ),
        ],
      ),
  ];

  @override
  Look avatar(AvatarTone tone) => Look(
    under: [
      Surface(
        corners: Corners.circle,
        fills: [
          switch (tone) {
            AvatarTone.plain => _gold,
            AvatarTone.x => Skin.down(0xff8a7a, 0xd4182e),
            AvatarTone.o => Skin.down(0xfff07a, 0xf59a12),
            AvatarTone.picked => Skin.down(0xfffbe0, 0xffd23d),
          },
        ],
        shades: tone == AvatarTone.picked
            ? [
                ring(2, _edge),
                ring(5, rgb(0xffd23d)),
                glow(r(1.1), rgb(0xffd23d)),
              ]
            : [ring(2, _edge), Skin.drop(r(.2), r(.3), 0x00000088)],
      ),
      avatarFace(2, _edge),
    ],
  );
  @override
  Look turn(Color? tone) {
    final c = tone ?? rgb(0xffc83d);
    return Look(
      under: [
        Surface(
          corners: Corners.all(r(2)),
          fills: [Flat(rgba(0x1c040df2))],
          shades: [ring(2, c), glow(r(1), c.withValues(alpha: .45))],
        ),
      ],
    );
  }

  @override
  Look badge(Color level) => Look(
    under: [
      Surface(
        corners: Corners.all(r(1)),
        fills: [Flat(rgba(0x1c040de6))],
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
        shades: [on ? glow(r(.4), level) : innerRing(1.5, _trim)],
      ),
    ],
  );
  @override
  Look get field => Look(
    under: [
      Surface(
        corners: Corners.all(r(.8)),
        fills: [Flat(well)],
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
          Radial([rgb(0xff6b7d), rgb(0xa80f28)], y: .25),
        ],
        shades: [
          ring(2.5, _edge),
          innerRing(r(.3), rgb(0xffc83d)),
          innerRing(r(.4), _edge),
          glow(r(1), rgba(0xffd23d99)),
        ],
      ),
    ],
  );
  @override
  Color get well => _edge;
  @override
  Look switchTrack(bool on) => Look(
    under: [
      Surface(
        corners: Corners.all(r(2)),
        fills: [on ? Skin.down(0xa80f28, 0xe8384a) : Flat(well)],
        shades: [innerRing(2, on ? rgb(0xffc83d) : _trim)],
      ),
    ],
  );

  /// Switched on, the knob smiles back.
  @override
  Look switchKnob(bool on) => Look(
    under: [
      if (on)
        Surface(
          corners: Corners.circle,
          fills: [
            for (final x in const [.34, .66])
              Radial(
                [_toffee, _toffee.withValues(alpha: 0)],
                stops: const [.11, .13],
                x: x,
                y: .4,
              ),
            Radial([rgb(0xfff07a), rgb(0xffb41f)], x: .4, y: .3),
          ],
          shades: [ring(1.5, _toffee)],
        )
      else
        Surface(corners: Corners.circle, fills: [Flat(rgb(0xb58492))]),
    ],
  );
  @override
  Look get thumb => Look(
    under: [
      Surface(
        corners: Corners.circle,
        fills: [Skin.down(0xfff07a, 0xf59a12)],
        shades: [ring(3, _edge), ring(4.5, rgb(0xffd23d))],
      ),
    ],
  );

  /* A marquee ringed with bulbs, each cell a lit movie screen. */
  @override
  Look get board => Look(
    under: [
      Surface(
        corners: const Corners.share([.08]),
        fills: [
          Radial(
            [rgb(0x5a0818), rgb(0xc3142d), rgb(0xa00f26)],
            stops: const [.4, .78, 1],
            y: .45,
          ),
        ],
        shades: [
          ring(r(.22), rgb(0xffc83d)),
          ring(r(.4), _edge),
          ledge(r(.7), rgb(0xa86a10), r(.22)),
          ledge(r(.7), _edge, r(.4)),
          Skin.drop(r(1.6), r(2), 0x000000bb),
          glow(r(3), rgba(0xff7a4a66)), //
        ],
      ),
    ],
  );
  @override
  Look get boardTrim => Look(
    under: [
      Surface(
        place: (h) => h.deflate(h.width * .011),
        corners: const Corners.share([.07]),
        stitch: Stitch(r(.5), rgb(0xfff0b0), StitchStyle.dotted),
        silhouette: [glow(r(.25), rgb(0xffc83d)), glow(r(.5), rgb(0xff9a1f))],
      ),
    ],
  );
  @override
  BoardMotion get boardMotion => BoardMotion.bulbs;
  @override
  Look cell(int i) => Look(
    under: [
      Surface(
        corners: const Corners.share([.14]),
        fills: [
          Radial(
            [rgb(0xfffaf0), rgb(0xffecc4), rgb(0xeec98a)],
            stops: const [0, .65, 1],
            y: .35,
          ),
        ],
        shades: [
          ring(r(.16), rgb(0x3a0412)),
          Shade(rgba(0xb8752a55), y: r(.3), blur: r(.5), inset: true),
          innerRing(r(.14), rgba(0xffffff88)),
        ],
      ),
    ],
  );
  @override
  Look get winCell => Look(
    under: [
      Surface(
        corners: const Corners.share([.14]),
        fills: [Flat(rgba(0xffd23d66))],
        shades: [ring(r(.16), rgb(0xfff0b0)), glow(r(1.6), rgb(0xffd23d))],
      ),
    ],
  );
  @override
  List<Shade> pieceGlow(Mark m) => [Skin.drop(4, 2, 0x4a220055)];
  @override
  List<Shade> get strikeGlow => [glow(8, rgb(0xffd23d))];
  @override
  bool get strikeBelow => true;
  @override
  List<Deco> decos({required bool compact}) => const [
    Deco(.24, left: -.09, top: -.13, turn: -12),
    Deco(.24, right: -.08, bottom: -.11, turn: 9),
  ];
  @override
  List<Shade> get decoShade => [Skin.drop(5, 4, 0x00000099)];

  @override
  List<Fill> get backdrop => [
    Radial([rgba(0x7a1c3ce0), rgba(0x14020af5)], stops: const [0, .75], y: .34),
  ];

  /// A strip of film.
  @override
  Look ribbon(Outcome o) {
    final holes = Linear(
      [rgb(0xfff6e0), rgb(0xfff6e0), rgba(0xfff6e000), rgba(0xfff6e000)],
      stops: const [0, .55, .55, 1],
      angle: 90,
      tile: Size(r(.85), r(.36)),
      at: Offset(r(.2), 0),
      repeatY: false,
    );
    return Look(
      under: [
        Surface(
          corners: Corners.all(r(.35)),
          fills: [Flat(rgb(0x17121c))],
          shades: [ring(2, rgb(0x4a3a4e)), Skin.drop(r(1), r(1.3), 0x000000aa)],
        ),
        Surface(
          place: (h) => Rect.fromLTWH(h.left, h.top + r(.26), h.width, r(.36)),
          fills: [holes],
        ),
        Surface(
          place: (h) =>
              Rect.fromLTWH(h.left, h.bottom - r(.62), h.width, r(.36)),
          fills: [holes],
        ),
      ],
    );
  }

  @override
  (double, double) get ribbonPadding => (r(.85), r(.8));
  @override
  Conic get rays => Conic(
    [
      rgba(0xffe98a4d),
      rgba(0xffe98a4d),
      rgba(0xffe98a00),
      rgba(0xffe98a00),
      rgba(0xff5a5a33),
      rgba(0xff5a5a33),
      rgba(0xff5a5a00),
      rgba(0xff5a5a00), //
    ],
    degrees: const [0, 8, 8, 20, 20, 28, 28, 40],
  );
  @override
  CardSkin get card => CardSkin(
    corners: Corners.all(r(1.2)),
    frame: [
      ring(r(.24), rgb(0xffc83d)),
      ring(r(.42), _edge),
      Shade(rgba(0x00000088), y: r(.8), blur: r(1.2), spread: r(.3)),
    ],
    picked: [
      ring(r(.3), rgb(0xffe98a)),
      ring(r(.48), _edge),
      glow(r(2), rgb(0xffd23d), r(.4)),
    ],
    label: Linear([rgba(0x1c040d00), rgba(0x1c040dee)], stops: const [0, .6]),
    font: font,
    name: Tone(rgb(0xffdb3d)),
    chip: Look(
      under: [
        Surface(
          corners: Corners.all(r(2)),
          fills: [Skin.down(0xffe34e, 0xffb41f)],
          shades: [ring(2.5, _toffee)],
        ),
      ],
    ),
    chipTone: Tone(_toffee),
  );
}
