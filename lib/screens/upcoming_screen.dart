import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/special_day_controller.dart';
import '../widgets/special_day_card.dart';
import '../widgets/reusable_text.dart';
import '../widgets/banner_ad_widget.dart';
import '../services/ad_service.dart';
import 'add_edit_special_day_screen.dart';
import '../models/special_day.dart';

class UpcomingScreen extends StatelessWidget {
  const UpcomingScreen({super.key});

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
                  'Upcoming',
                  color: Colors.white,
                ),
                backgroundColor: Colors.transparent,
                elevation: 0,
                centerTitle: true,
                // actions: [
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

                final upcomingDays = controller.specialDays
                    .where((day) => day.daysUntilNext > 0 && day.daysUntilNext <= 30)
                    .toList();

                if (upcomingDays.isEmpty) {
                  return _buildEmptyState();
                }

                return RefreshIndicator(
                  onRefresh: () => controller.refresh(),
                  color: const Color(0xFFB39DDB),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: upcomingDays.length,
                    itemBuilder: (context, index) {
                      final specialDay = upcomingDays[index];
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
      // floatingActionButton: FloatingActionButton.extended(
      //   onPressed: () => _navigateToAdd(),
      //   icon: const Icon(Icons.add),
      //   label: ReusableText.button('Add Special Day'),
      //   backgroundColor: Theme.of(context).primaryColor,
      //   foregroundColor: Colors.white,
      // ),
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
                  Icons.schedule,
                  size: 60,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              ReusableText.heading3(
                'No Upcoming Events',
                color: isDark ? Colors.white : const Color(0xFF2D1B69),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ReusableText.bodyMedium(
                'You have no special days coming up in the next 30 days. Add some special days to see them here.',
                color: isDark ? Colors.grey[300] : const Color(0xFF6B7280),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
      },
    );
  }

  void _navigateToAdd() {
    Get.to(() => const AddEditSpecialDayScreen());
  }

  void _navigateToEdit(SpecialDay specialDay) {
    Get.to(() => AddEditSpecialDayScreen(specialDay: specialDay));
  }
}
