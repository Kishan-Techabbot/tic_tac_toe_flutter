import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../data/ad_config.dart';
import '../../data/ad_service.dart';
import '../../view_model/ad_view_model.dart';
import '../../view_model/navigation_view_model.dart';
import 'dress.dart';

/// Where the banner goes and how much room it takes.
abstract final class BannerSpace {
  static const places = {Place.home, Place.settings, Place.game};

  /// Tablets held upright have room for the large banner; everything else gets the standard one.
  static AdSize sizeFor(Size s) =>
      s.width >= 760 && s.height >= 900 && s.height > s.width
      ? AdSize.leaderboard
      : AdSize.banner;

  /// The banner and the distance to the controls above, so nobody hits the ad by accident.
  static double heightFor(Size s) =>
      sizeFor(s).height + (s.height < 500 ? 12 : 20);
}

/// The one banner of the app. It lies over the screens and under the dialogs, and stays loaded
/// while the player moves between screens.
class BannerLayer extends ConsumerStatefulWidget {
  const BannerLayer({super.key});
  @override
  ConsumerState<BannerLayer> createState() => _BannerLayerState();
}

class _BannerLayerState extends ConsumerState<BannerLayer> {
  late final ValueListenable<bool> _ready = ref.read(adServiceProvider).ready;
  BannerAd? _ad;
  AdSize? _size;
  bool _loaded = false;
  Timer? _retry;

  @override
  void initState() {
    super.initState();
    _ready.addListener(_load);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final size = BannerSpace.sizeFor(MediaQuery.sizeOf(context));
    if (size == _size) return;
    _size = size; // first build, or a tablet was turned
    _drop();
    _load();
  }

  @override
  void dispose() {
    _ready.removeListener(_load);
    _drop();
    super.dispose();
  }

  void _drop() {
    _retry?.cancel();
    _ad?.dispose();
    _ad = null;
    _loaded = false;
  }

  void _load() {
    if (!_ready.value || _ad != null) return;
    _ad = BannerAd(
      adUnitId: AdConfig.banner,
      size: _size!,
      request: AdMobService.request,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (mounted && ad == _ad) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, e) {
          debugPrint('Banner not loaded: $e');
          // A failed refresh keeps the current ad.
          if (!mounted || ad != _ad || _loaded) return;
          _drop();
          _retry = Timer(const Duration(minutes: 1), _load);
        },
      ),
    )..load();
  }

  @override
  Widget build(BuildContext context) {
    final place = ref.watch(navigationProvider.select((n) => n.current.place));
    if (!_loaded || !BannerSpace.places.contains(place)) {
      return const SizedBox();
    }
    return Padding(
      padding: EdgeInsets.only(bottom: context.metrics.page.bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          width: _size!.width.toDouble(),
          height: _size!.height.toDouble(),
          child: AdWidget(key: ObjectKey(_ad), ad: _ad!),
        ),
      ),
    );
  }
}
