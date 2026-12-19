import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:logging/logging.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ads/ads_controller.dart';
import '../config.dart';

enum PurchaseStatusUi { idle, pending, error }

/// Handles the single non-consumable "remove ads" product.
///
/// The purchase is remembered locally (shared_preferences) and re-checked
/// with Google Play through "restore purchases".
class PurchaseController extends ChangeNotifier {
  PurchaseController({InAppPurchase? iap}) : _iapOverride = iap;

  static final _log = Logger('PurchaseController');
  static const _prefsKey = 'adsRemoved';

  final InAppPurchase? _iapOverride;
  InAppPurchase get _iap => _iapOverride ?? InAppPurchase.instance;

  /// Listened to by [AdsController] and the banner widget.
  final ValueNotifier<bool> adsRemoved = ValueNotifier(false);

  StreamSubscription<List<PurchaseDetails>>? _subscription;
  ProductDetails? _product;
  bool _storeAvailable = false;
  PurchaseStatusUi status = PurchaseStatusUi.idle;
  String? lastError;

  ProductDetails? get product => _product;
  bool get storeAvailable => _storeAvailable;

  /// Price string from Google Play, e.g. "US$1.99", or null if not loaded.
  String? get price => _product?.price;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    adsRemoved.value = prefs.getBool(_prefsKey) ?? false;
    notifyListeners();

    if (!AdsController.platformSupported) return;

    _subscription = _iap.purchaseStream.listen(
      _onPurchaseUpdates,
      onError: (Object e) {
        _log.warning('Purchase stream error: $e');
      },
    );

    _storeAvailable = await _iap.isAvailable();
    if (!_storeAvailable) {
      notifyListeners();
      return;
    }
    final response = await _iap.queryProductDetails({
      AppConfig.removeAdsProductId,
    });
    if (response.productDetails.isNotEmpty) {
      _product = response.productDetails.first;
    } else {
      _log.info(
        'Product ${AppConfig.removeAdsProductId} not found: '
        '${response.notFoundIDs}',
      );
    }
    notifyListeners();
  }

  Future<void> buyRemoveAds() async {
    if (adsRemoved.value) return;
    final product = _product;
    if (!_storeAvailable || product == null) {
      lastError = 'Store not available right now. Try again later.';
      status = PurchaseStatusUi.error;
      notifyListeners();
      return;
    }
    status = PurchaseStatusUi.pending;
    lastError = null;
    notifyListeners();
    try {
      await _iap.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: product),
      );
    } catch (e) {
      status = PurchaseStatusUi.error;
      lastError = 'Could not start the purchase.';
      notifyListeners();
    }
  }

  Future<void> restorePurchases() async {
    if (!_storeAvailable) return;
    await _iap.restorePurchases();
  }

  Future<void> _onPurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.productID != AppConfig.removeAdsProductId) {
        if (purchase.pendingCompletePurchase) {
          await _iap.completePurchase(purchase);
        }
        continue;
      }
      switch (purchase.status) {
        case PurchaseStatus.pending:
          status = PurchaseStatusUi.pending;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          // NOTE: for a production game with real revenue, verify the
          // purchase token on a server before granting. For a single
          // "remove ads" unlock, local granting is a common trade-off.
          await _grant();
          status = PurchaseStatusUi.idle;
        case PurchaseStatus.error:
          status = PurchaseStatusUi.error;
          lastError = purchase.error?.message ?? 'Purchase failed.';
        case PurchaseStatus.canceled:
          status = PurchaseStatusUi.idle;
      }
      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }
    notifyListeners();
  }

  Future<void> _grant() async {
    adsRemoved.value = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefsKey, true);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    adsRemoved.dispose();
    super.dispose();
  }
}
