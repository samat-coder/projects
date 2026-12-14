import 'package:get_storage/get_storage.dart';

/// Persists ad-trigger counters so each feature can show an interstitial
/// on every third qualifying action.
class AdFrequencyService {
  AdFrequencyService._();

  static final AdFrequencyService instance = AdFrequencyService._();

  final GetStorage _box = GetStorage();

  /// Increments the stored counter and returns the updated value.
  int increment(String key) {
    final int nextValue = (_box.read<int>(key) ?? 0) + 1;
    _box.write(key, nextValue);
    return nextValue;
  }

  /// Returns `true` when the updated count hits the requested interval.
  bool shouldShowOnInterval(
    String key, {
    int interval = 3,
  }) {
    return increment(key) % interval == 0;
  }
}
