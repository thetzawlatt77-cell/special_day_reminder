import 'dart:io';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  static bool _isInitialized = false;

  // Ad Unit IDs
  static const String _androidBannerAdUnitId = 'ca-app-pub-7326763160413413/3265999888';
  static const String _iosBannerAdUnitId = 'ca-app-pub-7326763160413413/9632097689';
  static const String _androidRewardedAdUnitId = 'ca-app-pub-7326763160413413/9473133828';
  static const String _iosRewardedAdUnitId = 'ca-app-pub-7326763160413413/9473133828'; // Same for both platforms
  static const String _testBannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111';
  static const String _testRewardedAdUnitId = 'ca-app-pub-3940256099942544/5224354917';

  /// Initialize Google Mobile Ads SDK
  static Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await MobileAds.instance.initialize();
      _isInitialized = true;
      print('Google Mobile Ads SDK initialized successfully');
    } catch (e) {
      print('Failed to initialize Google Mobile Ads SDK: $e');
    }
  }

  /// Get the banner ad unit ID based on platform
  static String getBannerAdUnitId() {
    if (Platform.isAndroid) {
      return _androidBannerAdUnitId;
    } else if (Platform.isIOS) {
      return _iosBannerAdUnitId;
    } else {
      // Fallback to Android for other platforms
      return _androidBannerAdUnitId;
    }
  }

  /// Get test banner ad unit ID for development
  static String getTestBannerAdUnitId() {
    return _testBannerAdUnitId;
  }

  /// Get platform-specific ad unit ID
  static String getPlatformBannerAdUnitId() {
    return getBannerAdUnitId();
  }

  /// Get the rewarded ad unit ID based on platform
  static String getRewardedAdUnitId() {
    if (Platform.isAndroid) {
      return _androidRewardedAdUnitId;
    } else if (Platform.isIOS) {
      return _iosRewardedAdUnitId;
    } else {
      // Fallback to Android for other platforms
      return _androidRewardedAdUnitId;
    }
  }

  /// Get test rewarded ad unit ID for development
  static String getTestRewardedAdUnitId() {
    return _testRewardedAdUnitId;
  }

  /// Check if ads are initialized
  static bool get isInitialized => _isInitialized;

  /// Get current platform
  static String get currentPlatform {
    if (Platform.isAndroid) return 'Android';
    if (Platform.isIOS) return 'iOS';
    return 'Unknown';
  }

  /// Request configuration for testing
  static Future<void> requestConfiguration() async {
    try {
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(
          testDeviceIds: [
            // Add your test device IDs here if needed
            // 'YOUR_TEST_DEVICE_ID',
          ],
        ),
      );
    } catch (e) {
      print('Failed to update request configuration: $e');
    }
  }
}
