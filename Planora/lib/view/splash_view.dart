import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:smart_assistent/view/onboarding_view.dart';
import 'home_view.dart';
import 'package:smart_assistent/services/ad_service.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  AppOpenAd? _appOpenAd;
  bool _isShowingAd = false;
  bool _isTransitioned = false;

  String get adUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/9257395921';
    } else {
      return 'ca-app-pub-3940256099942544/5662855259';
    }
  }

  @override
  void initState() {
    super.initState();

    final settingsBox = Hive.box('settings');
    final bool onboardingCompleted = settingsBox.get(
      'onboarding_completed',
      defaultValue: false,
    );

    if (!onboardingCompleted) {
      // First time open (onboarding not completed) - skip ad load and transition directly
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          _navigateToNextScreen();
        }
      });
    } else {
      // Return open - load and show app open ad
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) {
          _loadAppOpenAd();
        }
      });

      // Safety timeout of 15 seconds (if ad doesn't load/show, go to next screen)
      Future.delayed(const Duration(seconds: 15), () {
        if (mounted) {
          _navigateToNextScreen();
        }
      });
    }
  }

  void _loadAppOpenAd() {
    AppOpenAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          debugPrint("ad loaded");
          _appOpenAd = ad;
          _showAppOpenAd();
        },
        onAdFailedToLoad: (error) {
          debugPrint("ad load failed $error");
          _appOpenAd = null;
          _navigateToNextScreen();
        },
      ),
    );
  }

  void _showAppOpenAd() {
    if (_appOpenAd == null || _isShowingAd || _isTransitioned) {
      _navigateToNextScreen();
      return;
    }

    _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        debugPrint("---------------ad showed---------------");
        _isShowingAd = true;
        AdService.instance.lastAdShownTime = DateTime.now();
      },
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _isShowingAd = false;
        _appOpenAd = null;
        _navigateToNextScreen();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint("---------------show failed---------------");
        ad.dispose();
        _isShowingAd = false;
        _appOpenAd = null;
        _navigateToNextScreen();
      },
    );

    // Tiny delay to ensure window token visibility on cold start
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_appOpenAd != null && !_isTransitioned && mounted) {
        debugPrint("-------------------calling show------------------");
        _appOpenAd!.show();
      } else {
        _navigateToNextScreen();
      }
    });
  }

  void _navigateToNextScreen() {
    if (_isTransitioned) return;
    _isTransitioned = true;

    // Enable resume ads since we are leaving splash screen
    AdService.instance.canShowResumeAd = true;

    final settingsBox = Hive.box('settings');
    final bool onboardingCompleted = settingsBox.get(
      'onboarding_completed',
      defaultValue: false,
    );

    if (onboardingCompleted) {
      Get.offAll(() => HomeView(), transition: Transition.fadeIn);
    } else {
      Get.offAll(() => OnboardingView(), transition: Transition.fadeIn);
    }
  }

  @override
  Widget build(BuildContext context) {
    precacheImage(const AssetImage("assets/splash/s1.png"), context);

    return Scaffold(
      body: SizedBox.expand(
        child: Image.asset("assets/splash/s1.png", fit: BoxFit.cover),
      ),
    );
  }
}
