import '../vector.dart';

/// Everything drawn for one world.
class WorldArt {
  const WorldArt({
    required this.x,
    required this.o,
    required this.logo,
    required this.strike,
    required this.mini,
    required this.faces,
    required this.deco,
    required this.scene,
    required this.show,
  });

  final Art x, o, logo;

  /// Layers of the winning line, back to front: width, colour, opacity.
  final List<(double, int, double)> strike;

  /// Finished little board for the world cards.
  final Art mini;

  /// Portraits by slot: a1..a4 for players, easy/medium/hard for the computer.
  final Map<String, Art> faces;

  /// The two ornaments pinned to a board's corners.
  final List<Art> deco;

  /// Background layers and win-celebration props, back to front.
  final List<Art> scene, show;

  Art mark(bool isX) => isX ? x : o;
}
