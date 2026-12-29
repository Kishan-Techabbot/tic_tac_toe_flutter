/// Pure Tic Tac Toe rules. Immutable state in, new state out.
library;

enum Mark {
  x,
  o;

  Mark get other => this == x ? o : x;
  String get letter => this == x ? 'X' : 'O';
}

enum GameStatus { playing, won, draw }

typedef Board = List<Mark?>;

const winLines = [
  [0, 1, 2], [3, 4, 5], [6, 7, 8], //
  [0, 3, 6], [1, 4, 7], [2, 5, 8],
  [0, 4, 8], [2, 4, 6],
];

List<int>? findWin(Board b) {
  for (final line in winLines) {
    if (b[line[0]] != null &&
        b[line[0]] == b[line[1]] &&
        b[line[0]] == b[line[2]]) {
      return line;
    }
  }
  return null;
}

List<int> legalMoves(Board b) => [
  for (var i = 0; i < 9; i++)
    if (b[i] == null) i,
];

class GameState {
  const GameState._({
    required this.board,
    required this.turn,
    required this.status,
    this.winner,
    this.line,
    required this.moves,
  });
  GameState.start([Mark starter = Mark.x])
    : this._(
        board: List.filled(9, null),
        turn: starter,
        status: GameStatus.playing,
        moves: const [],
      );

  final Board board;
  final Mark turn;
  final GameStatus status;
  final Mark? winner;
  final List<int>? line;
  final List<({int index, Mark mark})> moves;

  bool get playing => status == GameStatus.playing;
  bool canPlay(int i) => playing && i >= 0 && i < 9 && board[i] == null;

  /// The next state, or this one when the move is illegal.
  GameState play(int i) {
    if (!canPlay(i)) return this;
    final next = [...board]..[i] = turn,
        win = findWin(next),
        full = !next.contains(null);
    return GameState._(
      board: List.unmodifiable(next),
      turn: win != null || full ? turn : turn.other,
      status: win != null
          ? GameStatus.won
          : full
          ? GameStatus.draw
          : GameStatus.playing,
      winner: win == null ? null : turn,
      line: win,
      moves: [...moves, (index: i, mark: turn)],
    );
  }
}
