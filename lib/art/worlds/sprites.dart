// Artwork constants drawn by tool/generate_art.mjs. Do not edit by hand.
import '../vector.dart';

const leafSprout = Art(84, 68, [
  Shape(
    'M20 60C24 30 44 10 78 8 78 40 54 62 20 60z',
    fill: Ink(0xff5cb83a),
    stroke: Ink(0xff14380a),
    width: 3,
    roundJoin: true,
  ),
  Shape(
    'M20 60C6 46 4 26 14 6 30 20 32 42 20 60z',
    fill: Ink(0xff91d84a),
    stroke: Ink(0xff14380a),
    width: 3,
    roundJoin: true,
  ),
  Shape(
    'M22 58C36 40 50 26 70 15M19 56C14 40 13 26 14 14',
    stroke: Ink(0xff14380a),
    width: 3,
    roundJoin: true,
  ),
]);

const cactusFlower = Art(
  100,
  100,
  [
    Shape(
      'M14 -24A14 21 0 1 1 -14 -24A14 21 0 1 1 14 -24Z',
      fill: Ink(0xffff6f9f),
      stroke: Ink(0xff7a1238),
      width: 4,
    ),
    Shape(
      'M14 -24A14 21 0 1 1 -14 -24A14 21 0 1 1 14 -24Z',
      matrix: [0.309, 0.951, -0.951, 0.309, 0, 0],
      fill: Ink(0xffff6f9f),
      stroke: Ink(0xff7a1238),
      width: 4,
    ),
    Shape(
      'M14 -24A14 21 0 1 1 -14 -24A14 21 0 1 1 14 -24Z',
      matrix: [-0.809, 0.588, -0.588, -0.809, 0, 0],
      fill: Ink(0xffff6f9f),
      stroke: Ink(0xff7a1238),
      width: 4,
    ),
    Shape(
      'M14 -24A14 21 0 1 1 -14 -24A14 21 0 1 1 14 -24Z',
      matrix: [-0.809, -0.588, 0.588, -0.809, 0, 0],
      fill: Ink(0xffff6f9f),
      stroke: Ink(0xff7a1238),
      width: 4,
    ),
    Shape(
      'M14 -24A14 21 0 1 1 -14 -24A14 21 0 1 1 14 -24Z',
      matrix: [0.309, -0.951, 0.951, 0.309, 0, 0],
      fill: Ink(0xffff6f9f),
      stroke: Ink(0xff7a1238),
      width: 4,
    ),
    Shape(
      'M12 0A12 12 0 1 1 -12 0A12 12 0 1 1 12 0Z',
      fill: Ink(0xffffd75e),
      stroke: Ink(0xff7a1238),
      width: 4,
    ),
  ],
  x: -50,
  y: -50,
);

const sandRipples = Art(100, 100, [
  Shape(
    'M-4 24q26-14 52 0t56 0M-4 50q26-14 52 0t56 0M-4 76q26-14 52 0t56 0',
    opacity: 0.4,
    stroke: Ink(0xffc98f4c),
    width: 3,
  ),
]);

const starfish = Art(
  120,
  120,
  [
    Shape(
      'M-6-44Q0-54 6-44L15-21L40-18Q53-15 43-7L25 9L31 33Q33 47 21 40L0 27L-21 40Q-33 47-31 33L-25 9L-43-7Q-53-15-40-18L-15-21Z',
      matrix: [0.961, 0.276, -0.276, 0.961, 0, 0],
      fill: Ink(0xffffc92e),
      stroke: Ink(0xff0b2f52),
      width: 6,
      roundJoin: true,
    ),
    Shape('M5 0A5 5 0 1 1 -5 0A5 5 0 1 1 5 0Z', fill: Ink(0xfffff0b0)),
    Shape('M10 -18A4 4 0 1 1 2 -18A4 4 0 1 1 10 -18Z', fill: Ink(0xfffff0b0)),
    Shape('M22 2A4 4 0 1 1 14 2A4 4 0 1 1 22 2Z', fill: Ink(0xfffff0b0)),
    Shape('M-12 -9A4 4 0 1 1 -20 -9A4 4 0 1 1 -12 -9Z', fill: Ink(0xfffff0b0)),
    Shape('M10 18A4 4 0 1 1 2 18A4 4 0 1 1 10 18Z', fill: Ink(0xfffff0b0)),
    Shape('M-9 11A4 4 0 1 1 -17 11A4 4 0 1 1 -9 11Z', fill: Ink(0xfffff0b0)),
  ],
  x: -60,
  y: -60,
);

const waterRipples = Art(100, 100, [
  Group([
    Shape(
      'M16 30q7-6 14 0t14 0M58 20q6-5 12 0t12 0M20 78q6-5 12 0t12 0M56 70q7-6 14 0t14 0',
      stroke: Ink(0xffffffff),
      width: 3,
      roundCap: true,
    ),
  ], opacity: 0.5),
]);

const popcornBox = Art(
  140,
  156,
  [
    Group(
      [
        Shape(
          'M57 52A17 17 0 1 1 23 52A17 17 0 1 1 57 52Z',
          fill: Ink(0xfffff3cf),
          stroke: Ink(0xff4a2200),
          width: 6,
          roundJoin: true,
        ),
        Shape(
          'M137 52A17 17 0 1 1 103 52A17 17 0 1 1 137 52Z',
          fill: Ink(0xfffff3cf),
          stroke: Ink(0xff4a2200),
          width: 6,
          roundJoin: true,
        ),
        Shape(
          'M79 34A19 19 0 1 1 41 34A19 19 0 1 1 79 34Z',
          fill: Ink(0xfffff3cf),
          stroke: Ink(0xff4a2200),
          width: 6,
          roundJoin: true,
        ),
        Shape(
          'M119 34A19 19 0 1 1 81 34A19 19 0 1 1 119 34Z',
          fill: Ink(0xfffff3cf),
          stroke: Ink(0xff4a2200),
          width: 6,
          roundJoin: true,
        ),
        Shape(
          'M100 48A20 20 0 1 1 60 48A20 20 0 1 1 100 48Z',
          fill: Ink(0xfffff3cf),
          stroke: Ink(0xff4a2200),
          width: 6,
          roundJoin: true,
        ),
        Shape(
          'M24 62h112l-14 86H38z',
          fill: Ink(0xfffff8ea),
          stroke: Ink(0xff4a2200),
          width: 6,
          roundJoin: true,
        ),
        Shape(
          'M24 62h22l7 86H38zM69 62h22l-3 86H72zM114 62h22l-14 86h-15z',
          fill: Ink(0xffe8283c),
        ),
        Shape(
          'M24 62h112l-14 86H38z',
          stroke: Ink(0xff4a2200),
          width: 6,
          roundJoin: true,
        ),
      ],
      matrix: [0.985, 0.174, -0.174, 0.985, 15.107, -12.676],
    ),
  ],
  x: 10,
  y: 0,
);
