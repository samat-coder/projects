import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:smart_assistent/services/iap_service.dart';

class AdService extends WidgetsBindingObserver {
  AppOpenAd? _appOpenAd;
  bool _isShowingAd = false;
  DateTime? _appOpenAdLoadTime;
  
  // Enable resume ads only after splash screen is completed
  bool canShowResumeAd = false;

  // Track the last time an ad was shown to prevent double ads (cooldown)
  // Initialized to now to block ads immediately on startup
  DateTime? lastAdShownTime = DateTime.now();

  // Track if the app was actually sent to background first
  bool _wasAppBackgrounded = false;

  // Singleton instance
  static final AdService instance = AdService._internal();

  AdService._internal();

  String get appOpenAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/9257395921';
    } else {
      return 'ca-app-pub-3940256099942544/5662855259';
    }
  }

  void init() {
    WidgetsBinding.instance.addObserver(this);
    loadAppOpenAd();
  }

  void loadAppOpenAd() {
    if (IapService.instance.isPremium.value) {
      debugPrint("Skipping AppOpenAd load: user is premium.");
      return;
    }
    AppOpenAd.load(
      adUnitId: appOpenAdUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpenAd = ad;
          _appOpenAdLoadTime = DateTime.now();
          debugPrint("AppOpenAd loaded successfully.");
        },
        onAdFailedToLoad: (error) {
          debugPrint("AppOpenAd failed to load: $error");
          _appOpenAd = null;
        },
      ),
    );
  }

  bool get _isAdAvailable {
    if (_appOpenAd == null || _appOpenAdLoadTime == null) return false;
    // App open ads are valid for up to 4 hours per Google Ads guidelines
    return DateTime.now().difference(_appOpenAdLoadTime!).inHours < 4;
  }

  void showAppOpenAdIfAvailable() {
    if (IapService.instance.isPremium.value) {
      debugPrint("Skipping AppOpenAd: user is premium.");
      return;
    }
    if (!canShowResumeAd) {
      debugPrint("Skipping AppOpenAd: resume ads are temporarily disabled (Splash Screen active).");
      return;
    }

    // Cooldown check: Do not show ad if another ad was shown within the last 45 seconds
    if (lastAdShownTime != null &&
        DateTime.now().difference(lastAdShownTime!).inSeconds < 45) {
      debugPrint("Skipping AppOpenAd: Cooldown active (ad shown recently or app just booted).");
      return;
    }

    if (_isShowingAd) {
      debugPrint("AppOpenAd is already showing.");
      return;
    }

    if (!_isAdAvailable) {
      debugPrint("AppOpenAd is not available or expired. Loading a new one.");
      loadAppOpenAd();
      return;
    }

    // Skip if onboarding is not completed yet
    final settingsBox = Hive.box('settings');
    final bool onboardingCompleted = settingsBox.get(
      'onboarding_completed',
      defaultValue: false,
    );
    if (!onboardingCompleted) {
      debugPrint("Skipping AppOpenAd: onboarding is not completed.");
      return;
    }

    _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        _isShowingAd = true;
        lastAdShownTime = DateTime.now(); // Record the display time
        debugPrint("AppOpenAd showed full screen content.");
      },
      onAdDismissedFullScreenContent: (ad) {
        _isShowingAd = false;
        ad.dispose();
        _appOpenAd = null;
        loadAppOpenAd(); // Preload next one
        debugPrint("AppOpenAd dismissed.");
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        _isShowingAd = false;
        ad.dispose();
        _appOpenAd = null;
        loadAppOpenAd();
        debugPrint("AppOpenAd failed to show: $error");
      },
    );

    _appOpenAd!.show();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _wasAppBackgrounded = true;
      debugPrint("App went to background (paused).");
    } else if (state == AppLifecycleState.resumed) {
      debugPrint("App resumed. wasAppBackgrounded: $_wasAppBackgrounded");
      if (_wasAppBackgrounded) {
        _wasAppBackgrounded = false; // Reset flag
        showAppOpenAdIfAvailable();
      }
    }
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
  }
}
