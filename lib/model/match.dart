import 'game.dart';
import 'rival.dart';

enum MatchMode { cpu, pvp }

enum Outcome { win, loss, draw }

class Player {
  const Player({
    required this.mark,
    required this.name,
    required this.avatar,
    this.isCpu = false,
  });
  final Mark mark;
  final String name, avatar;
  final bool isCpu;
}

/// What kind of match to play.
class MatchSetup {
  const MatchSetup(this.mode, this.difficulty);
  final MatchMode mode;
  final Difficulty difficulty;
}

/// A finished round. X is always the profile owner.
class RoundResult {
  const RoundResult({
    required this.setup,
    required this.winner,
    required this.players,
    required this.scores,
    required this.winnerMoves,
  });
  final MatchSetup setup;
  final Mark? winner;
  final Map<Mark, Player> players;
  final Map<Mark, int> scores;
  final int winnerMoves;

  bool get versusCpu => setup.mode == MatchMode.cpu;
  Outcome get outcome => switch (winner) {
    null => Outcome.draw,
    Mark.x => Outcome.win,
    Mark.o => Outcome.loss,
  };

  /// How the round feels: when friends play, somebody always wins.
  Outcome get mood =>
      outcome == Outcome.loss && !versusCpu ? Outcome.win : outcome;
}
