import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/special_day_controller.dart';
import '../widgets/special_day_card.dart';
import '../widgets/reusable_text.dart';
import '../widgets/banner_ad_widget.dart';
import '../services/ad_service.dart';
import 'add_edit_special_day_screen.dart';
import '../models/special_day.dart';
import '../services/notification_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SpecialDayController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark ? [
              const Color(0xFF121212), // Dark background
              const Color(0xFF1E1E1E), // Slightly lighter dark
              const Color(0xFF2D2D2D), // Even lighter dark
            ] : [
              const Color(0xFFF8F9FF), // Very light purple
              const Color(0xFFF0F2FF), // Light blue-purple
              const Color(0xFFE8EBFF), // Slightly darker purple
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: Column(
          children: [
            // Enhanced App Bar
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFB39DDB), // Light lavender
                    Color(0xFFE1BEE7), // Very light purple
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFFB39DDB).withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: AppBar(
                title: ReusableText.heading3(
                  'Today',
                  color: Colors.white,
                ),
                backgroundColor: Colors.transparent,
                elevation: 0,
                centerTitle: true,
                // actions: [
                //   IconButton(
                //     icon: const Icon(Icons.notifications, color: Colors.white),
                //     onPressed: () => _showTestNotificationDialog(),
                //     tooltip: 'Test Notifications',
                //   ),
                //   IconButton(
                //     icon: const Icon(Icons.refresh, color: Colors.white),
                //     onPressed: () => controller.refresh(),
                //     tooltip: 'Refresh',
                //   ),
                // ],
              ),
            ),
            // Main Content
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return Center(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFFB39DDB).withOpacity(isDark ? 0.3 : 0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: const CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFB39DDB)),
                      ),
                    ),
                  );
                }

                if (controller.todaysSpecialDays.isEmpty) {
                  return _buildEmptyState();
                }

                return RefreshIndicator(
                  onRefresh: () => controller.refresh(),
                  color: const Color(0xFFB39DDB),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: controller.todaysSpecialDays.length,
                    itemBuilder: (context, index) {
                      final specialDay = controller.todaysSpecialDays[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SpecialDayCard(
                          specialDay: specialDay,
                          onTap: () => _navigateToEdit(specialDay),
                          onEdit: () => _navigateToEdit(specialDay),
                          onDelete: () => controller.deleteSpecialDay(specialDay.id),
                        ),
                      );
                    },
                  ),
                );
              }),
            ),
            // Banner Ad at the bottom
            if (AdService.isInitialized)
              Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.pink.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: BannerAdWidget(
                    adUnitId: AdService.getBannerAdUnitId(),
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE91E63),
              Color(0xFF9C27B0),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.pink.withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () => _navigateToAdd(),
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          child: const Icon(Icons.add, size: 28),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        
        return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark ? [
                const Color(0xFF2D2D2D),
                const Color(0xFF1E1E1E),
              ] : [
                Colors.white,
                const Color(0xFFF8F9FF),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.pink.withOpacity(isDark ? 0.3 : 0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
            border: Border.all(
              color: Colors.pink.withOpacity(isDark ? 0.4 : 0.2),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFE91E63),
                      Color(0xFF9C27B0),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(50),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.pink.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.calendar_today,
                  size: 60,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              ReusableText.heading3(
                'No Special Days Today',
                color: isDark ? Colors.white : const Color(0xFF2D1B69),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ReusableText.bodyMedium(
                'You have no special days scheduled for today. Check other tabs for upcoming events or add a new special day.',
                color: isDark ? Colors.grey[300] : const Color(0xFF6B7280),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              // Container(
              //   decoration: BoxDecoration(
              //     gradient: const LinearGradient(
              //       begin: Alignment.topLeft,
              //       end: Alignment.bottomRight,
              //       colors: [
              //         Color(0xFFE91E63),
              //         Color(0xFF9C27B0),
              //       ],
              //     ),
              //     borderRadius: BorderRadius.circular(25),
              //     boxShadow: [
              //       BoxShadow(
              //         color: Colors.pink.withOpacity(0.3),
              //         blurRadius: 10,
              //         offset: const Offset(0, 5),
              //       ),
              //     ],
              //   ),
              //   child: ElevatedButton.icon(
              //     onPressed: () => _navigateToAdd(),
              //     icon: const Icon(Icons.add, color: Colors.white),
              //     label: ReusableText.button(
              //       'Add Special Day',
              //       color: Colors.white,
              //     ),
              //     style: ElevatedButton.styleFrom(
              //       backgroundColor: Colors.transparent,
              //       shadowColor: Colors.transparent,
              //       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              //       shape: RoundedRectangleBorder(
              //         borderRadius: BorderRadius.circular(25),
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
      },
    );
  }

  Widget _buildSectionHeader(String title, int count) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Row(
          children: [
            ReusableText.heading3(title),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(Get.context!).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ReusableText.caption(
                '$count',
                color: Theme.of(Get.context!).primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToAdd() {
    Get.to(() => const AddEditSpecialDayScreen());
  }

  void _navigateToEdit(SpecialDay specialDay) {
    Get.to(() => AddEditSpecialDayScreen(specialDay: specialDay));
  }

  void _showClearAllDialog(BuildContext context, SpecialDayController controller) {
    Get.dialog(
      AlertDialog(
        title: ReusableText.heading3('Clear All Data'),
        content: ReusableText.bodyMedium(
          'Are you sure you want to delete all special days and persons? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: ReusableText.bodyMedium('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.clearAllData();
            },
            child: ReusableText.bodyMedium(
              'Clear All',
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  void _showTestNotificationDialog() {
    Get.dialog(
      AlertDialog(
        title: ReusableText.heading3('Test Notifications'),
        content: ReusableText.bodyMedium(
          'Choose how you want to test notifications:',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              _testImmediateNotification();
            },
            child: ReusableText.bodyMedium('Immediate Test'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              _testScheduledNotification();
            },
            child: ReusableText.bodyMedium('Scheduled Test (5s)'),
          ),
          TextButton(
            onPressed: () => Get.back(),
            child: ReusableText.bodyMedium('Cancel'),
          ),
        ],
      ),
    );
  }

  void _testImmediateNotification() async {
    try {
      await NotificationService.showImmediateNotification(
        title: 'Test Notification',
        body: 'This is an immediate test notification!',
        payload: 'test_immediate',
      );
      Get.snackbar('Success', 'Immediate test notification sent!');
    } catch (e) {
      Get.snackbar('Error', 'Failed to send test notification: $e');
    }
  }

  void _testScheduledNotification() async {
    try {
      final scheduledTime = DateTime.now().add(const Duration(seconds: 5));
      await NotificationService.scheduleNotification(
        id: 999999,
        title: 'Scheduled Test',
        body: 'This is a scheduled test notification (5 seconds delay)!',
        scheduledDate: scheduledTime,
        payload: 'test_scheduled',
      );
      Get.snackbar('Success', 'Scheduled test notification set for 5 seconds!');
    } catch (e) {
      Get.snackbar('Error', 'Failed to schedule test notification: $e');
    }
  }
}
