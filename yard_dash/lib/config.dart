/// Yard Dash - central monetization config.
///
/// ============================================================
///  SWAP YOUR REAL IDS IN HERE BEFORE PUBLISHING
/// ============================================================
///
/// Every value below is currently one of Google's official TEST ids, which
/// always serve test ads and never pay out. They are safe to use while
/// developing. Clicking real ads on your own device can get an AdMob account
/// banned, so keep the test ids until the app is ready for release.
///
/// To go live:
///  1. Create the app in AdMob (https://admob.google.com) and create one
///     "Banner" and one "Interstitial" ad unit.
///  2. Paste the ad unit ids into [androidBannerAdUnitId] and
///     [androidInterstitialAdUnitId] below.
///  3. Paste the AdMob APP id (the one with a "~") into
///     android/app/build.gradle.kts -> manifestPlaceholders["admobAppId"].
///     It is also copied in [admobAppIdForReference] below just so all ids
///     live in one place; Android reads the gradle value.
///  4. In Google Play Console create a one-time (non-consumable) in-app
///     product whose id is exactly [removeAdsProductId].
library;

class AppConfig {
  AppConfig._();

  static const String appName = 'Yard Dash';
  static const String studioName = 'TrueReality Games';
  static const String supportEmail = 'truereality333@gmail.com';

  // ---------------------------------------------------------------- AdMob --

  /// Reference copy only. Android reads the value from
  /// android/app/build.gradle.kts (manifestPlaceholders["admobAppId"]).
  /// TEST app id: ca-app-pub-3940256099942544~3347511713
  static const String admobAppIdForReference =
      'ca-app-pub-3940256099942544~3347511713';

  /// Banner shown on the menu screens.
  /// TEST id (Android banner): ca-app-pub-3940256099942544/6300978111
  static const String androidBannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';

  /// Interstitial shown between runs (capped, see below).
  /// TEST id (Android interstitial): ca-app-pub-3940256099942544/1033173712
  static const String androidInterstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712';

  // iOS test ids, in case an iOS build is ever added.
  static const String iosBannerAdUnitId =
      'ca-app-pub-3940256099942544/2934735716';
  static const String iosInterstitialAdUnitId =
      'ca-app-pub-3940256099942544/4411468910';

  // ------------------------------------------------- Interstitial capping --

  /// Show at most one interstitial every N finished runs.
  static const int interstitialEveryNRuns = 3;

  /// And never more often than this.
  static const Duration interstitialMinInterval = Duration(seconds: 90);

  /// No interstitial during a player's first runs of a session.
  static const int interstitialGraceRuns = 2;

  // ------------------------------------------------------ In-app purchase --

  /// Non-consumable product that removes all ads. Must match the product id
  /// created in Google Play Console -> Monetize -> Products -> In-app products.
  static const String removeAdsProductId = 'remove_ads';
}
