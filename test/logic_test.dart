import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tac_toe_mobile/data/save_repository.dart';
import 'package:tic_tac_toe_mobile/model/game.dart';
import 'package:tic_tac_toe_mobile/model/match.dart';
import 'package:tic_tac_toe_mobile/model/rival.dart';
import 'package:tic_tac_toe_mobile/model/save_data.dart';
import 'package:tic_tac_toe_mobile/model/world.dart';
import 'package:tic_tac_toe_mobile/view/dialogs/dialogs.dart' show appVersion;
import 'package:shared_preferences/shared_preferences.dart';

Board board(String s) => [
  for (final c in s.split('')) c == '-' ? null : (c == 'X' ? Mark.x : Mark.o),
];
GameState play(List<int> moves, [Mark start = Mark.x]) =>
    moves.fold(GameState.start(start), (s, i) => s.play(i));

RoundResult result(
  Mark? winner, {
  MatchMode mode = MatchMode.cpu,
  Difficulty level = Difficulty.easy,
}) => RoundResult(
  setup: MatchSetup(mode, level),
  winner: winner,
  players: const {},
  scores: const {},
  winnerMoves: 3,
);

void main() {
  final rng = Random(42);

  group('rules', () {
    test('all 8 lines win for both marks', () {
      for (final line in winLines) {
        for (final m in Mark.values) {
          expect(
            findWin([for (var i = 0; i < 9; i++) line.contains(i) ? m : null]),
            line,
          );
        }
      }
    });
    test('a full board without a line is a draw', () {
      final s = play([0, 1, 2, 4, 3, 5, 7, 6, 8]);
      expect((s.status, s.winner), (GameStatus.draw, null));
    });
    test('a win on the ninth move is a win', () {
      final s = play([0, 1, 2, 3, 5, 4, 7, 6, 8]);
      expect((s.moves.length, s.status, s.winner), (9, GameStatus.won, Mark.x));
    });
    test('illegal moves change nothing', () {
      final s = play([4]), won = play([0, 3, 1, 4, 2]);
      expect(
        [s.play(4), s.play(9), s.play(-1)].every((x) => identical(x, s)),
        isTrue,
      );
      expect(identical(won.play(8), won), isTrue);
    });
  });

  group('rivals', () {
    test(
      'hard never loses: every human line, every optimal reply, both starters',
      () {
        var games = 0, losses = 0;
        void walk(GameState s) {
          if (!s.playing) {
            games++;
            if (s.winner == Mark.x) losses++;
            return;
          }
          for (final m
              in s.turn == Mark.o
                  ? Rival.optimalMoves(s.board, Mark.o)
                  : legalMoves(s.board)) {
            walk(s.play(m));
          }
        }

        walk(GameState.start(Mark.x));
        walk(GameState.start(Mark.o));
        expect(games, greaterThan(100));
        expect(losses, 0);
      },
    );
    test('hard always picks an optimal move', () {
      for (var g = 0; g < 400; g++) {
        var s = GameState.start(g.isOdd ? Mark.x : Mark.o);
        while (s.playing) {
          final free = legalMoves(s.board), mine = s.turn == Mark.o;
          final m = mine
              ? Rival.chooseMove(s.board, Mark.o, Difficulty.hard, rng)
              : free[rng.nextInt(free.length)];
          if (mine) expect(Rival.optimalMoves(s.board, Mark.o), contains(m));
          s = s.play(m);
        }
        expect(s.winner, isNot(Mark.x));
      }
    });
    test('medium always takes a win and always blocks', () {
      for (var i = 0; i < 200; i++) {
        expect(
          Rival.chooseMove(board('OO-XX----'), Mark.o, Difficulty.medium, rng),
          2,
        );
        expect(
          Rival.chooseMove(board('XX-O-----'), Mark.o, Difficulty.medium, rng),
          2,
        );
      }
    });
    test('each level is harder than the one before', () {
      int wins(Difficulty level) {
        var n = 0;
        for (var g = 0; g < 600; g++) {
          var s = GameState.start(g.isOdd ? Mark.x : Mark.o);
          while (s.playing) {
            s = s.play(
              Rival.chooseMove(
                s.board,
                s.turn,
                s.turn == Mark.o ? level : Difficulty.medium,
                rng,
              ),
            );
          }
          if (s.winner == Mark.x) n++;
        }
        return n;
      }

      final easy = wins(Difficulty.easy), medium = wins(Difficulty.medium);
      expect(easy, greaterThan(medium));
      expect(medium, greaterThan(0));
      expect(wins(Difficulty.hard), 0);
    });
  });

  group('save', () {
    test('results update totals and streaks', () {
      final s = [
        Mark.x,
        Mark.x,
        Mark.o,
        null,
      ].fold(const Stats(), (s, w) => s.record(result(w)));
      expect(
        [
          s.games,
          s.overall.wins,
          s.overall.losses,
          s.overall.draws,
          s.streak,
          s.bestStreak,
          s.overall.winRate,
        ],
        [4, 2, 1, 1, 0, 2, 50],
      );
    });
    test('friend matches count as games but not as wins', () {
      final s = const Stats(
        streak: 2,
      ).record(result(Mark.x, mode: MatchMode.pvp));
      expect([s.games, s.friendGames, s.overall.wins, s.streak], [1, 1, 0, 2]);
    });
    test('everything survives a restart', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = PrefsSaveRepository(await SharedPreferences.getInstance());
      final data = SaveData(
        profile: const Profile('Zoë', 'a3'),
        guest: const Profile('Bo', 'a1'),
        settings: const Settings(
          world: WorldId.santa,
          sound: false,
          volume: .3,
          vibration: false,
        ),
        lastMatch: const MatchSetup(MatchMode.pvp, Difficulty.hard),
        stats: const Stats().record(result(Mark.x)),
      );
      repo.save(data);
      expect(repo.load().toJson(), data.toJson());
    });
    test('damaged saves fall back field by field', () async {
      final d = SaveData.fromJson({
        'profile': {'name': 7, 'avatar': 'a4'},
        'stats': null,
        'settings': [],
        'lastMatch': {'mode': 'gone'},
      });
      expect(
        [
          d.profile.name,
          d.profile.avatar,
          d.stats.games,
          d.settings.sound,
          d.lastMatch.mode,
        ],
        ['Player 1', 'a4', 0, true, MatchMode.cpu],
      );
      SharedPreferences.setMockInitialValues({'ttt.save.v1': '{broken'});
      expect(
        PrefsSaveRepository(
          await SharedPreferences.getInstance(),
        ).load().toJson(),
        const SaveData().toJson(),
      );
    });
    test('names are cleaned and cut by letters', () {
      expect(Profile.cleanName('   ', 'P'), 'P');
      expect(Profile.cleanName('  a   b ', 'P'), 'a b');
      expect(Profile.cleanName('👨‍👩‍👧' * 13, 'P'), '👨‍👩‍👧' * 12);
    });
  });

  test(
    'the version shown in About matches pubspec.yaml',
    () => expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('version: $appVersion+'),
    ),
  );
}
