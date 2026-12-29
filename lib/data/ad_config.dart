import 'package:flutter/foundation.dart';

/// AdMob ad units (Android only). The app ID is in android/app/src/main/AndroidManifest.xml.
abstract final class AdConfig {
  /// Real ads run only in release builds: tapping your own live ads can get the AdMob account suspended.
  /// To try a release build with test ads: flutter build apk --release --dart-define=TEST_ADS=true
  static const testAds = !kReleaseMode || bool.fromEnvironment('TEST_ADS');

  static const banner = testAds
      ? 'ca-app-pub-3940256099942544/6300978111'
      : 'ca-app-pub-6852020653781326/5596181147';

  /// Full-screen ad after a win. Must be an *interstitial* unit: Google allows rewarded ads only when
  /// the player chooses to watch one. While the release ID is empty, release builds do not show it.
  static const interstitial = testAds
      ? 'ca-app-pub-3940256099942544/1033173712'
      : '';

  /// 1 shows it after every win, 2 after every second win, and so on.
  static const winsPerAd = 1;
}
