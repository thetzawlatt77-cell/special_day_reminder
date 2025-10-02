import 'package:get/get.dart';
import '../models/special_day.dart';
import '../models/person.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';

class SpecialDayController extends GetxController {
  // Observable lists
  final RxList<SpecialDay> specialDays = <SpecialDay>[].obs;
  final RxList<Person> persons = <Person>[].obs;
  
  // Loading states
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadSpecialDays();
    loadPersons();
  }

  // Load special days from storage
  Future<void> loadSpecialDays() async {
    try {
      isLoading.value = true;
      final days = await StorageService.getSpecialDays();
      specialDays.assignAll(days);
      
      // Schedule notifications for all special days
      for (final day in days) {
        try {
          await NotificationService.scheduleSpecialDayNotification(day);
        } catch (e) {
          print('Failed to schedule notification for ${day.title}: $e');
          // Continue loading other days even if notification fails
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load special days: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Load persons from storage
  Future<void> loadPersons() async {
    try {
      final people = await StorageService.getPersons();
      persons.assignAll(people);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load persons: $e');
    }
  }

  // Add or update special day
  Future<void> saveSpecialDay(SpecialDay specialDay) async {
    try {
      isSaving.value = true;
      await StorageService.saveSpecialDay(specialDay);
      
      // Update local list
      final existingIndex = specialDays.indexWhere((day) => day.id == specialDay.id);
      if (existingIndex >= 0) {
        specialDays[existingIndex] = specialDay;
      } else {
        specialDays.add(specialDay);
      }
      
      // Schedule notifications
      try {
        await NotificationService.scheduleSpecialDayNotification(specialDay);
      } catch (e) {
        print('Failed to schedule notification: $e');
        // Don't show error to user for notification issues
      }
      
      Get.snackbar('Success', 'Special day saved successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to save special day: $e');
    } finally {
      isSaving.value = false;
    }
  }

  // Delete special day
  Future<void> deleteSpecialDay(String id) async {
    try {
      // Cancel notifications
      final specialDay = specialDays.firstWhere((day) => day.id == id);
      await NotificationService.cancelSpecialDayNotifications(specialDay);
      
      // Remove from storage
      await StorageService.deleteSpecialDay(id);
      
      // Remove from local list
      specialDays.removeWhere((day) => day.id == id);
      
      Get.snackbar('Success', 'Special day deleted successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete special day: $e');
    }
  }

  // Add or update person
  Future<void> savePerson(Person person) async {
    try {
      await StorageService.savePerson(person);
      
      // Update local list
      final existingIndex = persons.indexWhere((p) => p.id == person.id);
      if (existingIndex >= 0) {
        persons[existingIndex] = person;
      } else {
        persons.add(person);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to save person: $e');
    }
  }

  // Delete person
  Future<void> deletePerson(String id) async {
    try {
      await StorageService.deletePerson(id);
      persons.removeWhere((person) => person.id == id);
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete person: $e');
    }
  }

  // Get special days sorted by days until next occurrence
  List<SpecialDay> get sortedSpecialDays {
    final sorted = List<SpecialDay>.from(specialDays);
    sorted.sort((a, b) => a.daysUntilNext.compareTo(b.daysUntilNext));
    return sorted;
  }

  // Get upcoming special days (within next 30 days)
  List<SpecialDay> get upcomingSpecialDays {
    return specialDays.where((day) => day.daysUntilNext <= 30).toList();
  }

  // Get today's special days
  List<SpecialDay> get todaysSpecialDays {
    return specialDays.where((day) => day.isToday).toList();
  }

  // Get tomorrow's special days
  List<SpecialDay> get tomorrowsSpecialDays {
    return specialDays.where((day) => day.isTomorrow).toList();
  }

  // Refresh data
  Future<void> refresh() async {
    await loadSpecialDays();
    await loadPersons();
  }

  // Clear all data
  Future<void> clearAllData() async {
    try {
      await StorageService.clearAllData();
      await NotificationService.cancelAllNotifications();
      specialDays.clear();
      persons.clear();
      Get.snackbar('Success', 'All data cleared successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to clear data: $e');
    }
  }
}
