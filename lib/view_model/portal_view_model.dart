import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/haptic_service.dart';
import '../data/sound_service.dart';
import '../model/world.dart';
import 'save_view_model.dart';
import 'timers.dart';

/// Travel between worlds: the next one opens as a circle from the tap.
class Portal {
  const Portal(this.world, this.origin, {this.arrived = false});
  final WorldId world;
  final Offset origin;

  /// The new world is in place and the cover is lifting.
  final bool arrived;
}

final portalProvider = NotifierProvider<PortalViewModel, Portal?>(
  PortalViewModel.new,
);

class PortalViewModel extends Notifier<Portal?> {
  final _timers = Timers();

  @override
  Portal? build() {
    ref.onDispose(_timers.cancel);
    return null;
  }

  void travel(WorldId to, Offset origin) {
    final settings = ref.read(settingsProvider),
        save = ref.read(saveProvider.notifier);
    if (state != null || settings.world == to) return;
    ref.read(feedbackProvider)
      ..sound(Sfx.whoosh)
      ..buzz(Buzz.tap);
    void swap() {
      save.setSettings(ref.read(settingsProvider).copyWith(world: to));
      ref.read(soundServiceProvider).prepare(to);
    }

    if (ref.read(reducedMotionProvider)) return swap();
    state = Portal(to, origin);
    _timers.after(830, () {
      swap();
      // Two frames, so the new world is painted before its cover lifts.
      _timers.after(48, () => state = Portal(to, origin, arrived: true));
      _timers.after(448, () => state = null);
    });
  }
}
