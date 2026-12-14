// ─────────────────────────────────────────────────────────────────────────────
// ad_manager.dart
//
// Central ad coordinator.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../modules/home/widget/adopenmanager.dart';
import '../../modules/home/widget/interstialappmanager.dart';

class AdManager {
  static final AdManager instance = AdManager._();
  AdManager._();

  // ── Initialisation ─────────────────────────────────────────────────────────

  /// Initializes the Google Mobile Ads SDK and preloads ads.
  Future<void> initialize() async {
    await MobileAds.instance.initialize();
    loadAppOpenAd();
    loadInterstitialAd();
  }

  // ── App Open Ad ────────────────────────────────────────────────────────────

  /// Loads the App Open Ad.
  void loadAppOpenAd() {
    appOpenAdManager.loadAd();
  }

  /// Shows the App Open Ad if available.
  void showAppOpenAd({VoidCallback? onAdClosed}) {
    appOpenAdManager.showAdIfAvailable(onAdClosed: onAdClosed);
  }

  // ── Interstitial Ad ────────────────────────────────────────────────────────

  /// Loads the Interstitial Ad.
  void loadInterstitialAd() {
    interstitialAdManager.loadAd();
  }

  /// Shows the Interstitial Ad if available. Returns true if shown.
  bool showInterstitialAd({VoidCallback? onAdClosed}) {
    return interstitialAdManager.showAdIfAvailable(onAdClosed: onAdClosed);
  }

  /// Suppresses next resume-trigger for the App Open Ad (e.g. when launching
  /// an external browser or camera).
  void suppressNextAppOpenAd() {
    appOpenAdManager.suppressNextResumeShow();
  }
}
