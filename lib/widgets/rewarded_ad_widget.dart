import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../services/ad_service.dart';
import '../services/storage_service.dart';

class RewardedAdWidget extends StatefulWidget {
  final VoidCallback? onRewardEarned;
  final String? buttonText;
  final Widget? icon;
  final Color? backgroundColor;
  final Color? textColor;

  const RewardedAdWidget({
    super.key,
    this.onRewardEarned,
    this.buttonText,
    this.icon,
    this.backgroundColor,
    this.textColor,
  });

  @override
  State<RewardedAdWidget> createState() => _RewardedAdWidgetState();
}

class _RewardedAdWidgetState extends State<RewardedAdWidget> {
  RewardedAd? _rewardedAd;
  bool _isAdLoaded = false;
  bool _isLoading = false;
  bool _isAdFailed = false;
  bool _isUsingTestAd = false;
  bool _canWatchAd = true;
  String _adStatusMessage = 'Ad available';

  @override
  void initState() {
    super.initState();
    _loadRewardedAd();
    _checkAdAvailability();
    
    // Add timeout to prevent infinite loading
    Future.delayed(const Duration(seconds: 10), () {
      if (mounted && _isLoading && !_isAdLoaded) {
        setState(() {
          _isLoading = false;
          _isAdFailed = true;
        });
        print('⏰ Rewarded ad loading timeout');
      }
    });

    // Refresh ad availability every minute
    Timer.periodic(const Duration(minutes: 1), (timer) {
      if (mounted) {
        _checkAdAvailability();
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _checkAdAvailability() async {
    final bool canWatch = await StorageService.canWatchAd();
    final String message = await StorageService.getAdAvailabilityMessage();
    
    setState(() {
      _canWatchAd = canWatch;
      _adStatusMessage = message;
    });
  }

  void _loadRewardedAd() {
    if (!AdService.isInitialized) {
      print('❌ AdService not initialized');
      setState(() {
        _isAdFailed = true;
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _isAdFailed = false;
    });

    _loadAdWithFallback();
  }

  void _loadAdWithFallback() {
    // Try production ad first
    final productionAdUnitId = AdService.getRewardedAdUnitId();
    print('🔄 Loading production rewarded ad with ID: $productionAdUnitId on ${AdService.currentPlatform}');

    RewardedAd.load(
      adUnitId: productionAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          setState(() {
            _rewardedAd = ad;
            _isAdLoaded = true;
            _isLoading = false;
            _isAdFailed = false;
            _isUsingTestAd = false;
          });
          print('✅ Production rewarded ad loaded successfully on ${AdService.currentPlatform}');
        },
        onAdFailedToLoad: (error) {
          print('❌ Production ad failed to load: ${error.message}');
          print('🔄 Falling back to test ad...');
          _loadTestAd();
        },
      ),
    );
  }

  void _loadTestAd() {
    final testAdUnitId = AdService.getTestRewardedAdUnitId();
    print('🔄 Loading test rewarded ad with ID: $testAdUnitId on ${AdService.currentPlatform}');

    RewardedAd.load(
      adUnitId: testAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          setState(() {
            _rewardedAd = ad;
            _isAdLoaded = true;
            _isLoading = false;
            _isAdFailed = false;
            _isUsingTestAd = true;
          });
          print('✅ Test rewarded ad loaded successfully on ${AdService.currentPlatform}');
        },
        onAdFailedToLoad: (error) {
          setState(() {
            _isAdLoaded = false;
            _isLoading = false;
            _isAdFailed = true;
          });
          print('❌ Test rewarded ad also failed to load: $error');
          print('❌ Error code: ${error.code}');
          print('❌ Error message: ${error.message}');
        },
      ),
    );
  }

  void _showRewardedAd() async {
    if (_rewardedAd == null || !_isAdLoaded) {
      _showErrorSnackBar('Ad not ready. Please try again.');
      return;
    }

    // Check if user can watch ad based on cooldown and limits
    final bool canWatch = await StorageService.canWatchAd();
    if (!canWatch) {
      final String message = await StorageService.getAdAvailabilityMessage();
      _showErrorSnackBar(message);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        print('📱 Rewarded ad showed full screen content');
      },
      onAdDismissedFullScreenContent: (ad) {
        print('❌ Rewarded ad dismissed');
        ad.dispose();
        _rewardedAd = null;
        _loadRewardedAd(); // Load a new ad for next time
        setState(() {
          _isLoading = false;
        });
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        print('❌ Rewarded ad failed to show: $error');
        ad.dispose();
        _rewardedAd = null;
        _loadRewardedAd(); // Load a new ad for next time
        setState(() {
          _isLoading = false;
        });
        _showErrorSnackBar('Failed to show ad. Please try again.');
      },
    );

    _rewardedAd!.show(
      onUserEarnedReward: (ad, reward) {
        print('🎉 User earned reward: ${reward.amount} ${reward.type}');
        // Record the ad view for cooldown tracking
        StorageService.recordAdView();
        widget.onRewardEarned?.call();
        _showSuccessSnackBar('Reward earned! You got 1 extra AI wish!');
      },
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _rewardedAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AdService.isInitialized) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ElevatedButton.icon(
        onPressed: _isAdLoaded && !_isLoading && _canWatchAd ? _showRewardedAd : _isAdFailed ? _loadRewardedAd : null,
        icon: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : _isAdFailed
                ? const Icon(Icons.refresh)
                : widget.icon ?? const Icon(Icons.play_circle_outline),
        label: Text(
          _isLoading
              ? 'Loading...'
              : _isAdFailed
                  ? 'Retry Loading Ad'
                  : !_canWatchAd
                      ? _adStatusMessage
                      : _isAdLoaded
                          ? (widget.buttonText ?? 'Watch Ad for 1 Extra Wish') + (_isUsingTestAd ? ' (Test)' : '')
                          : 'Ad Loading...',
          style: TextStyle(
            color: widget.textColor ?? Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _isAdFailed 
              ? Colors.red 
              : !_canWatchAd
                  ? Colors.grey
                  : widget.backgroundColor ?? Colors.orange,
          foregroundColor: widget.textColor ?? Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          elevation: 2,
        ),
      ),
    );
  }
}

// Helper class for managing rewarded ad bonuses
class RewardedAdBonus {
  // Check if user can watch more rewarded ads today
  static Future<bool> canWatchMoreAds() async {
    return await StorageService.canWatchRewardedAd();
  }

  // Get remaining ad watches for today
  static Future<int> getRemainingAdWatches() async {
    return await StorageService.getRemainingRewardedAds();
  }

  // Record that user watched an ad and earned bonus
  static Future<void> recordAdWatched() async {
    await StorageService.recordRewardedAdWatched();
  }

  // Get bonus wishes for today
  static Future<int> getBonusWishesForToday() async {
    return await StorageService.getBonusWishesForToday();
  }
}
