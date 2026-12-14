import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AppOpenAdManager {
  // ─── Ad Unit IDs ───────────────────────────────────────────────
  // TEST IDs (use during development)
  static String get adUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/9257395921'; // Android test
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/5575463023'; // iOS test
    }
    return 'ca-app-pub-3940256099942544/9257395921';
  }

  AppOpenAd? _appOpenAd;
  bool _isAdAvailable = false;
  bool _isShowingAd = false;
  bool _skipNextResumeShow = false;

  // Ad expires after 4 hours — track load time
  DateTime? _adLoadTime;
  static const int _adExpiryHours = 4;

  bool get isAdAvailable => _isAdAvailable;

  /// Skips the next app-resume app-open ad once.
  void suppressNextResumeShow() {
    _skipNextResumeShow = true;
  }

  /// Returns `true` when a one-time resume ad should be skipped.
  bool consumeResumeSuppression() {
    if (!_skipNextResumeShow) return false;
    _skipNextResumeShow = false;
    return true;
  }

  // ─── Load Ad ────────────────────────────────────────────────────
  void loadAd() {
    AppOpenAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
          onAdLoaded: (ad) {
          debugPrint('✅ App Open Ad loaded');
            _appOpenAd = ad;
          _isAdAvailable = true;
          _adLoadTime = DateTime.now();
        },
        onAdFailedToLoad: (error) {
          debugPrint('❌ App Open Ad failed to load: $error');
          _isAdAvailable = false;
        },
      ),
    );
  }

  // ─── Check if ad has expired (> 4 hours old) ───────────────────
  bool _isAdExpired() {
    if (_adLoadTime == null) return true;
    final now = DateTime.now();
    final difference = now.difference(_adLoadTime!);
    return difference.inHours >= _adExpiryHours;
  }

  // ─── Show Ad ────────────────────────────────────────────────────
  void showAdIfAvailable({VoidCallback? onAdClosed}) {

    // Don't show if already showing
    if (_isShowingAd) {
      debugPrint('⚠️ Ad is already being shown');
      onAdClosed?.call();
      return;
    }

    // Don't show if not loaded
    if (!_isAdAvailable || _appOpenAd == null) {
      debugPrint('⚠️ Ad not ready — loading new one');
      loadAd();
      onAdClosed?.call();
      return;
    }

    // Don't show if expired
    if (_isAdExpired()) {
      debugPrint('⚠️ Ad expired — loading fresh ad');
      _appOpenAd!.dispose();
      _isAdAvailable = false;
      loadAd();
      onAdClosed?.call();
      return;
    }

    // Set up callbacks before showing
    _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        _isShowingAd = true;
        debugPrint('✅ App Open Ad shown');
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('❌ Ad failed to show: $error');
        _isShowingAd = false;
        _isAdAvailable = false;
        ad.dispose();
        loadAd(); // Load next ad
        onAdClosed?.call();
      },
      onAdDismissedFullScreenContent: (ad) {
        debugPrint('✅ Ad dismissed — loading next ad');
        _isShowingAd = false;
        _isAdAvailable = false;
        ad.dispose();
        loadAd(); // Preload next ad immediately
        onAdClosed?.call();
      },
    );

    _appOpenAd!.show();
  }

  // ─── Dispose ────────────────────────────────────────────────────
  void dispose() {
    _appOpenAd?.dispose();
  }
}

// ── Singleton so you can access from anywhere ─────────────────────
final appOpenAdManager = AppOpenAdManager();
