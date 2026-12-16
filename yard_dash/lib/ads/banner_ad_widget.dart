import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import 'ads_controller.dart';

/// A banner ad for the menu screens. Renders nothing when ads are removed
/// or the platform does not support ads.
class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key, this.adSize = AdSize.banner});

  final AdSize adSize;

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ads = context.read<AdsController?>();
    if (_bannerAd == null && ads != null && ads.showAds) {
      _loadAd();
    }
  }

  void _loadAd() {
    final ad = BannerAd(
      size: widget.adSize,
      adUnitId: AdsController.bannerAdUnitId,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() => _bannerAd = ad as BannerAd);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('BannerAd failed to load: $error');
          ad.dispose();
        },
      ),
    );
    ad.load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ads = context.watch<AdsController?>();
    if (ads == null) return const SizedBox.shrink();
    return ValueListenableBuilder<bool>(
      valueListenable: ads.adsRemoved,
      builder: (context, removed, _) {
        if (removed || _bannerAd == null) return const SizedBox.shrink();
        return SizedBox(
          width: widget.adSize.width.toDouble(),
          height: widget.adSize.height.toDouble(),
          child: AdWidget(ad: _bannerAd!),
        );
      },
    );
  }
}
