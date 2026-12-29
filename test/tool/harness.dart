import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tac_toe_mobile/data/ad_service.dart';
import 'package:tic_tac_toe_mobile/data/haptic_service.dart';
import 'package:tic_tac_toe_mobile/data/save_repository.dart';
import 'package:tic_tac_toe_mobile/model/rival.dart';
import 'package:tic_tac_toe_mobile/model/save_data.dart';
import 'package:tic_tac_toe_mobile/model/world.dart';
import 'package:tic_tac_toe_mobile/theme/textures.dart';
import 'package:tic_tac_toe_mobile/view/app.dart';
import 'package:tic_tac_toe_mobile/view/effects/effects.dart';
import 'package:tic_tac_toe_mobile/view_model/match_view_model.dart';
import 'package:tic_tac_toe_mobile/view_model/navigation_view_model.dart';
import 'package:tic_tac_toe_mobile/view_model/overlay_view_model.dart';
import 'package:tic_tac_toe_mobile/view_model/save_view_model.dart';

final shotKey = GlobalKey();

/// The same save the template's screenshots were taken with.
SaveData seededSave(WorldId world) => SaveData(
  settings: Settings(world: world),
  stats: const Stats(
    games: 14,
    friendGames: 3,
    streak: 2,
    bestStreak: 4,
    overall: Tally(6, 3, 2),
    byDifficulty: {
      Difficulty.easy: Tally(4, 1),
      Difficulty.medium: Tally(2, 1, 1),
      Difficulty.hard: Tally(0, 1, 1),
    },
  ),
);

Future<void> loadFonts() async {
  for (final f
      in jsonDecode(await rootBundle.loadString('FontManifest.json')) as List) {
    final loader = FontLoader(f['family'] as String);
    for (final a in f['fonts'] as List) {
      loader.addFont(rootBundle.load(a['asset'] as String));
    }
    await loader.load();
  }
}

/// The running app and its view models.
class Rig {
  Rig(this.t, this.box, this.saves);
  final WidgetTester t;
  final ProviderContainer box;
  final MemorySaveRepository saves;

  NavigationViewModel get nav => box.read(navigationProvider.notifier);
  Place get place => box.read(navigationProvider).current.place;
  Overlays get overlays => box.read(overlayProvider);
  MatchViewModel get match =>
      box.read(matchProvider(box.read(navigationProvider).current).notifier);
  MatchState get matchState =>
      box.read(matchProvider(box.read(navigationProvider).current));

  /// Advances time in small steps so timers and animations interleave as on a device.
  Future<void> run(int millis) async {
    for (var left = millis; left > 0; left -= 40) {
      await t.pump(Duration(milliseconds: left < 40 ? left : 40));
    }
  }

  Future<void> close() async {
    box.read(effectsProvider).calm();
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
    box.read(effectsProvider).pause();
    box.dispose();
    await t.pump();
  }
}

Future<Rig> boot(
  WidgetTester t, {
  SaveData save = const SaveData(),
  Size size = const Size(384, 832),
  double dpr = 2,
  EdgeInsets safe = EdgeInsets.zero,
  List<Override> overrides = const [],
}) async {
  final pad = FakeViewPadding(
    left: safe.left * dpr,
    top: safe.top * dpr,
    right: safe.right * dpr,
    bottom: safe.bottom * dpr,
  );
  t.view
    ..devicePixelRatio = dpr
    ..physicalSize = size * dpr
    ..padding = pad
    ..viewPadding = pad;
  addTearDown(t.view.reset);
  await t.runAsync(() async {
    await loadFonts();
    await GrainTexture.load();
  });
  final saves = MemorySaveRepository(save);
  final box = ProviderContainer(
    overrides: [
      saveRepositoryProvider.overrideWithValue(saves),
      hapticServiceProvider.overrideWithValue(_QuietHaptics()),
      ...overrides,
    ],
  );
  await t.pumpWidget(
    UncontrolledProviderScope(
      container: box,
      child: RepaintBoundary(key: shotKey, child: const TicTacToeApp()),
    ),
  );
  return Rig(t, box, saves);
}

class _QuietHaptics extends HapticService {
  _QuietHaptics() : super(supported: true);
  @override
  void play(Buzz buzz) {}
}

/// Reserves the banner's room, and pretends to show full-screen ads until [close] is called.
class FakeAds extends NoAdService {
  FakeAds({this.available = true});
  final bool available;
  int shown = 0;
  late void Function() close;
  @override
  bool get supported => true;
  @override
  bool show(void Function() done) {
    if (!available) return false;
    shown++;
    close = done;
    return true;
  }
}

Future<void> shot(WidgetTester t, String path) async {
  final box =
      shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await t.runAsync(() async {
    final img = await box.toImage(pixelRatio: t.view.devicePixelRatio);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(data!.buffer.asUint8List());
  });
}
