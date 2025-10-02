import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ConfigService {
  static const String _apiKeyPrefsKey = 'gemini_api_key';
  static const String _remoteConfigKey = 'gemini_api_key';
  
  // Fallback API key (you can remove this once you set up proper storage)
  static const String _fallbackApiKey = 'AIzaSyC-OyHqO_-8p8k018lgdahOe3UnYBiz_sY';
  
  static FirebaseRemoteConfig? _remoteConfig;
  
  /// Initialize the configuration service
  static Future<void> initialize() async {
    try {
      // Initialize Firebase Remote Config
      _remoteConfig = FirebaseRemoteConfig.instance;
      await _remoteConfig!.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: const Duration(hours: 1),
      ));
      
      // Set default values
      await _remoteConfig!.setDefaults({
        _remoteConfigKey: _fallbackApiKey,
      });
      
      // Fetch and activate
      await _remoteConfig!.fetchAndActivate();
    } catch (e) {
      print('⚠️ Firebase Remote Config initialization failed: $e');
      // Continue without Remote Config - will use other methods
    }
  }
  
  /// Get the Gemini API key from the most secure available source
  static Future<String> getGeminiApiKey() async {
    try {
      // Method 1: Try Firebase Remote Config (most secure)
      if (_remoteConfig != null) {
        final remoteKey = _remoteConfig!.getString(_remoteConfigKey);
        if (remoteKey.isNotEmpty && remoteKey != _fallbackApiKey) {
          print('✅ Using API key from Firebase Remote Config');
          return remoteKey;
        }
      }
      
      // Method 2: Try environment variables (.env file)
      try {
        await dotenv.load(fileName: ".env");
        final envKey = dotenv.env['GEMINI_API_KEY'];
        if (envKey != null && envKey.isNotEmpty) {
          print('✅ Using API key from environment variables');
          return envKey;
        }
      } catch (e) {
        print('⚠️ Environment variables not available: $e');
      }
      
      // Method 3: Try SharedPreferences (user can set this in app settings)
      final prefs = await SharedPreferences.getInstance();
      final prefsKey = prefs.getString(_apiKeyPrefsKey);
      if (prefsKey != null && prefsKey.isNotEmpty) {
        print('✅ Using API key from SharedPreferences');
        return prefsKey;
      }
      
      // Method 4: Fallback to hardcoded key (least secure)
      print('⚠️ Using fallback API key - please configure secure storage');
      return _fallbackApiKey;
      
    } catch (e) {
      print('❌ Error getting API key: $e');
      return _fallbackApiKey;
    }
  }
  
  /// Allow user to set their own API key in app settings
  static Future<void> setUserApiKey(String apiKey) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_apiKeyPrefsKey, apiKey);
      print('✅ User API key saved to SharedPreferences');
    } catch (e) {
      print('❌ Error saving user API key: $e');
    }
  }
  
  /// Clear user-set API key
  static Future<void> clearUserApiKey() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_apiKeyPrefsKey);
      print('✅ User API key cleared');
    } catch (e) {
      print('❌ Error clearing user API key: $e');
    }
  }
  
  /// Check if user has set their own API key
  static Future<bool> hasUserApiKey() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.containsKey(_apiKeyPrefsKey);
    } catch (e) {
      return false;
    }
  }
  
  /// Get the current API key source for debugging
  static Future<String> getApiKeySource() async {
    try {
      if (_remoteConfig != null) {
        final remoteKey = _remoteConfig!.getString(_remoteConfigKey);
        if (remoteKey.isNotEmpty && remoteKey != _fallbackApiKey) {
          return 'Firebase Remote Config';
        }
      }
      
      try {
        await dotenv.load(fileName: ".env");
        final envKey = dotenv.env['GEMINI_API_KEY'];
        if (envKey != null && envKey.isNotEmpty) {
          return 'Environment Variables';
        }
      } catch (e) {
        // Ignore
      }
      
      final prefs = await SharedPreferences.getInstance();
      if (prefs.containsKey(_apiKeyPrefsKey)) {
        return 'User Settings';
      }
      
      return 'Fallback (Hardcoded)';
    } catch (e) {
      return 'Error';
    }
  }
}
