import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class InterstitialAdManager {
  static String get adUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/1033173712'; // Android test
    } else {
      return 'ca-app-pub-3940256099942544/4411468910'; // iOS test
    }
  }

  InterstitialAd? _interstitialAd;
  bool _isAdLoaded = false;

  DateTime? _lastShowTime;
  static const int _cooldownSeconds = 60;

  bool _justDismissed = false;
  bool get justDismissed => _justDismissed;
  void clearDismissedFlag() => _justDismissed = false;


  // load ad

  void loadAd() {
    InterstitialAd.load(
      adUnitId: adUnitId,
      request: AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          debugPrint(" Interstial ad loaded");
          _interstitialAd = ad;
          _isAdLoaded = true;
        },
        onAdFailedToLoad: (error) {
          debugPrint('❌ Interstitial ad failed: $error');
          _isAdLoaded = false;
        },
      ),
    );
  }

  // Check cooldown

  bool _isCooldownOver() {
    if (_lastShowTime == null) return true;
    final diff = DateTime.now().difference(_lastShowTime!);
    return diff.inSeconds >= _cooldownSeconds;
  }

  // show add
  // Returns true if ad was shown, false if skipped

  bool showAdIfAvailable({VoidCallback? onAdClosed}) {

    if (!_isAdLoaded || _interstitialAd == null) {
      debugPrint('⚠️ Interstitial not ready — loading');
      loadAd();
      onAdClosed?.call();
      return false;
    }

    if (!_isCooldownOver()) {
      debugPrint('⚠️ Cooldown active — skipping ad');
      onAdClosed?.call();
      return false;
    }

    _interstitialAd!.fullScreenContentCallback =
        FullScreenContentCallback(
          onAdShowedFullScreenContent: (ad) {
            debugPrint('✅ Interstitial shown');
            _lastShowTime = DateTime.now();
          },
          onAdDismissedFullScreenContent: (ad) {
            debugPrint('✅ Interstitial dismissed — loading next');
            _justDismissed = true;
            _isAdLoaded = false;
            ad.dispose();
            loadAd();
            onAdClosed?.call();
          },
          onAdFailedToShowFullScreenContent: (ad, error) {
            debugPrint('❌ Failed to show: $error');
            _justDismissed = true;
            _isAdLoaded = false;
            ad.dispose();
            loadAd();
            onAdClosed?.call();
          },
        );

    _interstitialAd!.show();
    _isAdLoaded = false;

    return true;
  }
  void dispose() {
    _interstitialAd?.dispose();
  }
}

// ── Singleton so you can access from anywhere ─────────────────────
final interstitialAdManager = InterstitialAdManager();
