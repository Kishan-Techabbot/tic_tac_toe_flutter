import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/haptic_service.dart';
import '../data/save_repository.dart';
import '../data/sound_service.dart';
import '../model/match.dart';
import '../model/save_data.dart';
import '../model/world.dart';

/* Services. `main` replaces these with the real ones. */
final saveRepositoryProvider = Provider<SaveRepository>(
  (_) => MemorySaveRepository(),
);
final soundServiceProvider = Provider<SoundService>(
  (_) => const SilentSoundService(),
);
final hapticServiceProvider = Provider<HapticService>((_) => HapticService());

/// The device asks for less motion.
final reducedMotionProvider = Provider<bool>(
  (_) => WidgetsBinding
      .instance
      .platformDispatcher
      .accessibilityFeatures
      .disableAnimations,
);

/// The whole save. Every change goes through here and is stored at once.
final saveProvider = NotifierProvider<SaveViewModel, SaveData>(
  SaveViewModel.new,
);

class SaveViewModel extends Notifier<SaveData> {
  @override
  SaveData build() => ref.watch(saveRepositoryProvider).load();

  void _set(SaveData next) {
    state = next;
    ref.read(saveRepositoryProvider).save(next);
  }

  void setSettings(Settings s) => _set(state.copyWith(settings: s));
  void setLastMatch(MatchSetup m) => _set(state.copyWith(lastMatch: m));
  void record(RoundResult r) =>
      _set(state.copyWith(stats: state.stats.record(r)));

  void setProfile(String name, String avatar) => _set(
    _distinct(
      state.copyWith(
        profile: Profile(Profile.cleanName(name, 'Player 1'), avatar),
      ),
    ),
  );
  void setGuest(String name, String avatar) => _set(
    _distinct(
      state.copyWith(
        guest: Profile(Profile.cleanName(name, 'Player 2'), avatar),
      ),
    ),
  );

  /// The two players never share a character.
  static SaveData _distinct(SaveData d) => d.guest.avatar != d.profile.avatar
      ? d
      : d.copyWith(
          guest: Profile(
            d.guest.name,
            avatarSlots.firstWhere((a) => a != d.profile.avatar),
          ),
        );

  void resetStats() => _set(state.copyWith(stats: const Stats()));

  /// Names, characters, last match and statistics. Sound, vibration and the chosen world stay.
  void resetGame() => _set(SaveData(settings: state.settings));
}

final settingsProvider = Provider<Settings>(
  (ref) => ref.watch(saveProvider.select((s) => s.settings)),
);
final worldIdProvider = Provider<WorldId>(
  (ref) => ref.watch(settingsProvider.select((s) => s.world)),
);
final worldProvider = Provider<World>(
  (ref) => World.of(ref.watch(worldIdProvider)),
);

/// Sound and vibration cues, as far as the settings allow.
final feedbackProvider = Provider<Cues>(Cues.new);

class Cues {
  Cues(this._ref);
  final Ref _ref;

  void sound(Sfx s) {
    final set = _ref.read(settingsProvider);
    if (set.sound) {
      _ref.read(soundServiceProvider).play(set.world, s, set.volume);
    }
  }

  void buzz(Buzz b) {
    if (_ref.read(settingsProvider).vibration) {
      _ref.read(hapticServiceProvider).play(b);
    }
  }

  void click() {
    sound(Sfx.click);
    buzz(Buzz.tap);
  }
}
