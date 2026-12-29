import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/game.dart';
import '../model/match.dart';
import '../model/rival.dart';
import '../model/save_data.dart';
import 'match_view_model.dart';
import 'navigation_view_model.dart';
import 'overlay_view_model.dart';
import 'save_view_model.dart';
import 'timers.dart';

/// The system back button and every on-screen one. False leaves the app.
bool goBack(WidgetRef ref) {
  if (ref.read(overlayProvider.notifier).back()) return true;
  final visit = ref.read(navigationProvider).current;
  if (visit.place == Place.game) {
    ref.read(matchProvider(visit).notifier).back();
    return true;
  }
  return ref.read(navigationProvider.notifier).back();
}

/* ---------- home ---------- */

/// Line under PLAY: who a tap will face.
final playLabelProvider = Provider<String>((ref) {
  final last = ref.watch(saveProvider.select((s) => s.lastMatch));
  if (last.mode == MatchMode.pvp) {
    return 'vs ${ref.watch(saveProvider.select((s) => s.guest.name))}';
  }
  return 'vs ${ref.watch(worldProvider).rival(last.difficulty)}, ${last.difficulty.label}';
});

/// The board on the home screen plays by itself.
final demoProvider = NotifierProvider.autoDispose<DemoViewModel, GameState>(
  DemoViewModel.new,
);

class DemoViewModel extends Notifier<GameState> {
  static const scripts = [
    [4, 0, 2, 6, 3, 5, 8, 1, 7],
    [0, 4, 8, 2, 6, 7, 3],
    [4, 1, 0, 8, 6, 2, 3],
  ];
  final _timers = Timers();
  int _script = 0, _step = 0;
  bool _held = false;

  @override
  GameState build() {
    ref.onDispose(_timers.cancel);
    if (ref.watch(reducedMotionProvider)) {
      return scripts[1].fold(GameState.start(), (g, i) => g.play(i));
    }
    _timers.after(700, _tick);
    return GameState.start();
  }

  void _tick() {
    final script = scripts[_script];
    if (state.playing && _step < script.length) {
      state = state.play(script[_step++]);
      _timers.after(780, _tick);
    } else if (state.line != null && !_held) {
      _held = true; // the winning line stays a while
      ref.notifyListeners();
      _timers.after(2200, _tick);
    } else {
      _held = false;
      _script = (_script + 1) % scripts.length;
      _step = 0;
      state = GameState.start();
      _timers.after(600, _tick);
    }
  }

  /// The strike appears one beat after the last mark.
  bool get showsLine => _held;
}

/* ---------- pick a rival ---------- */

final difficultyProvider =
    NotifierProvider.autoDispose<DifficultyViewModel, Difficulty>(
      DifficultyViewModel.new,
    );

class DifficultyViewModel extends Notifier<Difficulty> {
  @override
  Difficulty build() => ref.read(saveProvider).lastMatch.difficulty;
  void pick(Difficulty d) => state = d;
  void start() =>
      ref.read(navigationProvider.notifier).startMatch(MatchMode.cpu, state);
}

/* ---------- players ---------- */

/// Characters being chosen; saved together with the names.
class PlayersDraft {
  const PlayersDraft(this.profile, this.guest);
  final String profile, guest;
}

final playersProvider =
    NotifierProvider.autoDispose<PlayersViewModel, PlayersDraft>(
      PlayersViewModel.new,
    );

class PlayersViewModel extends Notifier<PlayersDraft> {
  @override
  PlayersDraft build() {
    final s = ref.read(saveProvider);
    return PlayersDraft(s.profile.avatar, s.guest.avatar);
  }

  void pickProfile(String id) => state = PlayersDraft(
    id,
    state.guest == id ? avatarSlots.firstWhere((a) => a != id) : state.guest,
  );

  void pickGuest(String id) {
    if (id != state.profile) state = PlayersDraft(state.profile, id);
  }

  void save(String name, [String? guestName]) {
    final save = ref.read(saveProvider.notifier);
    if (guestName != null) save.setGuest(guestName, state.guest);
    save.setProfile(name, state.profile);
  }
}
