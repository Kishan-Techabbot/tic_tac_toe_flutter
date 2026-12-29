import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';

abstract interface class AdService {
  /// Whether this device gets ads at all. Screens keep room for the banner if so.
  bool get supported;

  /// True once banners may be requested.
  ValueListenable<bool> get ready;

  /// Fetches the full-screen ad ahead of time.
  void prepare();

  /// Shows the full-screen ad and calls [done] when it is gone. False when there is none to show.
  bool show(VoidCallback done);
}

/// For tests and platforms without ads.
class NoAdService implements AdService {
  const NoAdService();
  @override
  bool get supported => false;
  @override
  ValueListenable<bool> get ready => const AlwaysStoppedAnimation(false);
  @override
  void prepare() {}
  @override
  bool show(VoidCallback done) => false;
}

/// Google AdMob. Without a connection, or when an ad fails, the game carries on as if there were none.
class AdMobService implements AdService {
  /// Children play this game, so ads are never personalised.
  static const request = AdRequest(nonPersonalizedAds: true);

  /// Google drops a loaded ad after an hour.
  static const _maxAge = Duration(minutes: 55);

  static AdService detect() =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? AdMobService()
      : const NoAdService();

  final _ready = ValueNotifier(false);
  InterstitialAd? _ad;
  DateTime _loadedAt = DateTime(0);
  bool _loading = false;

  @override
  bool get supported => true;
  @override
  ValueListenable<bool> get ready => _ready;

  /// Sets the SDK up for children; no ad may be requested before that.
  Future<void> init() async {
    try {
      final ads = MobileAds.instance;
      await ads.updateRequestConfiguration(
        RequestConfiguration(
          tagForChildDirectedTreatment: TagForChildDirectedTreatment.yes,
          maxAdContentRating: MaxAdContentRating.g,
        ),
      );
      await ads.initialize();
      _ready.value = true;
      prepare();
    } catch (e) {
      debugPrint('Ads unavailable: $e');
    }
  }

  void _dropExpired() {
    if (_ad == null || DateTime.now().difference(_loadedAt) < _maxAge) return;
    _ad!.dispose();
    _ad = null;
  }

  @override
  void prepare() {
    _dropExpired();
    if (!_ready.value ||
        AdConfig.interstitial.isEmpty ||
        _loading ||
        _ad != null) {
      return;
    }
    _loading = true;
    void failed(Object e) {
      _loading = false;
      debugPrint('Full-screen ad not loaded: $e');
    }

    InterstitialAd.load(
      adUnitId: AdConfig.interstitial,
      request: request,
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loading = false;
          _ad = ad;
          _loadedAt = DateTime.now();
        },
        onAdFailedToLoad: failed,
      ),
    ).catchError(failed);
  }

  @override
  bool show(VoidCallback done) {
    _dropExpired();
    final ad = _ad;
    if (ad == null) return false;
    _ad = null;
    var finished = false;
    void finish() {
      if (finished) return;
      finished = true;
      ad.dispose();
      prepare();
      _whenResumed(done);
    }

    void failed(Object e) {
      debugPrint('Full-screen ad not shown: $e');
      finish();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (_) => finish(),
      onAdFailedToShowFullScreenContent: (_, e) => failed(e),
    );
    ad.show().catchError(failed);
    return true;
  }

  /// The ad may close before the game is back in front, and a round started then would pause at once.
  static void _whenResumed(VoidCallback then) {
    final now = WidgetsBinding.instance.lifecycleState;
    if (now == null || now == AppLifecycleState.resumed) return then();
    late final AppLifecycleListener wait;
    wait = AppLifecycleListener(
      onResume: () {
        wait.dispose();
        then();
      },
    );
  }
}
