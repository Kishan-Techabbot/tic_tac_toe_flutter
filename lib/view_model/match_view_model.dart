import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../art/worlds/icons.dart';
import '../data/haptic_service.dart';
import '../data/sound_service.dart';
import '../model/game.dart';
import '../model/match.dart';
import '../model/rival.dart';
import 'ad_view_model.dart';
import 'navigation_view_model.dart';
import 'overlay_view_model.dart';
import 'save_view_model.dart';
import 'timers.dart';

class MatchState {
  const MatchState({
    required this.setup,
    required this.players,
    required this.game,
    this.round = 1,
    this.deal = 0,
    this.scores = const {Mark.x: 0, Mark.o: 0},
    this.shownScores = const {Mark.x: 0, Mark.o: 0},
    this.paused = false,
    this.rejected = (-1, 0),
    this.strike = false,
    this.lit = 0,
    this.defeat = false,
    this.standOff = false,
  });
  final MatchSetup setup;
  final Map<Mark, Player> players;
  final GameState game;
  final int round;

  /// Counts empty boards dealt, restarts included.
  final int deal;

  /// [shownScores] follows [scores] once the winning line has been drawn.
  final Map<Mark, int> scores, shownScores;
  final bool paused;

  /// The last refused cell, and how many refusals there have been.
  final (int, int) rejected;

  /* Steps of the ending, in order. */
  final bool strike;
  final int lit;
  final bool defeat, standOff;

  bool get versusCpu => setup.mode == MatchMode.cpu;
  bool get over => !game.playing;
  Player get mover => players[game.turn]!;
  bool get cpuTurn => game.playing && mover.isCpu;
  bool get acceptsInput => game.playing && !paused && !cpuTurn;
  bool isLit(int cell) =>
      (game.line?.indexOf(cell) ?? -1) >= 0 && game.line!.indexOf(cell) < lit;
  bool isDim(int cell) => strike && !game.line!.contains(cell);

  /// The banner over the board.
  String get banner {
    if (game.status == GameStatus.draw) return "It's a draw";
    final winner = players[game.winner];
    if (winner != null) {
      return versusCpu && !winner.isCpu ? 'You win!' : '${winner.name} wins!';
    }
    if (mover.isCpu) return '${mover.name} is thinking';
    return versusCpu ? 'Your turn' : '${mover.name}, go!';
  }

  Mark? get bannerMark =>
      game.status == GameStatus.draw ? null : game.winner ?? game.turn;

  MatchState copyWith({
    GameState? game,
    int? round,
    int? deal,
    Map<Mark, int>? scores,
    Map<Mark, int>? shownScores,
    bool? paused,
    (int, int)? rejected,
    bool? strike,
    int? lit,
    bool? defeat,
    bool? standOff,
  }) => MatchState(
    setup: setup,
    players: players,
    game: game ?? this.game,
    round: round ?? this.round,
    deal: deal ?? this.deal,
    scores: scores ?? this.scores,
    shownScores: shownScores ?? this.shownScores,
    paused: paused ?? this.paused,
    rejected: rejected ?? this.rejected,
    strike: strike ?? this.strike,
    lit: lit ?? this.lit,
    defeat: defeat ?? this.defeat,
    standOff: standOff ?? this.standOff,
  );
}

/// Randomness and thinking time of the computer. Tests replace it.
final rngProvider = Provider<Random>((_) => Random());

/// One match per visit to the game screen, so a leaving screen keeps showing its own match.
final matchProvider = NotifierProvider.autoDispose
    .family<MatchViewModel, MatchState, Visit>(MatchViewModel.new);

class MatchViewModel extends Notifier<MatchState> {
  MatchViewModel(this.visit);
  final Visit visit;
  final _cpu = Timers(), _steps = Timers();
  Mark _starter = Mark.x;
  int? _result;

  Cues get _cues => ref.read(feedbackProvider);
  NavigationViewModel get _nav => ref.read(navigationProvider.notifier);
  OverlayViewModel get _overlay => ref.read(overlayProvider.notifier);

  @override
  MatchState build() {
    ref.onDispose(_stop);
    ref.listen(navigationProvider, (_, nav) {
      if (nav.current != visit) _stop();
    });
    final setup = visit.match!,
        save = ref.read(saveProvider),
        world = ref.read(worldProvider),
        guest = save.guest;
    return MatchState(
      setup: setup,
      game: GameState.start(_starter),
      players: {
        Mark.x: Player(
          mark: Mark.x,
          name: save.profile.name,
          avatar: save.profile.avatar,
        ),
        Mark.o: setup.mode == MatchMode.cpu
            ? Player(
                mark: Mark.o,
                name: world.rival(setup.difficulty),
                avatar: setup.difficulty.name,
                isCpu: true,
              )
            : Player(mark: Mark.o, name: guest.name, avatar: guest.avatar),
      },
    );
  }

  void _stop() {
    _cpu.cancel();
    _steps.cancel();
  }

  /// A tap on a cell. Refused moves shake the cell.
  void play(int cell) {
    if (state.acceptsInput && state.game.canPlay(cell)) return _commit(cell);
    if (!state.game.playing || state.paused) return;
    state = state.copyWith(rejected: (cell, state.rejected.$2 + 1));
    _cues
      ..sound(Sfx.reject)
      ..buzz(Buzz.reject);
  }

  void _commit(int cell) {
    final mark = state.game.turn;
    state = state.copyWith(game: state.game.play(cell));
    _cues
      ..sound(mark == Mark.x ? Sfx.placeX : Sfx.placeO)
      ..buzz(Buzz.move);
    if (state.game.playing) {
      _steps.after(240, () => _cues.sound(Sfx.turn));
      _think();
    } else {
      _finish();
    }
  }

  /// Plays a cell for whoever is to move, so tests can script both sides.
  @visibleForTesting
  void force(int cell) {
    _cpu.cancel();
    _commit(cell);
  }

  /// The computer takes a moment, then moves.
  void _think() {
    _cpu.cancel(); // never two pending moves
    if (!state.cpuTurn) return;
    final rng = ref.read(rngProvider);
    _cpu.after(650 + rng.nextInt(500), () {
      if (state.cpuTurn && !state.paused) {
        _commit(
          Rival.chooseMove(
            state.game.board,
            state.game.turn,
            state.setup.difficulty,
            rng,
          ),
        );
      }
    });
  }

  void _finish() {
    final winner = state.game.winner, scores = {...state.scores};
    if (winner != null) scores[winner] = scores[winner]! + 1;
    state = state.copyWith(scores: scores);
    final result = RoundResult(
      setup: state.setup,
      winner: winner,
      players: state.players,
      scores: scores,
      winnerMoves: state.game.moves.where((m) => m.mark == winner).length,
    );
    ref.read(saveProvider.notifier).record(result);

    final (sfx, buzz) = switch (result.mood) {
      Outcome.win => (Sfx.win, Buzz.win),
      Outcome.loss => (Sfx.lose, Buzz.loss),
      Outcome.draw => (Sfx.draw, Buzz.draw),
    };
    _steps.after(
      420,
      () => _cues
        ..sound(sfx)
        ..buzz(buzz),
    );
    if (winner == null) {
      _steps.after(350, () => state = state.copyWith(standOff: true));
    } else {
      _steps.after(380, () => state = state.copyWith(strike: true));
      for (var i = 0; i < 3; i++) {
        _steps.after(380 + i * 110, () => state = state.copyWith(lit: i + 1));
      }
      _steps.after(
        700,
        () => state = state.copyWith(
          shownScores: scores,
          defeat: result.mood == Outcome.loss,
        ),
      );
    }
    final won = result.mood == Outcome.win, ad = ref.read(winAdProvider);
    if (won) ad.won();
    // Playing on after a win shows an ad first; going to the menu never does.
    void playOn(void Function() next) {
      void go() {
        if (ref.mounted && ref.read(navigationProvider).current == visit) {
          next();
        }
      }

      won ? ad.playOn(go) : go();
    }

    _steps.after(
      1500,
      () => _result = _overlay.open(
        ResultContent(
          result: result,
          onRematch: () => playOn(nextRound),
          onHarder: (d) => playOn(() => _nav.replaceMatch(MatchMode.cpu, d)),
        ),
      ),
    );
  }

  /// Another round of the same match; the starting side alternates.
  void nextRound() {
    _starter = _starter.other;
    _deal(state.round + 1);
  }

  /// The same round again from an empty board. Scores stay.
  void restart() {
    if (state.game.playing) _deal(state.round);
  }

  void _deal(int round) {
    _stop();
    if (_result != null) _overlay.close(_result!);
    _result = null;
    state = MatchState(
      setup: state.setup,
      players: state.players,
      game: GameState.start(_starter),
      round: round,
      deal: state.deal + 1,
      scores: state.scores,
      shownScores: state.scores,
      rejected: state.rejected,
    );
    _think();
  }

  bool _pause() {
    if (!state.game.playing || state.paused) return false;
    _cpu.cancel();
    state = state.copyWith(paused: true);
    return true;
  }

  void _resume() {
    if (!ref.mounted ||
        !state.paused ||
        ref.read(navigationProvider).current != visit) {
      return;
    }
    state = state.copyWith(paused: false);
    _think();
  }

  void openPause() {
    if (!_pause()) return;
    late final int id;
    void leave(void Function() then) {
      _overlay.close(id);
      then();
    }

    id = _overlay.open(
      PausedContent(
        onRestart: () => leave(restart),
        onMenu: () => leave(_nav.home),
      ),
      onClose: _resume,
    );
  }

  /// Leaving in the middle of a round asks first; the match waits meanwhile.
  void askExit() {
    if (!state.game.playing || state.game.moves.isEmpty) return _nav.home();
    _pause();
    _overlay.open(
      ConfirmContent(
        title: 'Leave match?',
        text: 'This round will not count.',
        yes: 'Leave',
        glyph: Glyph.home,
        onYes: _nav.home,
      ),
      onClose: _resume,
    );
  }

  /// The back button: pause while playing, otherwise go home.
  void back() => state.game.playing ? openPause() : _nav.home();
}
