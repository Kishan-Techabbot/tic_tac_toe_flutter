import 'dart:async';

/// Delayed steps that can all be dropped at once.
class Timers {
  final _live = <Timer>{};

  void after(int ms, void Function() step) {
    late final Timer t;
    t = Timer(Duration(milliseconds: ms), () {
      _live.remove(t);
      step();
    });
    _live.add(t);
  }

  void cancel() {
    for (final t in _live) {
      t.cancel();
    }
    _live.clear();
  }
}
