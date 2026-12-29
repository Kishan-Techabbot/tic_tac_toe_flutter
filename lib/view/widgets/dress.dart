import 'package:flutter/widgets.dart';

import '../../art/worlds/art.dart';
import '../../model/world.dart';
import '../../theme/metrics.dart';
import '../../theme/skin.dart';

/// Hands the current skin and screen metrics to every widget below.
class Dress extends InheritedWidget {
  const Dress({
    super.key,
    required this.skin,
    required this.metrics,
    required super.child,
  });
  final Skin skin;
  final Metrics metrics;

  @override
  bool updateShouldNotify(Dress old) =>
      old.skin != skin ||
      old.metrics.size != metrics.size ||
      old.metrics.safe != metrics.safe;
}

extension DressContext on BuildContext {
  Dress get _dress => dependOnInheritedWidgetOfExactType<Dress>()!;
  Skin get skin => _dress.skin;
  Metrics get metrics => _dress.metrics;
  WorldId get world => skin.id;
  WorldArt get art => artOf(world);

  /// Rems to pixels.
  double r(double rems) => _dress.metrics.r(rems);
}
