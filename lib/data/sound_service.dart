import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../model/world.dart';

enum Sfx { click, placeX, placeO, reject, turn, win, lose, draw, whoosh }

abstract interface class SoundService {
  /// Loads a world's clips ahead of time and drops the previous world's.
  Future<void> prepare(WorldId world);
  Future<void> play(WorldId world, Sfx sfx, double volume);
}

class SilentSoundService implements SoundService {
  const SilentSoundService();
  @override
  Future<void> prepare(WorldId world) async {}
  @override
  Future<void> play(WorldId world, Sfx sfx, double volume) async {}
}

/// Short clips from `assets/audio`; every world has its own instrument.
class AudioSoundService implements SoundService {
  final _pools = <String, Future<AudioPool>>{};
  Future<void>? _ready;

  Future<void> _init() async {
    try {
      // Play over the listener's own music instead of pausing it.
      await AudioPlayer.global.setAudioContext(
        AudioContextConfig(
          focus: AudioContextConfigFocus.mixWithOthers,
        ).build(),
      );
    } catch (e) {
      debugPrint('Audio unavailable: $e');
    }
  }

  String _clip(WorldId w, Sfx s) => '${w.name}_${s.name}';
  Future<AudioPool> _pool(String clip) => _pools[clip] ??=
      AudioPool.createFromAsset(path: 'audio/$clip.wav', maxPlayers: 3);

  @override
  Future<void> prepare(WorldId world) async {
    await (_ready ??= _init());
    for (final clip
        in _pools.keys.where((k) => !k.startsWith('${world.name}_')).toList()) {
      final old = _pools.remove(clip)!;
      Timer(
        const Duration(seconds: 3),
        () => old.then((p) => p.dispose()).catchError((_) {}),
      );
    }
    for (final s in Sfx.values) {
      try {
        await _pool(_clip(world, s));
      } catch (_) {
        _pools.remove(_clip(world, s));
      }
    }
  }

  @override
  Future<void> play(WorldId world, Sfx sfx, double volume) async {
    final clip = _clip(world, sfx);
    try {
      await (await _pool(clip)).start(volume: volume);
    } catch (_) {
      _pools.remove(clip); // a missing sound must never break the game
    }
  }
}
