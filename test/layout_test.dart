// Every screen and dialog, on many shapes of screen, must lay out without overflow.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tac_toe_mobile/art/worlds/icons.dart';
import 'package:tic_tac_toe_mobile/model/match.dart';
import 'package:tic_tac_toe_mobile/model/rival.dart';
import 'package:tic_tac_toe_mobile/model/save_data.dart';
import 'package:tic_tac_toe_mobile/model/world.dart';
import 'package:tic_tac_toe_mobile/view/widgets/ad_banner.dart';
import 'package:tic_tac_toe_mobile/view/widgets/controls.dart';
import 'package:tic_tac_toe_mobile/view/widgets/text.dart';
import 'package:tic_tac_toe_mobile/view_model/ad_view_model.dart';
import 'package:tic_tac_toe_mobile/view_model/navigation_view_model.dart';
import 'package:tic_tac_toe_mobile/view_model/overlay_view_model.dart';

import 'tool/harness.dart';

const _sizes = [
  Size(320, 568), Size(360, 640), Size(384, 832), Size(430, 932), // phones
  Size(568, 320),
  Size(640, 360),
  Size(832, 384),
  Size(932, 430), // on their side
  Size(600, 960), Size(800, 1280), Size(1024, 1366), // tablets
  Size(960, 600), Size(1280, 800), Size(1366, 1024), Size(1707, 1067), //
  Size(673, 841), Size(500, 500), Size(1000, 500), // foldables and split screen
];

void main() {
  for (final (size, ads) in [
    for (final s in _sizes) ...[(s, false), (s, true)],
  ]) {
    final name = '${size.width.round()}x${size.height.round()}';
    testWidgets(ads ? '$name with a banner' : name, (t) async {
      final world = WorldId.values[_sizes.indexOf(size) % 6],
          long = 'W' * nameMaxLength;
      final save = SaveData(
        settings: Settings(world: world),
        profile: Profile(long, 'a1'),
        guest: Profile(long, 'a2'),
        stats: seededSave(world).stats,
      );
      final app = await boot(
        t,
        save: save,
        size: size,
        dpr: 1,
        overrides: [if (ads) adServiceProvider.overrideWithValue(FakeAds())],
        safe: size.width > size.height
            ? const EdgeInsets.fromLTRB(30, 0, 30, 20)
            : const EdgeInsets.fromLTRB(0, 30, 0, 24),
      );
      final overlay = app.box.read(overlayProvider.notifier);
      void check(String what) {
        final e = t.takeException();
        if (e != null) {
          fail(
            '$what in ${world.name}: ${e.toString().split('\n').take(3).join(' ')}',
          );
        }
        final screen = (Offset.zero & size).inflate(1);
        for (final text in find.byType(Txt).evaluate()) {
          final box = text.renderObject! as RenderBox,
              at = box.localToGlobal(Offset.zero) & box.size;
          if (at.left < screen.left || at.right > screen.right) {
            fail(
              '$what in ${world.name}: "${(text.widget as Txt).text}" leaves the screen at $at',
            );
          }
        }
      }

      void clearOfAd(String what) {
        if (!ads) return;
        final top =
            size.height -
            (size.width > size.height ? 20 : 24) -
            BannerSpace.sizeFor(size).height;
        for (final b in find.byType(Press).evaluate()) {
          final box = b.renderObject! as RenderBox;
          expect(
            box.localToGlobal(box.size.bottomLeft(Offset.zero)).dy,
            lessThanOrEqualTo(top),
            reason: '$what button under the ad',
          );
        }
      }

      await app.run(3400);
      check('home');
      clearOfAd('home');
      for (final p in Place.values) {
        if (p == Place.splash || p == Place.home || p == Place.game) continue;
        app.nav
          ..home(Direction.none)
          ..go(p);
        await app.run(900);
        check(p.name);
      }
      Future<void> dialog(DialogContent c) async {
        final id = overlay.open(c);
        await app.run(800);
        check('${c.runtimeType}');
        overlay.close(id);
        await app.run(400);
      }

      await dialog(const AboutContent());
      await dialog(
        ConfirmContent(
          title: 'Reset statistics?',
          text:
              'This erases player names, characters and all your statistics. It cannot be undone.',
          yes: 'Erase',
          glyph: Glyph.trash,
          onYes: () {},
        ),
      );
      for (final (mode, moves) in [
        (MatchMode.pvp, [0, 3, 1, 4, 2]),
        (MatchMode.cpu, [0, 3, 1, 4, 2]),
        (MatchMode.cpu, [0, 3, 1, 4, 8, 5]),
        (MatchMode.cpu, [0, 1, 2, 4, 3, 5, 7, 6, 8]),
      ]) {
        app.nav
          ..home(Direction.none)
          ..go(Place.game, MatchSetup(mode, Difficulty.medium));
        await app.run(700);
        check('game');
        clearOfAd('game');
        app.match.openPause();
        await app.run(600);
        check('pause');
        overlay.closeAll();
        moves.forEach(app.match.force);
        await app.run(900);
        check('game over');
        await app.run(2400);
        check('result');
      }
      overlay.toast('Game reset', 'Fresh start');
      await app.run(900);
      check('toast');
      await app.close();
    });
  }
}
