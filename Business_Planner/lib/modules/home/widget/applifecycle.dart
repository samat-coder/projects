import 'package:flutter/material.dart';
import '../../../data/service/ad_manager.dart';

/// Watches app lifecycle — shows App Open Ad when app comes to foreground
class AppLifecycleObserver with WidgetsBindingObserver {

  // Register observer
  void init() {
    WidgetsBinding.instance.addObserver(this);
  }

  // Unregister observer
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    debugPrint('📱 App lifecycle state: $state');

    // App came back to foreground from background
    if (state == AppLifecycleState.resumed) {
      debugPrint('📱 App resumed — attempting to show ad');
      AdManager.instance.showAppOpenAd();
    }
  }
}