import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:hive/hive.dart';

class IapService {
  static final IapService instance = IapService._internal();
  IapService._internal();

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  final RxBool isPremium = false.obs;
  final RxList<ProductDetails> availableProducts = <ProductDetails>[].obs;
  final RxBool isLoading = false.obs;

  static const String weeklyId = 'com.hr28elor.weekly';
  static const String yearlyId = 'com.hr28elor.yearly';
  static const Set<String> _productIds = {weeklyId, yearlyId};

  Future<void> init() async {
    // Persist premium status in Hive settings box
    final settingsBox = await Hive.openBox('settings');
    isPremium.value = settingsBox.get('is_premium', defaultValue: false);

    if (Platform.environment.containsKey('FLUTTER_TEST')) return;

    // Listen to purchases stream
    final Stream<List<PurchaseDetails>> purchaseUpdated = _iap.purchaseStream;
    _subscription = purchaseUpdated.listen(
      _listenToPurchaseUpdated,
      onDone: () => _subscription?.cancel(),
      onError: (error) => debugPrint("IAP Stream Error: $error"),
    );

    // Fetch product details
    await fetchProducts();
  }

  Future<void> fetchProducts() async {
    try {
      isLoading.value = true;
      final bool isAvailable = await _iap.isAvailable();
      if (!isAvailable) {
        debugPrint("Store is not available");
        availableProducts.clear();
        return;
      }

      final ProductDetailsResponse response =
          await _iap.queryProductDetails(_productIds);

      if (response.error != null) {
        debugPrint("Product query error: ${response.error}");
      }

      // Products listed in the app but not returned by the store are almost
      // always a configuration issue, not a code one — surface them clearly.
      if (response.notFoundIDs.isNotEmpty) {
        debugPrint(
          "IAP products NOT FOUND in store: ${response.notFoundIDs}. "
          "Verify each product ID is created AND active in the console, the "
          "applicationId matches, and the app is installed from a Play "
          "(internal testing) / TestFlight track with a licensed tester.",
        );
      }

      availableProducts.assignAll(response.productDetails);
      debugPrint("Loaded ${availableProducts.length} products from Store.");
    } catch (e) {
      debugPrint("Failed to fetch product details: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> buyProduct(ProductDetails productDetails) async {
    // Only a ProductDetails that came back from queryProductDetails can be
    // purchased. The paywall builds placeholder cards when nothing loaded from
    // the store, so resolve the real fetched product by id and refuse to send
    // a synthetic one (that triggers the "details not available" NOT_FOUND
    // PlatformException).
    ProductDetails? realProduct;
    for (final p in availableProducts) {
      if (p.id == productDetails.id) {
        realProduct = p;
        break;
      }
    }

    if (realProduct == null) {
      // Android has no local billing simulator, so in DEBUG builds (no store
      // products loaded) run a simulated purchase to exercise the full unlock
      // flow — pending -> purchased -> premium on -> paywall closes. This code
      // path is compiled out of release builds, where real billing is used.
      if (kDebugMode) {
        debugPrint(
          "[MOCK] No store product for ${productDetails.id} — simulating "
          "purchase flow (debug only).",
        );
        await _simulatePurchase();
        return;
      }

      debugPrint(
        "Cannot buy ${productDetails.id}: not loaded from store. "
        "Products available: ${availableProducts.map((p) => p.id).toList()}",
      );
      Get.snackbar(
        'Store Unavailable',
        'Subscription details could not be loaded from the store yet. '
            'Please check your connection and try again in a moment.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;
    final PurchaseParam purchaseParam = PurchaseParam(
      productDetails: realProduct,
    );

    try {
      // In direct play store, both weekly and yearly are subscriptions
      await _iap.buyNonConsumable(purchaseParam: purchaseParam);
    } catch (e) {
      debugPrint("Purchase request failed: $e");
      isLoading.value = false;
    }
  }

  // DEBUG-ONLY: reproduce the exact success handling the real purchase stream
  // would run (see _listenToPurchaseUpdated) without touching Google Play.
  Future<void> _simulatePurchase() async {
    isLoading.value = true;
    // Mimic the store's pending -> purchased latency.
    await Future.delayed(const Duration(milliseconds: 800));

    isPremium.value = true;
    final settingsBox = Hive.box('settings');
    await settingsBox.put('is_premium', true);
    isLoading.value = false;
    debugPrint("[MOCK] Premium unlocked via simulated purchase.");

    // Close the paywall and confirm, same as the live flow.
    if (Get.isDialogOpen ?? false) Get.back();
    if (Get.isOverlaysOpen) Get.back();

    Get.snackbar(
      'Welcome to Premium!',
      'Thank you for supporting Planora! Your premium features are now unlocked.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFF6366F1),
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
    );
  }

  Future<void> restorePurchases() async {
    isLoading.value = true;
    try {
      await _iap.restorePurchases();
    } catch (e) {
      debugPrint("Restore purchases request failed: $e");
      isLoading.value = false;
    }
  }

  void _listenToPurchaseUpdated(List<PurchaseDetails> purchaseDetailsList) async {
    for (final purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        isLoading.value = true;
      } else {
        if (purchaseDetails.status == PurchaseStatus.error) {
          debugPrint("Purchase error: ${purchaseDetails.error}");
          isLoading.value = false;
        } else if (purchaseDetails.status == PurchaseStatus.purchased ||
            purchaseDetails.status == PurchaseStatus.restored) {
          
          // Complete transaction natively
          if (purchaseDetails.pendingCompletePurchase) {
            await _iap.completePurchase(purchaseDetails);
          }

          // Mark user as premium and persist state in Hive
          isPremium.value = true;
          final settingsBox = Hive.box('settings');
          await settingsBox.put('is_premium', true);
          
          debugPrint("Premium unlocked successfully via direct purchase/restore.");
          isLoading.value = false;

          // Close paywall view if open and show success snackbar
          if (Get.isDialogOpen ?? false) Get.back();
          if (Get.isOverlaysOpen) Get.back();
          
          Get.snackbar(
            'Welcome to Premium!',
            'Thank you for supporting Planora! Your premium features are now unlocked.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: const Color(0xFF6366F1),
            colorText: Colors.white,
            duration: const Duration(seconds: 4),
          );
        } else if (purchaseDetails.status == PurchaseStatus.canceled) {
          isLoading.value = false;
        }
      }
    }
  }

  void dispose() {
    _subscription?.cancel();
  }

  // Debug Helper to simulate premium purchase during development/tests
  void toggleMockPremium(bool value) async {
    isPremium.value = value;
    final settingsBox = Hive.box('settings');
    await settingsBox.put('is_premium', value);
    debugPrint("Mock Premium Status set to: $value");
  }
}
