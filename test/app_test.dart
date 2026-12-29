import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tac_toe_mobile/model/game.dart';
import 'package:tic_tac_toe_mobile/model/match.dart';
import 'package:tic_tac_toe_mobile/model/rival.dart';
import 'package:tic_tac_toe_mobile/model/save_data.dart';
import 'package:tic_tac_toe_mobile/model/world.dart';
import 'package:tic_tac_toe_mobile/view_model/ad_view_model.dart';
import 'package:tic_tac_toe_mobile/view_model/match_view_model.dart';
import 'package:tic_tac_toe_mobile/view_model/navigation_view_model.dart';
import 'package:tic_tac_toe_mobile/view_model/overlay_view_model.dart';

import 'tool/harness.dart';

Finder label(String s) => find.byWidgetPredicate(
  (w) =>
      w is Semantics &&
      (w.properties.label ?? '').startsWith(s) &&
      w.properties.onTap != null,
);
Finder cell(int i) => label('Row ${i ~/ 3 + 1}, column ${i % 3 + 1}');

void main() {
  Future<Rig> home(
    WidgetTester t, {
    SaveData save = const SaveData(),
    Size size = const Size(384, 832),
    FakeAds? ads,
  }) async {
    final app = await boot(
      t,
      save: save,
      size: size,
      dpr: 1,
      overrides: [
        rngProvider.overrideWithValue(Random(5)),
        if (ads != null) adServiceProvider.overrideWithValue(ads),
      ],
    );
    await app.run(3400);
    return app;
  }

  Future<void> tap(Rig app, Finder f, [int wait = 700]) async {
    await app.t.tap(f.last);
    await app.run(wait);
  }

  testWidgets('splash goes home by itself, or sooner on a tap', (t) async {
    final app = await boot(t, dpr: 1);
    await app.run(600);
    expect(app.place, Place.splash);
    await t.tapAt(const Offset(200, 400));
    await app.run(600);
    expect(app.place, Place.home);
    await app.close();
  });

  testWidgets('home, modes, rival, match; back pauses and leaving asks', (
    t,
  ) async {
    final app = await home(t);
    await tap(app, label('Modes'));
    await tap(app, label('Vs computer'));
    await tap(app, label('Medium'));
    await tap(app, label('Face Shade'));
    expect(
      (app.place, app.matchState.setup.difficulty),
      (Place.game, Difficulty.medium),
    );
    await tap(app, cell(4), 100);
    expect(app.matchState.game.board[4], Mark.x);
    await tap(app, cell(0), 100); // the computer is thinking: refused
    expect(app.matchState.game.moves.length, 1);
    expect(app.matchState.rejected.$2, 1);
    await app.run(1300);
    expect(app.matchState.game.moves.length, 2);

    await t.binding.handlePopRoute();
    await app.run(500);
    expect(app.matchState.paused, isTrue);
    expect(app.overlays.top!.content, isA<PausedContent>());
    await tap(app, label('Resume'));
    expect((app.matchState.paused, app.overlays.top), (false, null));

    await tap(app, label('Exit'));
    expect(app.overlays.top!.content, isA<ConfirmContent>());
    await tap(app, label('Cancel'));
    expect((app.place, app.matchState.paused), (Place.game, false));
    await tap(app, label('Exit'));
    await tap(app, label('Leave'));
    expect(app.place, Place.home);
    await app.close();
  });

  testWidgets('pausing holds the computer; only one move is ever pending', (
    t,
  ) async {
    final app = await home(t);
    app.nav.startMatch(MatchMode.cpu, Difficulty.easy);
    await app.run(500);
    app.match.play(0);
    app.match.openPause();
    await app.run(3000);
    expect(app.matchState.game.moves.length, 1);
    app.box.read(overlayProvider.notifier).back();
    await app.run(3000);
    expect(app.matchState.game.moves.length, 2);
    app.match.play(legalMoves(app.matchState.game.board).first);
    app.match.restart();
    await app.run(3000);
    expect(app.matchState.game.moves, isEmpty);
    await app.close();
  });

  testWidgets(
    'a win shows the result once, is saved, and a rematch swaps the starter',
    (t) async {
      final app = await home(t);
      app.nav.startMatch(MatchMode.pvp);
      await app.run(500);
      for (final i in [0, 3, 1, 4, 2]) {
        await tap(app, cell(i), 120);
      }
      await app.run(2600);
      expect(app.overlays.top!.content, isA<ResultContent>());
      expect(app.saves.data.stats.friendGames, 1);
      await t.binding.handlePopRoute(); // the result cannot be dismissed
      await app.run(400);
      expect(app.overlays.top, isNotNull);
      await tap(app, label('Rematch'));
      expect(app.overlays.top, isNull);
      expect(
        (
          app.matchState.round,
          app.matchState.game.turn,
          app.matchState.scores[Mark.x],
        ),
        (2, Mark.o, 1),
      );
      await app.close();
    },
  );

  testWidgets('beating a rival offers the next level', (t) async {
    final app = await home(t);
    app.nav.startMatch(MatchMode.cpu, Difficulty.easy);
    await app.run(500);
    [0, 3, 1, 4, 2].forEach(app.match.force);
    await app.run(3000);
    await tap(app, label('Try Medium'));
    expect(
      (
        app.place,
        app.matchState.setup.difficulty,
        app.matchState.game.moves.length,
      ),
      (Place.game, Difficulty.medium, 0),
    );
    expect(app.saves.data.lastMatch.difficulty, Difficulty.medium);
    await app.close();
  });

  testWidgets(
    'after a win, Rematch and Try Medium show an ad first; Menu, losses and draws do not',
    (t) async {
      final ads = FakeAds(), app = await home(t, ads: ads);
      Future<void> play(List<int> moves) async {
        moves.forEach(app.match.force);
        await app.run(3000);
      }

      app.nav.startMatch(MatchMode.pvp);
      await app.run(500);
      await play([0, 1, 2, 4, 3, 5, 7, 6, 8]); // draw
      await tap(app, label('Rematch'));
      expect((ads.shown, app.matchState.round), (0, 2));
      await play([0, 3, 1, 4, 2]);
      await tap(app, label('Rematch'));
      await tap(app, label('Rematch')); // ignored while the ad is up
      expect((ads.shown, app.matchState.round), (1, 2));
      ads.close();
      await app.run(700);
      expect((app.matchState.round, app.overlays.top), (3, null));

      app.nav.replaceMatch(MatchMode.cpu, Difficulty.easy);
      await app.run(500);
      await play([0, 3, 1, 4, 8, 5]); // the computer wins
      await tap(app, label('Rematch'));
      expect((ads.shown, app.matchState.round), (1, 2));

      app.nav.replaceMatch(MatchMode.cpu, Difficulty.easy);
      await app.run(500);
      await play([0, 3, 1, 4, 2]);
      await tap(app, label('Try Medium'));
      expect((ads.shown, app.matchState.setup.difficulty), (
        2,
        Difficulty.easy,
      ));
      ads.close();
      await app.run(700);
      expect(app.matchState.setup.difficulty, Difficulty.medium);

      await play([0, 3, 1, 4, 2]);
      await tap(app, label('Menu'));
      expect((ads.shown, app.place), (2, Place.home));
      await app.close();
    },
  );

  testWidgets('without a loaded ad, a rematch starts at once', (t) async {
    final app = await home(t, ads: FakeAds(available: false));
    app.nav.startMatch(MatchMode.pvp);
    await app.run(500);
    [0, 3, 1, 4, 2].forEach(app.match.force);
    await app.run(3000);
    await tap(app, label('Rematch'));
    expect((app.matchState.round, app.overlays.top), (2, null));
    await app.close();
  });

  testWidgets('About has no licences button', (t) async {
    final app = await home(t);
    app.nav.go(Place.settings);
    await app.run(600);
    await tap(app, label('About the game'));
    expect(app.overlays.top!.content, isA<AboutContent>());
    expect(label('Licences'), findsNothing);
    await tap(app, label('Close'));
    expect(app.overlays.top, isNull);
    await app.close();
  });

  testWidgets('leaving the app pauses a match', (t) async {
    final app = await home(t);
    app.nav.startMatch(MatchMode.pvp);
    await app.run(500);
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      t.binding.handleAppLifecycleStateChanged(s);
    }
    await app.run(500);
    expect(app.overlays.top!.content, isA<PausedContent>());
    await app.close();
  });

  testWidgets('travel to another world changes and saves it', (t) async {
    final app = await home(t);
    await tap(app, label('Themes'));
    await tap(app, label('Desert'), 1800);
    expect(app.saves.data.settings.world, WorldId.desert);
    expect(find.text('Playing'), findsOneWidget);
    await app.close();
  });

  testWidgets('names and characters are saved and stay distinct', (t) async {
    final app = await home(t);
    await tap(app, label('Edit profile'));
    await t.enterText(find.byType(EditableText), '  Asha  ');
    await tap(
      app,
      label('Tree frog').evaluate().isEmpty
          ? label(World.of(WorldId.jungle).characters[1])
          : label('Tree frog'),
    );
    await tap(app, label('Save'));
    expect(
      (app.saves.data.profile.name, app.saves.data.profile.avatar),
      ('Asha', 'a2'),
    );
    expect(app.saves.data.guest.avatar, isNot('a2'));
    expect(app.place, Place.home);
    await app.close();
  });

  testWidgets('settings switch, slide and reset', (t) async {
    final app = await home(t, save: seededSave(WorldId.jungle));
    app.nav.go(Place.settings);
    await app.run(600);
    await tap(app, label('Vibration'));
    expect(app.saves.data.settings.vibration, isFalse);
    final slider = t.getRect(
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == 'Volume',
      ),
    );
    await t.tapAt(slider.centerRight - const Offset(2, 0));
    await app.run(100);
    expect(app.saves.data.settings.volume, 1);
    await tap(app, label('Reset statistics'));
    await tap(
      app,
      label('Reset').evaluate().isEmpty
          ? label('Reset')
          : find.descendant(
              of: find.byType(MaterialApp),
              matching: label('Reset'),
            ),
    );
    expect(app.saves.data.stats.games, 0);
    expect(app.overlays.toast?.title, 'Statistics reset');
    await app.close();
  });
}
