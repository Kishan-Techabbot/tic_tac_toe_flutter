import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/match.dart';
import '../model/rival.dart';
import 'overlay_view_model.dart';
import 'save_view_model.dart';

enum Place {
  splash,
  home,
  modes,
  difficulty,
  versus,
  profile,
  worlds,
  settings,
  stats,
  privacy,
  game,
}

/// One visit to a place. Every visit is its own object, even to the same place.
class Visit {
  Visit(this.place, [this.match]);
  final Place place;
  final MatchSetup? match;
}

enum Direction { forward, back, none }

class NavState {
  const NavState(this.stack, this.direction);
  final List<Visit> stack;
  final Direction direction;
  Visit get current => stack.last;
}

final navigationProvider = NotifierProvider<NavigationViewModel, NavState>(
  NavigationViewModel.new,
);

class NavigationViewModel extends Notifier<NavState> {
  @override
  NavState build() => NavState([Visit(Place.splash)], Direction.none);

  void _show(List<Visit> stack, Direction d) {
    ref.read(overlayProvider.notifier).closeAll();
    state = NavState(stack, d);
  }

  void go(Place p, [MatchSetup? match]) {
    if (state.current.place != p) {
      _show([...state.stack, Visit(p, match)], Direction.forward);
    }
  }

  bool back() {
    if (state.stack.length < 2) return false;
    _show(state.stack.sublist(0, state.stack.length - 1), Direction.back);
    return true;
  }

  void home([Direction d = Direction.back]) => _show([Visit(Place.home)], d);

  /// Splash is over, by itself or by a tap.
  void leaveSplash() {
    if (state.current.place == Place.splash) home(Direction.forward);
  }

  void startMatch(MatchMode mode, [Difficulty? difficulty]) {
    final setup = _remember(mode, difficulty);
    go(Place.game, setup);
  }

  /// Swaps the running match for another, e.g. one difficulty up.
  void replaceMatch(MatchMode mode, Difficulty difficulty) => _show([
    ...state.stack.take(state.stack.length - 1),
    Visit(Place.game, _remember(mode, difficulty)),
  ], Direction.forward);

  void quickPlay() {
    final last = ref.read(saveProvider).lastMatch;
    startMatch(last.mode, last.difficulty);
  }

  MatchSetup _remember(MatchMode mode, Difficulty? difficulty) {
    final save = ref.read(saveProvider.notifier),
        setup = MatchSetup(
          mode,
          difficulty ?? ref.read(saveProvider).lastMatch.difficulty,
        );
    save.setLastMatch(setup);
    return setup;
  }
}
