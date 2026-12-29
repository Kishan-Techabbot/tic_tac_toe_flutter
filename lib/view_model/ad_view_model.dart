import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/ad_config.dart';
import '../data/ad_service.dart';

final adServiceProvider = Provider<AdService>((_) => const NoAdService());

final winAdProvider = Provider<WinAd>(
  (ref) => WinAd(ref.watch(adServiceProvider)),
);

/// The full-screen ad between a win and whatever the player starts next.
class WinAd {
  WinAd(this._ads);
  final AdService _ads;
  int _wins = 0;
  bool _showing = false;

  void won() {
    _wins++;
    _ads.prepare(); // retries after an earlier failure
  }

  /// Runs [next], after an ad if one is due and loaded.
  void playOn(void Function() next) {
    if (_showing) return;
    if (_wins < AdConfig.winsPerAd) return next();
    _showing = _ads.show(() {
      _showing = false;
      next();
    });
    if (!_showing) return next();
    _wins = 0;
  }
}
