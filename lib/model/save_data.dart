import 'package:characters/characters.dart';

import 'match.dart';
import 'rival.dart';
import 'world.dart';

typedef Json = Map<String, dynamic>;

const nameMaxLength = 12, avatarSlots = ['a1', 'a2', 'a3', 'a4'];

T _read<T>(Object? v, T fallback) => v is T ? v : fallback;
T _enum<T extends Enum>(List<T> values, Object? name, T fallback) =>
    values.where((v) => v.name == name).firstOrNull ?? fallback;

/// A player's name and character.
class Profile {
  const Profile(this.name, this.avatar);
  Profile.fromJson(Object? j, Profile d)
    : name = _read((j as Json?)?['name'], d.name),
      avatar = avatarSlots.contains(j?['avatar'])
          ? j!['avatar'] as String
          : d.avatar;
  final String name, avatar;
  Json toJson() => {'name': name, 'avatar': avatar};

  static String cleanName(String raw, String fallback) {
    final name = raw
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .characters
        .take(nameMaxLength)
        .toString();
    return name.isEmpty ? fallback : name;
  }
}

class Settings {
  const Settings({
    this.world = WorldId.jungle,
    this.sound = true,
    this.volume = .7,
    this.vibration = true,
  });
  Settings.fromJson(Json j)
    : world = _enum(WorldId.values, j['theme'], WorldId.jungle),
      sound = _read(j['sound'], true),
      volume = _read<num>(j['volume'], .7).toDouble().clamp(0, 1),
      vibration = _read(j['vibration'], true);
  final WorldId world;
  final bool sound, vibration;
  final double volume;
  Settings copyWith({
    WorldId? world,
    bool? sound,
    double? volume,
    bool? vibration,
  }) => Settings(
    world: world ?? this.world,
    sound: sound ?? this.sound,
    volume: volume ?? this.volume,
    vibration: vibration ?? this.vibration,
  );
  Json toJson() => {
    'theme': world.name,
    'sound': sound,
    'volume': volume,
    'vibration': vibration,
  };
}

/// Wins, losses and draws.
class Tally {
  const Tally([this.wins = 0, this.losses = 0, this.draws = 0]);
  Tally.fromJson(Object? j)
    : wins = _read((j as Json?)?['wins'], 0),
      losses = _read(j?['losses'], 0),
      draws = _read(j?['draws'], 0);
  final int wins, losses, draws;
  int get total => wins + losses + draws;
  int get winRate => total == 0 ? 0 : (wins / total * 100).round();
  Tally plus(Outcome o) => Tally(
    wins + (o == Outcome.win ? 1 : 0),
    losses + (o == Outcome.loss ? 1 : 0),
    draws + (o == Outcome.draw ? 1 : 0),
  );
  Json toJson() => {'wins': wins, 'losses': losses, 'draws': draws};
}

/// Wins, losses and streaks count matches against the computer only, because in
/// pass-and-play one person can move for both sides. Friend matches are counted separately.
class Stats {
  const Stats({
    this.games = 0,
    this.friendGames = 0,
    this.streak = 0,
    this.bestStreak = 0,
    this.overall = const Tally(),
    this.byDifficulty = const {},
  });
  Stats.fromJson(Json j)
    : games = _read(j['games'], 0),
      friendGames = _read(j['pvpGames'], 0),
      streak = _read(j['streak'], 0),
      bestStreak = _read(j['bestStreak'], 0),
      overall = Tally.fromJson(j),
      byDifficulty = {
        for (final d in Difficulty.values)
          d: Tally.fromJson((j['byDifficulty'] as Json?)?[d.name]),
      };
  final int games, friendGames, streak, bestStreak;
  final Tally overall;
  final Map<Difficulty, Tally> byDifficulty;
  Tally of(Difficulty d) => byDifficulty[d] ?? const Tally();

  Stats record(RoundResult r) {
    if (!r.versusCpu) {
      return Stats(
        games: games + 1,
        friendGames: friendGames + 1,
        streak: streak,
        bestStreak: bestStreak,
        overall: overall,
        byDifficulty: byDifficulty,
      );
    }
    final d = r.setup.difficulty,
        run = r.outcome == Outcome.win ? streak + 1 : 0;
    return Stats(
      games: games + 1,
      friendGames: friendGames,
      streak: run,
      bestStreak: run > bestStreak ? run : bestStreak,
      overall: overall.plus(r.outcome),
      byDifficulty: {...byDifficulty, d: of(d).plus(r.outcome)},
    );
  }

  Json toJson() => {
    'games': games,
    'pvpGames': friendGames,
    'streak': streak,
    'bestStreak': bestStreak,
    ...overall.toJson(),
    'byDifficulty': {for (final d in Difficulty.values) d.name: of(d).toJson()},
  };
}

/// Everything the game remembers.
class SaveData {
  const SaveData({
    this.profile = const Profile('Player 1', 'a1'),
    this.guest = const Profile('Player 2', 'a2'),
    this.settings = const Settings(),
    this.lastMatch = const MatchSetup(MatchMode.cpu, Difficulty.easy),
    this.stats = const Stats(),
  });

  /// Unknown or damaged fields fall back to their defaults one by one.
  factory SaveData.fromJson(Json j) {
    const d = SaveData();
    T slice<T>(String key, T Function(Json) build, T fallback) {
      try {
        return j[key] is Json ? build(j[key] as Json) : fallback;
      } catch (_) {
        return fallback;
      }
    }

    return SaveData(
      profile: slice(
        'profile',
        (v) => Profile.fromJson(v, d.profile),
        d.profile,
      ),
      guest: slice('guest', (v) => Profile.fromJson(v, d.guest), d.guest),
      settings: slice('settings', Settings.fromJson, d.settings),
      lastMatch: slice(
        'lastMatch',
        (v) => MatchSetup(
          _enum(MatchMode.values, v['mode'], MatchMode.cpu),
          _enum(Difficulty.values, v['difficulty'], Difficulty.easy),
        ),
        d.lastMatch,
      ),
      stats: slice('stats', Stats.fromJson, d.stats),
    );
  }

  final Profile profile, guest;
  final Settings settings;
  final MatchSetup lastMatch;
  final Stats stats;

  SaveData copyWith({
    Profile? profile,
    Profile? guest,
    Settings? settings,
    MatchSetup? lastMatch,
    Stats? stats,
  }) => SaveData(
    profile: profile ?? this.profile,
    guest: guest ?? this.guest,
    settings: settings ?? this.settings,
    lastMatch: lastMatch ?? this.lastMatch,
    stats: stats ?? this.stats,
  );

  Json toJson() => {
    'version': 1,
    'profile': profile.toJson(),
    'guest': guest.toJson(),
    'settings': settings.toJson(),
    'lastMatch': {
      'mode': lastMatch.mode.name,
      'difficulty': lastMatch.difficulty.name,
    },
    'stats': stats.toJson(),
  };
}
