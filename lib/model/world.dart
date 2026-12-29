import 'rival.dart';

enum WorldId { jungle, desert, beach, emoji, santa, devil }

enum Bit { leaf, gem, star, popcorn, snowflake, flame, bubble, glow }

/// The drifting specks behind the screens.
class Ambient {
  const Ambient({
    required this.colors,
    this.bubble = false,
    required this.size,
    required this.speed,
    required this.sway,
    required this.alpha,
    this.stretch = 1,
  });
  final List<int> colors;
  final bool bubble;

  /// Negative speeds fall, like snow.
  final (double, double) size, speed, sway, alpha;
  final double stretch;
}

/// Names, copy and particle colours of one world. How it looks is in `theme/skins`.
class World {
  const World({
    required this.name,
    required this.tagline,
    required this.colors,
    required this.bit,
    required this.spark,
    required this.debris,
    required this.ambient,
    required this.characters,
    required this.rivals,
    required this.win,
    required this.loss,
    required this.draw,
  });
  final String name, tagline;
  final List<int> colors, debris;
  final int spark;
  final Bit bit;
  final Ambient ambient;

  /// Player characters by slot, then the computer's names by difficulty.
  final List<String> characters, rivals;

  /// Title and line under it.
  final (String, String) win, loss, draw;

  String rival(Difficulty d) => rivals[d.index];

  static World of(WorldId id) => _worlds[id]!;

  static const _worlds = {
    WorldId.jungle: World(
      name: 'Jungle',
      tagline: 'Carved wood and fireflies',
      colors: [0xffffc83d, 0xff8fdc4a, 0xff55e6b4, 0xff3fae3a, 0xffffe9a8],
      bit: Bit.leaf,
      spark: 0xffffe27a,
      debris: [0xff8a5a22, 0xffa8752c, 0xff6b4a1c],
      ambient: Ambient(
        colors: [0xffffe27a, 0xffd8ff8a],
        size: (9, 24),
        speed: (.004, .014),
        sway: (34, 20),
        alpha: (.15, .8),
      ),
      characters: ['Tiger', 'Frog', 'Toucan', 'Red panda'],
      rivals: ['Momo', 'Shade', 'Tiki King'],
      win: ('Victory!', 'The jungle cheers for you'),
      loss: ('Defeated', 'The vines got you this time'),
      draw: ('Stand-off', 'Nobody rules the clearing today'),
    ),
    WorldId.desert: World(
      name: 'Desert',
      tagline: 'Caravans at golden hour',
      colors: [0xffffcf57, 0xff2fc0b4, 0xffff8248, 0xfffff0c4, 0xffff7fa8],
      bit: Bit.gem,
      spark: 0xfffff0b8,
      debris: [0xffe0a860, 0xffc98a45, 0xfff2cf94],
      ambient: Ambient(
        colors: [0xffffe2a0, 0xfffff3d0],
        size: (5, 13),
        speed: (.004, .016),
        sway: (80, 8),
        alpha: (.15, .5),
        stretch: .55,
      ),
      characters: ['Camel', 'Fennec', 'Meerkat', 'Scorpion'],
      rivals: ['Prickles', 'Hiss', 'Pharaoh'],
      win: ('Oasis found!', 'The whole caravan is cheering'),
      loss: ('Sandstorm!', 'Dust yourself off and ride again'),
      draw: ('Mirage', 'The prize was never really there'),
    ),
    WorldId.beach: World(
      name: 'Beach',
      tagline: 'Surfboards and tide pools',
      colors: [0xffff6a3d, 0xffffc92e, 0xff1fb5c9, 0xffffffff, 0xffff8fa3],
      bit: Bit.star,
      spark: 0xfffff3b0,
      debris: [0xffd9b06a, 0xffc79a52, 0xff7fb9c9],
      ambient: Ambient(
        colors: [0xffffffff],
        bubble: true,
        size: (8, 24),
        speed: (.012, .035),
        sway: (18, 6),
        alpha: (.25, .45),
      ),
      characters: ['Turtle', 'Crab', 'Pelican', 'Dolphin'],
      rivals: ['Sunny', 'Inky', 'Big Fin'],
      win: ('Big wave!', 'The whole beach is cheering'),
      loss: ('Wiped out', 'Shake off the sand and paddle back'),
      draw: ('Low tide', 'The sea washed this one away'),
    ),
    WorldId.emoji: World(
      name: 'Emoji Cinema',
      tagline: 'Popcorn and big feelings',
      colors: [0xfffff3cf, 0xffffd23d, 0xffff4b4b, 0xff5cc8ff, 0xffffe08a],
      bit: Bit.popcorn,
      spark: 0xffffe98a,
      debris: [0xff8c6a4a, 0xffb08a5a, 0xff6a2a3a],
      ambient: Ambient(
        colors: [0xffffe08a, 0xffffd23d],
        size: (5, 14),
        speed: (.006, .02),
        sway: (26, 12),
        alpha: (.12, .6),
      ),
      characters: ['Giggles', 'Smitten', 'Cool', 'Starstruck'],
      rivals: ['Popper', 'Clapper', 'Reel Boss'],
      win: ('Blockbuster!', 'A standing ovation, all for you'),
      loss: ('Cut!', 'Reset the scene and take it again'),
      draw: ('Plot twist', 'Nobody saw that ending coming'),
    ),
    WorldId.santa: World(
      name: 'Santa',
      tagline: 'Candy canes on a snowy night',
      colors: [0xffffffff, 0xffff4a55, 0xff4cc48a, 0xffffd35c, 0xffbfe4ff],
      bit: Bit.snowflake,
      spark: 0xffffffff,
      debris: [0xffdcefff, 0xffa9cfe8, 0xffffffff],
      ambient: Ambient(
        colors: [0xffffffff, 0xffdcefff],
        size: (7, 20),
        speed: (-.07, -.025),
        sway: (30, 0),
        alpha: (.45, .35),
      ),
      characters: ['Santa', 'Reindeer', 'Penguin', 'Elf'],
      rivals: ['Flurry', 'Nutcracker', 'Yeti'],
      win: ('Ho ho ho!', 'You made the nice list'),
      loss: ('Snowed in', 'Warm up by the fire and try again'),
      draw: ('Shared gift', 'There is a present for everyone'),
    ),
    WorldId.devil: World(
      name: 'Devil',
      tagline: 'Tridents over the lava pit',
      colors: [0xffff6a1f, 0xffffc13b, 0xffe8321c, 0xffb97aff, 0xfffff0a8],
      bit: Bit.flame,
      spark: 0xfffff0a8,
      debris: [0xff5c1a24, 0xff8e1a14, 0xff3a2a2e],
      ambient: Ambient(
        colors: [0xffff8a2e, 0xffffc13b, 0xffff4a1f],
        size: (5, 15),
        speed: (.03, .085),
        sway: (22, 8),
        alpha: (.25, .65),
        stretch: 1.3,
      ),
      characters: ['Imp', 'Hellhound', 'Bat', 'Bones'],
      rivals: ['Cinder', 'Grim', 'Lord Inferno'],
      win: ('Wicked!', 'The underworld bows to you'),
      loss: ('Burned', 'Crawl out of the ashes and try again'),
      draw: ('Purgatory', 'Neither side gets out today'),
    ),
  };
}
