import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controllers/special_day_controller.dart';
import '../widgets/reusable_text.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/rewarded_ad_widget.dart';
import '../services/ad_service.dart';
import '../models/special_day.dart';
import '../services/ai_service.dart';
import '../services/storage_service.dart';

class WishGeneratorScreen extends StatefulWidget {
  const WishGeneratorScreen({super.key});

  @override
  State<WishGeneratorScreen> createState() => _WishGeneratorScreenState();
}

class _WishGeneratorScreenState extends State<WishGeneratorScreen> {
  SpecialDay? _selectedSpecialDay;
  String _generatedWish = '';
  bool _isGenerating = false;
  int _remainingWishes = 5;
  int _bonusWishes = 0;
  int _remainingAds = 5;
  bool _canWatchAd = true;
  String _selectedLanguage = 'English'; // Default language

  @override
  void initState() {
    super.initState();
    _clearOldUsageData();
    
    // Refresh ad availability every minute
    Timer.periodic(const Duration(minutes: 1), (timer) {
      if (mounted) {
        _updateRemainingWishes();
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _clearOldUsageData() async {
    await StorageService.clearOldUsageData();
    await StorageService.clearOldRewardedAdData();
    await StorageService.clearOldAdCooldownData();
  }

  Future<void> _updateRemainingWishes() async {
    if (_selectedSpecialDay != null) {
      final remaining = await StorageService.getRemainingWishes(_selectedSpecialDay!.id);
      final bonus = await StorageService.getBonusWishesForToday();
      final remainingAds = await StorageService.getRemainingRewardedAds();
      final canWatch = await StorageService.canWatchAd();
      setState(() {
        _remainingWishes = remaining;
        _bonusWishes = bonus;
        _remainingAds = remainingAds;
        _canWatchAd = canWatch;
      });
    }
  }

  bool _canGenerateWish() {
    // Can generate if there are remaining wishes (base + bonus)
    if ((_remainingWishes + _bonusWishes) > 0) {
      return true;
    }
    
    // Can generate if user can watch ads to get more wishes
    if (_canWatchAd && _remainingAds > 0) {
      return true;
    }
    
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SpecialDayController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.grey[50],
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFB39DDB), // Light lavender
                    Color(0xFFE1BEE7), // Very light purple
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).primaryColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ReusableText.heading3(
                    'Wish Generator',
                    color: Colors.white,

                  ),
                  ReusableText.caption(
                    'Create magical wishes with AI',
                    color: Colors.white.withOpacity(0.9),
                    fontWeight: FontWeight.w400,
                  ),
                ],
              ),
            ),
          ],
        ),
        flexibleSpace: Container(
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
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,

      ),
      body: Container(
        decoration: BoxDecoration(
          // gradient: LinearGradient(
          //     begin: Alignment.topRight,
          //     end: Alignment.bottomLeft,
          //   colors: [
          //     // Theme.of(context).primaryColor,
          //     Theme.of(context).primaryColor.withOpacity(0.8),
          //     Theme.of(context).primaryColor.withOpacity(0.6),
          //   ],)
        ),
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (controller.specialDays.isEmpty) {
            return _buildEmptyState();
          }

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                // Special Day Selection
                _buildSpecialDaySelector(controller),

                // Remaining Wishes Indicator
                if (_selectedSpecialDay != null) ...[
                  const SizedBox(height: 16),
                  _buildRemainingWishesIndicator(),
                  const SizedBox(height: 8),
                ],

                const SizedBox(height: 24),

                // Language Selection
                if (_selectedSpecialDay != null) ...[
                  _buildLanguageSelector(),
                  const SizedBox(height: 16),
                ],

                // Generate Button
                if (_selectedSpecialDay != null) ...[
                  ElevatedButton.icon(
                    onPressed: _isGenerating ? null : _canGenerateWish() ? _generateWish : null,
                    icon: _isGenerating
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.auto_awesome),
                    label: ReusableText.button(
                      _isGenerating ? 'Generating...' : 'Generate Wish',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFB39DDB),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],

                // Rewarded Ad Widget
                if (_selectedSpecialDay != null && (_remainingWishes + _bonusWishes) <= 0 && _canWatchAd && _remainingAds > 0) ...[
                  RewardedAdWidget(
                    onRewardEarned: () async {
                      await StorageService.recordRewardedAdWatched();
                      await _updateRemainingWishes();
                      Get.snackbar(
                        'Reward Earned!',
                        'You got 1 bonus AI wish!',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.green,
                        colorText: Colors.white,
                      );
                    },
                    buttonText: 'Watch Ad for 1 Extra Wish',
                    icon: const Icon(Icons.play_circle_outline),
                    backgroundColor: Color(0xFFB39DDB),
                  ),
                  const SizedBox(height: 16),
                ],

                // Generated Wish Display
                if (_generatedWish.isNotEmpty) ...[
                  _buildWishDisplay(),
                  const SizedBox(height: 24),
                  _buildActionButtons(),
                ],

                // Instructions
                if (_selectedSpecialDay == null) ...[
                  _buildInstructions(),
                ],
                    ],
                  ),
                )),
                // Banner Ad at the bottom
                if (AdService.isInitialized)
                  SizedBox(
                    height: 50, // Fixed height for banner ad
                    child: BannerAdWidget(
                      adUnitId: AdService.getBannerAdUnitId(),
                      margin: const EdgeInsets.only(bottom: 8),
                    ),
                  ),
              ],
            );
        }),
      ),
    );
  }

  Widget _buildRemainingWishesIndicator() {
    final totalWishes = _remainingWishes + _bonusWishes;
    final hasWishes = totalWishes > 0;
    final canWatchAds = _canWatchAd && _remainingAds > 0;
    final canGenerate = _canGenerateWish();
    
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: canGenerate 
          ? (isDark ? Colors.green[900] : Colors.green[50])
          : (isDark ? Colors.orange[900] : Colors.orange[50]),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: canGenerate 
            ? (isDark ? Colors.green[700]! : Colors.green[200]!)
            : (isDark ? Colors.orange[700]! : Colors.orange[200]!),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                canGenerate ? Icons.auto_awesome : Icons.schedule,
                color: canGenerate ? Colors.green[600] : Colors.orange[600],
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ReusableText.bodySmall(
                  hasWishes 
                    ? 'You have $totalWishes AI wishes remaining today'
                    : canWatchAds
                        ? 'Daily limit reached! Watch an ad for more wishes.'
                        : 'Daily limit reached! Try again tomorrow.',
                  color: canGenerate ? Colors.green[700] : Colors.orange[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          if (_bonusWishes > 0) ...[
            const SizedBox(height: 4),
            ReusableText.caption(
              'Including $_bonusWishes bonus wish${_bonusWishes == 1 ? '' : 'es'} from ads',
              color: Colors.blue[600],
              fontWeight: FontWeight.w500,
            ),
          ],
          if (!hasWishes && canWatchAds) ...[
            const SizedBox(height: 4),
            ReusableText.caption(
              'You can watch $_remainingAds more ads today',
              color: Colors.blue[600],
              fontWeight: FontWeight.w500,
            ),
          ],
          if (!hasWishes && !canWatchAds && _remainingAds > 0) ...[
            const SizedBox(height: 4),
            ReusableText.caption(
              'Ad cooldown active. Please wait before watching more ads.',
              color: Colors.amber[600],
              fontWeight: FontWeight.w500,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLanguageSelector() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(isDark ? 0.3 : 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReusableText.heading3('Select Language'),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: _buildLanguageOption('English', 'English', Icons.language),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildLanguageOption('Myanmar', 'မြန်မာ', Icons.translate),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageOption(String value, String displayText, IconData icon) {
    final isSelected = _selectedLanguage == value;
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedLanguage = value;
              _generatedWish = ''; // Clear previous wish when language changes
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: isSelected 
                ? Theme.of(context).primaryColor.withOpacity(0.1) 
                : (isDark ? const Color(0xFF1E1E1E) : Colors.grey[50]),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected 
                  ? Theme.of(context).primaryColor 
                  : (isDark ? Colors.grey[600]! : Colors.grey[300]!),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: isSelected ? Theme.of(context).primaryColor : Colors.grey[600],
                  size: 20,
                ),
                const SizedBox(width: 8),
                ReusableText.bodyMedium(
                  displayText,
                  color: isSelected ? Theme.of(context).primaryColor : Colors.grey[700],
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSpecialDaySelector(SpecialDayController controller) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(isDark ? 0.3 : 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReusableText.heading3('Select Special Day'),
          const SizedBox(height: 5),
          DropdownButtonFormField<SpecialDay>(
            value: _selectedSpecialDay,
              decoration: InputDecoration(
                hintText: 'Choose a special day...',
                border: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.grey[300]!,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.grey[300]!,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Theme.of(context).primaryColor.withOpacity(0.5),
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: isDark ? const Color(0xFF2D2D2D) : Colors.grey[100],
              ),
            items: controller.specialDays.map((specialDay) {
              return DropdownMenuItem<SpecialDay>(
                value: specialDay,
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 60),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _getCategoryIcon(specialDay.title),
                        size: 15,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ReusableText.bodySmall(
                            specialDay.title,
                            fontWeight: FontWeight.w600,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          ReusableText.caption(
                            '${specialDay.personName} • ${specialDay.formattedDate}',
                            color: Colors.grey[600],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
            onChanged: (SpecialDay? newValue) async {
              setState(() {
                _selectedSpecialDay = newValue;
                _generatedWish = '';
              });
              if (newValue != null) {
                await _updateRemainingWishes();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWishDisplay() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(isDark ? 0.3 : 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_awesome,
                color: Theme.of(context).primaryColor,
                size: 24,
              ),
              const SizedBox(width: 8),
              ReusableText.heading3('Generated Wish',maxLines: 50,),
            ],
          ),
          const SizedBox(height: 16),
          ReusableText.bodyLarge(
            _generatedWish,
            color: isDark ? Colors.grey[200] : Colors.grey[800],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _copyWish,
            icon: const Icon(Icons.copy),
            label: ReusableText.button('Copy'),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Color(0xFFB39DDB), width: 2),
              foregroundColor: Color(0xFFB39DDB),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Expanded(
        //   child: ElevatedButton.icon(
        //     onPressed: _generateWish,
        //     icon: const Icon(Icons.refresh),
        //     label: ReusableText.button('Generate New'),
        //     style: ElevatedButton.styleFrom(
        //       backgroundColor: Color(0xFFB39DDB),
        //       foregroundColor: Colors.white,
        //       padding: const EdgeInsets.symmetric(vertical: 12),
        //       shape: RoundedRectangleBorder(
        //         borderRadius: BorderRadius.circular(8),
        //       ),
        //     ),
        //   ),
        // ),
      ],
    );
  }

  Widget _buildInstructions() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? Colors.blue[700]! : Colors.blue[200]!),
      ),
      child: Column(
        children: [
          Icon(
            Icons.info_outline,
            color: Colors.blue[600],
            size: 32,
          ),
          const SizedBox(height: 12),
          ReusableText.heading3(
            'How to Use Wish Generator',
            color: isDark ? Colors.blue[300] : Colors.blue[800],
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          ReusableText.bodyMedium(
            '1. Select a special day from the dropdown\n'
            '2. Tap "Generate Wish" to create a personalized message\n'
            '3. Copy the generated wish to share on social media\n'
            '4. Generate new wishes as many times as you want!',
            color: isDark ? Colors.blue[200] : Colors.blue[700],
            textAlign: TextAlign.left,
          ),
        ],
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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.auto_awesome,
                  size: 80,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 24),
                ReusableText.heading3(
                  'No Special Days Available',
                  color: isDark ? Colors.grey[300] : Colors.grey[600],
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ReusableText.bodyMedium(
                  'Add some special days first to use the Wish Generator feature.',
                  color: isDark ? Colors.grey[400] : Colors.grey[500],
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  IconData _getCategoryIcon(String title) {
    final lowerTitle = title.toLowerCase();
    if (lowerTitle.contains('birthday')) return Icons.cake;
    if (lowerTitle.contains('anniversary')) return Icons.favorite;
    if (lowerTitle.contains('graduation')) return Icons.school;
    if (lowerTitle.contains('wedding')) return Icons.diamond;
    if (lowerTitle.contains('mother')) return Icons.woman;
    if (lowerTitle.contains('father')) return Icons.man;
    if (lowerTitle.contains('valentine')) return Icons.favorite;
    return Icons.celebration;
  }

  Future<void> _generateWish() async {
    if (_selectedSpecialDay == null) return;

    setState(() {
      _isGenerating = true;
    });

    try {
      final wish = await AIService.generateWish(
        date: _selectedSpecialDay!.categoryBottomText,
        personName: _selectedSpecialDay!.personName,
        category: _selectedSpecialDay!.title,
        relationship: _getRelationshipFromTitle(_selectedSpecialDay!.title),
        specialDayId: _selectedSpecialDay!.id,
        specialDate: _selectedSpecialDay!.date,
        language: _selectedLanguage,
      );

      setState(() {
        _generatedWish = wish;
      });

      // Update remaining wishes count
      await _updateRemainingWishes();

      final totalWishes = _remainingWishes + _bonusWishes;
      // Get.snackbar(
      //   'Success',
      //   'Wish generated successfully! $totalWishes wishes remaining.',
      //   snackPosition: SnackPosition.BOTTOM,
      // );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to generate wish: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      setState(() {
        _isGenerating = false;
      });
    }
  }

  void _copyWish() {
    if (_generatedWish.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: _generatedWish));
      Get.snackbar(
        'Copied',
        'Wish copied to clipboard!',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  String? _getRelationshipFromTitle(String title) {
    final lowerTitle = title.toLowerCase();
    if (lowerTitle.contains('mother') || lowerTitle.contains('mom')) return 'Mother';
    if (lowerTitle.contains('father') || lowerTitle.contains('dad')) return 'Father';
    if (lowerTitle.contains('lover') || lowerTitle.contains('boyfriend') || lowerTitle.contains('girlfriend')) return 'Lover';
    if (lowerTitle.contains('wife') || lowerTitle.contains('husband')) return 'Spouse';
    if (lowerTitle.contains('sister') || lowerTitle.contains('brother')) return 'Sibling';
    if (lowerTitle.contains('friend')) return 'Friend';
    return null;
  }
}
