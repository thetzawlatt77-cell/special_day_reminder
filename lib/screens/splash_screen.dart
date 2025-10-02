import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/notification_service.dart';
import '../services/ad_service.dart';
import 'main_navigation.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeAndNavigate();
  }

  Future<void> _initializeAndNavigate() async {
    try {
      // Show splash for minimum time
      await Future.delayed(const Duration(seconds: 2));
      
      // Initialize services in background
      _initializeServicesInBackground();
      
      // Navigate to main app
      if (mounted) {
        Get.off(() => const MainNavigation());
      }
    } catch (e) {
      print('Error during splash initialization: $e');
      if (mounted) {
        Get.off(() => const MainNavigation());
      }
    }
  }

  void _initializeServicesInBackground() {
    // Initialize services in background without blocking UI
    Future.microtask(() async {
      try {
        await Future.wait([
          _initializeNotifications(),
          _initializeAds(),
        ]).timeout(
          const Duration(seconds: 5),
          onTimeout: () {
            print('Background service initialization timed out');
            return <void>[];
          },
        );
      } catch (e) {
        print('Background service initialization failed: $e');
      }
    });
  }

  Future<void> _initializeNotifications() async {
    try {
      await NotificationService.initialize();
    } catch (e) {
      print('Failed to initialize notifications: $e');
    }
  }

  Future<void> _initializeAds() async {
    try {
      await AdService.initialize();
    } catch (e) {
      print('Failed to initialize ads: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark ? [
              const Color(0xFF1A1A1A), // Dark background
              const Color(0xFF2D2D2D), // Slightly lighter dark
              const Color(0xFF3D3D3D), // Even lighter dark
              const Color(0xFF4D4D4D), // Lightest dark
            ] : [
              const Color(0xFFB39DDB), // Light lavender
              const Color(0xFFE1BEE7), // Very light purple
              const Color(0xFFF3E5F5), // Even lighter purple
              const Color(0xFFF8F9FF), // Very light blue-purple
            ],
            stops: const [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App Logo with enhanced design
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark ? [
                      const Color(0xFF2D2D2D),
                      const Color(0xFF4D4D4D),
                    ] : [
                      Colors.white,
                      const Color(0xFFF8BBD9),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.5 : 0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                    BoxShadow(
                      color: (isDark ? Colors.white : Colors.white).withOpacity(isDark ? 0.1 : 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.celebration,
                  size: 70,
                  color: isDark ? const Color(0xFFB39DDB) : const Color(0xFFB39DDB),
                ),
              ),
              const SizedBox(height: 40),
              
              // App Name with enhanced styling
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: (isDark ? Colors.white : Colors.white).withOpacity(isDark ? 0.1 : 0.2),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: (isDark ? Colors.white : Colors.white).withOpacity(isDark ? 0.2 : 0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  'Special Day Reminder',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              Text(
                'Never miss a special moment',
                style: TextStyle(
                  fontSize: 18,
                  color: isDark ? Colors.white : Colors.white,
                  fontWeight: FontWeight.w300,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 60),
              
              // Enhanced Loading Indicator
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: (isDark ? Colors.white : Colors.white).withOpacity(isDark ? 0.05 : 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: (isDark ? Colors.white : Colors.white).withOpacity(isDark ? 0.1 : 0.2),
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(isDark ? Colors.white : Colors.white),
                      strokeWidth: 4,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Loading...',
                      style: TextStyle(
                        fontSize: 16,
                        color: isDark ? Colors.white : Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
