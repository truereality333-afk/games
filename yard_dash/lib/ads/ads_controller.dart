import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:logging/logging.dart';

import '../config.dart';

/// Owns the AdMob SDK: initialization, the pre-loaded interstitial and the
/// frequency cap that keeps interstitials from being spammy.
class AdsController {
  AdsController({required this.adsRemoved});

  static final _log = Logger('AdsController');

  /// Becomes `true` once the player buys "remove_ads".
  final ValueListenable<bool> adsRemoved;

  /// Ads are only supported on Android and iOS devices.
  static bool get platformSupported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  static String get bannerAdUnitId => Platform.isIOS
      ? AppConfig.iosBannerAdUnitId
      : AppConfig.androidBannerAdUnitId;

  static String get interstitialAdUnitId => Platform.isIOS
      ? AppConfig.iosInterstitialAdUnitId
      : AppConfig.androidInterstitialAdUnitId;

  bool _initialized = false;
  InterstitialAd? _interstitial;
  bool _loadingInterstitial = false;
  int _runsSinceLastInterstitial = 0;
  int _runsThisSession = 0;
  DateTime? _lastInterstitialShown;

  bool get showAds => platformSupported && !adsRemoved.value;

  Future<void> initialize() async {
    if (!platformSupported || _initialized) return;
    _initialized = true;
    await _gatherConsent();
    await MobileAds.instance.initialize();
    _preloadInterstitial();
  }

  /// Shows Google's User Messaging Platform consent form when it is required
  /// (e.g. EEA/UK). The message itself is configured in the AdMob console
  /// under Privacy & messaging; until then this completes without a form.
  Future<void> _gatherConsent() {
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((formError) {
          if (formError != null) {
            _log.info('Consent form error: ${formError.message}');
          }
          if (!done.isCompleted) done.complete();
        });
      },
      (error) {
        _log.info('Consent info update failed: ${error.message}');
        if (!done.isCompleted) done.complete();
      },
    );
    return done.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () {},
    );
  }

  void _preloadInterstitial() {
    if (!showAds || _interstitial != null || _loadingInterstitial) return;
    _loadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingInterstitial = false;
          _interstitial = ad;
        },
        onAdFailedToLoad: (error) {
          _loadingInterstitial = false;
          _log.info('Interstitial failed to load: $error');
        },
      ),
    );
  }

  /// Call once every time a run ends (game over or level cleared), right
  /// before navigating away from the play screen. Shows an interstitial only
  /// when the frequency cap allows it, then calls [onDone].
  void onRunFinished({required VoidCallback onDone}) {
    _runsThisSession++;
    _runsSinceLastInterstitial++;

    final now = DateTime.now();
    final intervalOk =
        _lastInterstitialShown == null ||
        now.difference(_lastInterstitialShown!) >=
            AppConfig.interstitialMinInterval;
    final eligible =
        showAds &&
        _runsThisSession > AppConfig.interstitialGraceRuns &&
        _runsSinceLastInterstitial >= AppConfig.interstitialEveryNRuns &&
        intervalOk &&
        _interstitial != null;

    if (!eligible) {
      _preloadInterstitial();
      onDone();
      return;
    }

    final ad = _interstitial!;
    _interstitial = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _preloadInterstitial();
        onDone();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _preloadInterstitial();
        onDone();
      },
    );
    _runsSinceLastInterstitial = 0;
    _lastInterstitialShown = now;
    unawaited(ad.show());
  }

  void dispose() {
    _interstitial?.dispose();
  }
}
