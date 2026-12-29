import '../../model/world.dart';
import 'beach_art.dart';
import 'desert_art.dart';
import 'devil_art.dart';
import 'emoji_art.dart';
import 'jungle_art.dart';
import 'santa_art.dart';
import 'world_art.dart';

export 'world_art.dart';

WorldArt artOf(WorldId id) => switch (id) {
  WorldId.jungle => jungleArt,
  WorldId.desert => desertArt,
  WorldId.beach => beachArt,
  WorldId.emoji => emojiArt,
  WorldId.santa => santaArt,
  WorldId.devil => devilArt,
};
