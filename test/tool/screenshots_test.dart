// Renders every screen of every world. Skipped unless a folder is given:
// flutter test test/tool/screenshots_test.dart --dart-define=SHOTS=C:/tmp/shots [--dart-define=SIZE=384x832] [--dart-define=WORLDS=jungle]
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tac_toe_mobile/art/worlds/icons.dart';
import 'package:tic_tac_toe_mobile/model/match.dart';
import 'package:tic_tac_toe_mobile/model/rival.dart';
import 'package:tic_tac_toe_mobile/model/world.dart';
import 'package:tic_tac_toe_mobile/view_model/navigation_view_model.dart';
import 'package:tic_tac_toe_mobile/view_model/overlay_view_model.dart';

import 'harness.dart';

const _dir = String.fromEnvironment('SHOTS'),
    _size = String.fromEnvironment('SIZE', defaultValue: '384x832');
const _worlds = String.fromEnvironment(
  'WORLDS',
  defaultValue: 'jungle,desert,beach,emoji,santa,devil',
);

void main() {
  for (final name in _worlds.split(',')) {
    testWidgets(name, (t) async {
      final wh = _size.split('x').map(double.parse).toList();
      final app = await boot(
        t,
        save: seededSave(WorldId.values.byName(name)),
        size: Size(wh[0], wh[1]),
      );
      Future<void> snap(String n) => shot(t, '$_dir/$name-$n.png');
      await app.run(2250);
      await snap('splash');
      await app.run(1700);
      await snap('home');
      Future<void> go(Place p, String n, [MatchSetup? match]) async {
        app.nav
          ..home(Direction.none)
          ..go(p, match);
        await app.run(1300);
        await snap(n);
      }

      await go(Place.modes, 'modes');
      await go(Place.difficulty, 'difficulty');
      await go(Place.versus, 'players');
      await go(Place.profile, 'profile');
      await go(Place.worlds, 'themes');
      await go(Place.stats, 'stats');
      await go(Place.privacy, 'privacy');
      await go(Place.settings, 'settings');
      final overlay = app.box.read(overlayProvider.notifier);
      Future<void> dialog(DialogContent c, String n) async {
        final id = overlay.open(c);
        await app.run(900);
        await snap(n);
        overlay.close(id);
        await app.run(400);
      }

      await dialog(const AboutContent(), 'about');
      await dialog(
        ConfirmContent(
          title: 'Reset game?',
          text:
              'This erases player names, characters and all your statistics. It cannot be undone.',
          yes: 'Erase',
          glyph: Glyph.trash,
          onYes: () {},
        ),
        'confirm',
      );

      await go(
        Place.game,
        'game0',
        const MatchSetup(MatchMode.pvp, Difficulty.easy),
      );
      [4, 0, 2].forEach(app.match.force);
      await app.run(1200);
      await snap('game');
      app.match.openPause();
      await app.run(900);
      await snap('pause');
      overlay.closeAll();
      await app.run(400);
      [1, 6].forEach(app.match.force);
      await app.run(1250);
      await snap('won');
      await app.run(1150);
      await snap('show1');
      await app.run(800);
      await snap('show2');
      await app.run(5500);
      await snap('result-win');

      Future<void> fake(String n, List<int> moves) async {
        app.nav
          ..home(Direction.none)
          ..go(Place.game, const MatchSetup(MatchMode.cpu, Difficulty.medium));
        await app.run(120);
        moves.forEach(app.match.force);
        await app.run(5700);
        await snap(n);
      }

      await fake('result-loss', [0, 3, 1, 4, 8, 5]);
      await fake('result-draw', [0, 1, 2, 4, 3, 5, 7, 6, 8]);
      app.nav.home(Direction.none);
      overlay.toast('Statistics reset');
      await app.run(1100);
      await snap('toast');
      await app.close();
    }, skip: _dir.isEmpty);
  }
}
