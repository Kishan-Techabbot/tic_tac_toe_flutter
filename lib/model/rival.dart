import 'dart:math';

import '../art/worlds/icons.dart';
import 'game.dart';

enum Difficulty {
  easy('Easy', 1, Glyph.leaf, 'Casual and relaxed. Makes plenty of slips.'),
  medium(
    'Medium',
    2,
    Glyph.shield,
    'Blocks and strikes back. Can still be outsmarted.',
  ),
  hard('Hard', 3, Glyph.crown, 'Never beaten. Can you force a draw?');

  const Difficulty(this.label, this.pips, this.glyph, this.blurb);
  final String label, blurb;
  final int pips;
  final Glyph glyph;

  /// Offered after a win.
  Difficulty? get next => this == hard ? null : values[index + 1];
}

/// Chooses the computer's moves. Pure: everything random comes from [rng].
abstract final class Rival {
  /// Centre, then corners, then edges.
  static const _value = [2, 1, 2, 1, 3, 1, 2, 1, 2];

  static int chooseMove(Board board, Mark mark, Difficulty level, Random rng) {
    final free = legalMoves(board);
    if (free.isEmpty) return -1;
    final win = completingMove(board, mark),
        block = completingMove(board, mark.other);
    switch (level) {
      case Difficulty.easy:
        if (win >= 0 && rng.nextDouble() < .45) return win;
        if (block >= 0 && rng.nextDouble() < .2) return block;
        return _pick(free, rng);
      case Difficulty.medium:
        if (win >= 0) return win;
        if (block >= 0) return block;
        return rng.nextDouble() < .25
            ? _pick(free, rng)
            : _strongest(free, rng);
      case Difficulty.hard:
        return _strongest(optimalMoves(board, mark), rng);
    }
  }

  /// Index that completes a line for [mark], or -1.
  static int completingMove(Board board, Mark mark) {
    for (final line in winLines) {
      final empty = [
        for (final i in line)
          if (board[i] == null) i,
      ];
      if (empty.length == 1 && line.where((i) => board[i] == mark).length == 2) {
        return empty.single;
      }
    }
    return -1;
  }

  /// Every move that perfect play allows.
  static List<int> optimalMoves(Board board, Mark mark) {
    final work = [...board], scores = <int, int>{};
    for (final i in legalMoves(work)) {
      work[i] = mark;
      scores[i] = -_score(work, mark.other);
      work[i] = null;
    }
    final best = scores.values.reduce(max);
    return [
      for (final e in scores.entries)
        if (e.value == best) e.key,
    ];
  }

  static T _pick<T>(List<T> l, Random rng) => l[rng.nextInt(l.length)];
  static int _strongest(List<int> moves, Random rng) {
    final top = moves.map((i) => _value[i]).reduce(max);
    return _pick([
      for (final i in moves)
        if (_value[i] == top) i,
    ], rng);
  }

  static final _memo = <int, int>{};

  /// Minimax for the side to move: positive wins, sooner is better.
  static int _score(Board board, Mark toMove) {
    final key = board.fold(
      toMove.index,
      (k, m) => k * 3 + (m == null ? 0 : m.index + 1),
    );
    final known = _memo[key];
    if (known != null) return known;
    int value;
    if (findWin(board) != null) {
      value = -10; // the previous move just won
    } else if (!board.contains(null)) {
      value = 0;
    } else {
      value = -99;
      for (final i in legalMoves(board)) {
        board[i] = toMove;
        final reply = -_score(board, toMove.other);
        board[i] = null;
        value = max(value, reply - reply.sign);
      }
    }
    return _memo[key] = value;
  }
}
