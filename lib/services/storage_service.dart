import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/special_day.dart';
import '../models/person.dart';

class StorageService {
  static const String _specialDaysKey = 'special_days';
  static const String _personsKey = 'persons';
  static const String _wishUsageKey = 'wish_usage';
  static const String _rewardedAdBonusKey = 'rewarded_ad_bonus';
  static const String _adCooldownKey = 'ad_cooldown';
  static const int _maxWishesPerDay = 5;
  static const int _maxRewardedAdsPerDay = 5;
  static const int _bonusWishesPerAd = 1;
  static const int _adCooldownMinutes = 2; // 2 minutes between ad views
  static const int _maxAdsPerHour = 3; // Max 3 ads per hour

  // Get SharedPreferences instance
  static Future<SharedPreferences> get _prefs async {
    return await SharedPreferences.getInstance();
  }

  // Special Days CRUD operations
  static Future<List<SpecialDay>> getSpecialDays() async {
    final prefs = await _prefs;
    final String? specialDaysString = prefs.getString(_specialDaysKey);
    
    if (specialDaysString == null) {
      return [];
    }
    
    final List<dynamic> specialDaysList = json.decode(specialDaysString);
    return specialDaysList
        .map((day) => SpecialDay.fromMap(day))
        .toList();
  }

  static Future<void> saveSpecialDay(SpecialDay specialDay) async {
    final prefs = await _prefs;
    final List<SpecialDay> specialDays = await getSpecialDays();
    
    // Check if day already exists (update) or add new
    final existingIndex = specialDays.indexWhere((day) => day.id == specialDay.id);
    
    if (existingIndex >= 0) {
      specialDays[existingIndex] = specialDay;
    } else {
      specialDays.add(specialDay);
    }
    
    final String specialDaysString = json.encode(
      specialDays.map((day) => day.toMap()).toList(),
    );
    
    await prefs.setString(_specialDaysKey, specialDaysString);
  }

  static Future<void> deleteSpecialDay(String id) async {
    final prefs = await _prefs;
    final List<SpecialDay> specialDays = await getSpecialDays();
    
    specialDays.removeWhere((day) => day.id == id);
    
    final String specialDaysString = json.encode(
      specialDays.map((day) => day.toMap()).toList(),
    );
    
    await prefs.setString(_specialDaysKey, specialDaysString);
  }

  // Persons CRUD operations
  static Future<List<Person>> getPersons() async {
    final prefs = await _prefs;
    final String? personsString = prefs.getString(_personsKey);
    
    if (personsString == null) {
      return [];
    }
    
    final List<dynamic> personsList = json.decode(personsString);
    return personsList
        .map((person) => Person.fromMap(person))
        .toList();
  }

  static Future<void> savePerson(Person person) async {
    final prefs = await _prefs;
    final List<Person> persons = await getPersons();
    
    // Check if person already exists (update) or add new
    final existingIndex = persons.indexWhere((p) => p.id == person.id);
    
    if (existingIndex >= 0) {
      persons[existingIndex] = person;
    } else {
      persons.add(person);
    }
    
    final String personsString = json.encode(
      persons.map((person) => person.toMap()).toList(),
    );
    
    await prefs.setString(_personsKey, personsString);
  }

  static Future<void> deletePerson(String id) async {
    final prefs = await _prefs;
    final List<Person> persons = await getPersons();
    
    persons.removeWhere((person) => person.id == id);
    
    final String personsString = json.encode(
      persons.map((person) => person.toMap()).toList(),
    );
    
    await prefs.setString(_personsKey, personsString);
  }

  // Clear all data
  static Future<void> clearAllData() async {
    final prefs = await _prefs;
    await prefs.remove(_specialDaysKey);
    await prefs.remove(_personsKey);
    await prefs.remove(_wishUsageKey);
    await prefs.remove(_rewardedAdBonusKey);
  }

  // Wish usage tracking methods
  static Future<Map<String, Map<String, int>>> getWishUsage() async {
    final prefs = await _prefs;
    final String? usageString = prefs.getString(_wishUsageKey);
    
    if (usageString == null) {
      return {};
    }
    
    final Map<String, dynamic> usageMap = json.decode(usageString);
    return usageMap.map((key, value) => MapEntry(key, Map<String, int>.from(value)));
  }

  static Future<void> recordWishGeneration(String specialDayId) async {
    final prefs = await _prefs;
    final Map<String, Map<String, int>> usage = await getWishUsage();
    final String today = DateTime.now().toIso8601String().split('T')[0]; // YYYY-MM-DD format
    
    if (!usage.containsKey(specialDayId)) {
      usage[specialDayId] = {};
    }
    
    if (!usage[specialDayId]!.containsKey(today)) {
      usage[specialDayId]![today] = 0;
    }
    
    usage[specialDayId]![today] = usage[specialDayId]![today]! + 1;
    
    final String usageString = json.encode(usage);
    await prefs.setString(_wishUsageKey, usageString);
  }

  static Future<int> getRemainingWishes(String specialDayId) async {
    final Map<String, Map<String, int>> usage = await getWishUsage();
    final String today = DateTime.now().toIso8601String().split('T')[0];
    
    final int usedToday = usage[specialDayId]?[today] ?? 0;
    return _maxWishesPerDay - usedToday;
  }

  static Future<bool> canGenerateWish(String specialDayId) async {
    final int remaining = await getRemainingWishes(specialDayId);
    return remaining > 0;
  }

  static Future<void> clearOldUsageData() async {
    final Map<String, Map<String, int>> usage = await getWishUsage();
    final String today = DateTime.now().toIso8601String().split('T')[0];
    final DateTime todayDate = DateTime.parse(today);
    
    // Remove usage data older than 7 days
    final Map<String, Map<String, int>> cleanedUsage = {};
    
    for (final entry in usage.entries) {
      final Map<String, int> dayUsage = {};
      for (final dayEntry in entry.value.entries) {
        final DateTime dayDate = DateTime.parse(dayEntry.key);
        if (todayDate.difference(dayDate).inDays <= 7) {
          dayUsage[dayEntry.key] = dayEntry.value;
        }
      }
      if (dayUsage.isNotEmpty) {
        cleanedUsage[entry.key] = dayUsage;
      }
    }
    
    final prefs = await _prefs;
    final String usageString = json.encode(cleanedUsage);
    await prefs.setString(_wishUsageKey, usageString);
  }

  // Rewarded Ad Bonus methods
  static Future<Map<String, int>> getRewardedAdBonusData() async {
    final prefs = await _prefs;
    final String? bonusString = prefs.getString(_rewardedAdBonusKey);
    
    if (bonusString == null) {
      return {};
    }
    
    final Map<String, dynamic> bonusMap = json.decode(bonusString);
    return bonusMap.map((key, value) => MapEntry(key, value as int));
  }

  static Future<void> recordRewardedAdWatched() async {
    final prefs = await _prefs;
    final Map<String, int> bonusData = await getRewardedAdBonusData();
    final String today = DateTime.now().toIso8601String().split('T')[0];
    
    bonusData[today] = (bonusData[today] ?? 0) + 1;
    
    final String bonusString = json.encode(bonusData);
    await prefs.setString(_rewardedAdBonusKey, bonusString);
  }

  static Future<int> getRewardedAdWatchesToday() async {
    final Map<String, int> bonusData = await getRewardedAdBonusData();
    final String today = DateTime.now().toIso8601String().split('T')[0];
    return bonusData[today] ?? 0;
  }

  static Future<int> getRemainingRewardedAds() async {
    final int watchedToday = await getRewardedAdWatchesToday();
    return _maxRewardedAdsPerDay - watchedToday;
  }

  static Future<bool> canWatchRewardedAd() async {
    final int remaining = await getRemainingRewardedAds();
    return remaining > 0;
  }

  static Future<int> getBonusWishesForToday() async {
    final int watchedToday = await getRewardedAdWatchesToday();
    return watchedToday * _bonusWishesPerAd;
  }

  static Future<int> getTotalWishesAvailable(String specialDayId) async {
    final int baseWishes = await getRemainingWishes(specialDayId);
    final int bonusWishes = await getBonusWishesForToday();
    return baseWishes + bonusWishes;
  }

  static Future<void> clearOldRewardedAdData() async {
    final Map<String, int> bonusData = await getRewardedAdBonusData();
    final String today = DateTime.now().toIso8601String().split('T')[0];
    final DateTime todayDate = DateTime.parse(today);
    
    // Remove bonus data older than 7 days
    final Map<String, int> cleanedBonusData = {};
    
    for (final entry in bonusData.entries) {
      final DateTime dayDate = DateTime.parse(entry.key);
      if (todayDate.difference(dayDate).inDays <= 7) {
        cleanedBonusData[entry.key] = entry.value;
      }
    }
    
    final prefs = await _prefs;
    final String bonusString = json.encode(cleanedBonusData);
    await prefs.setString(_rewardedAdBonusKey, bonusString);
  }

  // Ad frequency and cooldown management
  static Future<Map<String, dynamic>> getAdCooldownData() async {
    final prefs = await _prefs;
    final String? cooldownString = prefs.getString(_adCooldownKey);
    
    if (cooldownString == null) {
      return {};
    }
    
    final Map<String, dynamic> cooldownMap = json.decode(cooldownString);
    return cooldownMap;
  }

  static Future<void> recordAdView() async {
    final prefs = await _prefs;
    final Map<String, dynamic> cooldownData = await getAdCooldownData();
    final DateTime now = DateTime.now();
    
    // Record the ad view timestamp
    cooldownData['lastAdView'] = now.millisecondsSinceEpoch;
    
    // Track hourly ad views
    final String hourKey = '${now.year}-${now.month}-${now.day}-${now.hour}';
    cooldownData['hourlyViews'] = cooldownData['hourlyViews'] ?? {};
    cooldownData['hourlyViews'][hourKey] = (cooldownData['hourlyViews'][hourKey] ?? 0) + 1;
    
    final String cooldownString = json.encode(cooldownData);
    await prefs.setString(_adCooldownKey, cooldownString);
  }

  static Future<bool> canWatchAd() async {
    final Map<String, dynamic> cooldownData = await getAdCooldownData();
    final DateTime now = DateTime.now();
    
    // Check cooldown period
    if (cooldownData['lastAdView'] != null) {
      final DateTime lastAdView = DateTime.fromMillisecondsSinceEpoch(cooldownData['lastAdView']);
      final Duration timeSinceLastAd = now.difference(lastAdView);
      
      if (timeSinceLastAd.inMinutes < _adCooldownMinutes) {
        return false;
      }
    }
    
    // Check hourly limit
    final String hourKey = '${now.year}-${now.month}-${now.day}-${now.hour}';
    final int hourlyViews = cooldownData['hourlyViews']?[hourKey] ?? 0;
    
    if (hourlyViews >= _maxAdsPerHour) {
      return false;
    }
    
    // Check daily limit
    final int dailyViews = await getRewardedAdWatchesToday();
    if (dailyViews >= _maxRewardedAdsPerDay) {
      return false;
    }
    
    return true;
  }

  static Future<int> getAdCooldownRemaining() async {
    final Map<String, dynamic> cooldownData = await getAdCooldownData();
    final DateTime now = DateTime.now();
    
    if (cooldownData['lastAdView'] != null) {
      final DateTime lastAdView = DateTime.fromMillisecondsSinceEpoch(cooldownData['lastAdView']);
      final Duration timeSinceLastAd = now.difference(lastAdView);
      final int remainingMinutes = _adCooldownMinutes - timeSinceLastAd.inMinutes;
      
      return remainingMinutes > 0 ? remainingMinutes : 0;
    }
    
    return 0;
  }

  static Future<int> getHourlyAdViewsRemaining() async {
    final Map<String, dynamic> cooldownData = await getAdCooldownData();
    final DateTime now = DateTime.now();
    final String hourKey = '${now.year}-${now.month}-${now.day}-${now.hour}';
    final int hourlyViews = cooldownData['hourlyViews']?[hourKey] ?? 0;
    
    return _maxAdsPerHour - hourlyViews;
  }

  static Future<String> getAdAvailabilityMessage() async {
    final bool canWatch = await canWatchAd();
    
    if (canWatch) {
      return 'Ad available';
    }
    
    final int cooldownRemaining = await getAdCooldownRemaining();
    final int hourlyRemaining = await getHourlyAdViewsRemaining();
    final int dailyRemaining = await getRemainingRewardedAds();
    
    if (cooldownRemaining > 0) {
      return 'Please wait ${cooldownRemaining} minute${cooldownRemaining == 1 ? '' : 's'} before watching another ad';
    }
    
    if (hourlyRemaining <= 0) {
      return 'Hourly ad limit reached. Try again in the next hour';
    }
    
    if (dailyRemaining <= 0) {
      return 'Daily ad limit reached. Try again tomorrow';
    }
    
    return 'Ad not available';
  }

  static Future<void> clearOldAdCooldownData() async {
    final Map<String, dynamic> cooldownData = await getAdCooldownData();
    final DateTime now = DateTime.now();
    
    // Remove hourly data older than 24 hours
    final Map<String, dynamic> cleanedData = {};
    cleanedData['lastAdView'] = cooldownData['lastAdView'];
    
    if (cooldownData['hourlyViews'] != null) {
      final Map<String, dynamic> hourlyViews = cooldownData['hourlyViews'];
      final Map<String, dynamic> cleanedHourlyViews = {};
      
      for (final entry in hourlyViews.entries) {
        final List<String> parts = entry.key.split('-');
        if (parts.length == 4) {
          final DateTime hourTime = DateTime(
            int.parse(parts[0]), // year
            int.parse(parts[1]), // month
            int.parse(parts[2]), // day
            int.parse(parts[3]), // hour
          );
          
          if (now.difference(hourTime).inHours < 24) {
            cleanedHourlyViews[entry.key] = entry.value;
          }
        }
      }
      
      cleanedData['hourlyViews'] = cleanedHourlyViews;
    }
    
    final prefs = await _prefs;
    final String cooldownString = json.encode(cleanedData);
    await prefs.setString(_adCooldownKey, cooldownString);
  }
}
