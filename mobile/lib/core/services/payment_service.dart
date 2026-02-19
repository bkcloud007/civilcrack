import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../services/auth_service.dart';

enum SubscriptionTier {
  free,
  pro,
  premium,
  practicePack,
}

class PaymentService {
  static const String razorpayKeyId = 'YOUR_RAZORPAY_KEY_ID'; // From .env

  static const Map<SubscriptionTier, int> tierPrices = {
    SubscriptionTier.pro: 299,
    SubscriptionTier.premium: 999,
    SubscriptionTier.practicePack: 499,
  };

  static const Map<SubscriptionTier, String> tierNames = {
    SubscriptionTier.pro: 'Pro',
    SubscriptionTier.premium: 'Premium',
    SubscriptionTier.practicePack: 'Practice Pack',
  };

  late Razorpay _razorpay;
  Function(PaymentSuccessResponse)? _onSuccess;
  Function(PaymentFailureResponse)? _onFailure;

  PaymentService() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void dispose() {
    _razorpay.clear();
  }

  // Create subscription order
  Future<void> createSubscription({
    required SubscriptionTier tier,
    required BuildContext context,
    required Function(PaymentSuccessResponse) onSuccess,
    required Function(PaymentFailureResponse) onFailure,
  }) async {
    _onSuccess = onSuccess;
    _onFailure = onFailure;

    final userId = AuthService.currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    final profile = AuthService.getCurrentProfile();
    if (profile == null) throw Exception('Profile not found');

    // Call backend to create Razorpay order
    final orderData = await SupabaseService.client
        .functions
        .invoke('create-razorpay-order', body: {
      'user_id': userId,
      'tier': tier.toString().split('.').last,
      'amount': tierPrices[tier]! * 100, // Convert to paise
    });

    final orderId = orderData.data['order_id'];
    final amount = orderData.data['amount'];

    // Open Razorpay checkout
    var options = {
      'key': razorpayKeyId,
      'order_id': orderId,
      'amount': amount,
      'currency': 'INR',
      'name': 'CivilAura',
      'description': '${tierNames[tier]} Subscription',
      'prefill': {
        'contact': profile.phoneNumber,
        'email': profile.email ?? '',
        'name': profile.name,
      },
      'theme': {
        'color': '#00FF94', // Neon emerald
      },
      'retry': {
        'enabled': true,
        'max_count': 3,
      },
      'modal': {
        'backdropclose': false,
        'escape': false,
        'handleback': true,
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Razorpay Error: $e');
      rethrow;
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    // Verify payment with backend
    try {
      await SupabaseService.client.functions.invoke(
        'verify-payment',
        body: {
          'razorpay_payment_id': response.paymentId,
          'razorpay_order_id': response.orderId,
          'razorpay_signature': response.signature,
        },
      );

      // Refresh user profile
      final userId = AuthService.currentUserId;
      if (userId != null) {
        await AuthService._fetchAndSaveUserProfile(userId);
      }

      _onSuccess?.call(response);
    } catch (e) {
      debugPrint('Payment verification failed: $e');
      _onFailure?.call(PaymentFailureResponse(
        1, // Error code
        'Payment verification failed',
        {'error': e.toString()},
      ));
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    debugPrint('Payment Error: ${response.code} - ${response.message}');
    _onFailure?.call(response);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    debugPrint('External Wallet: ${response.walletName}');
  }

  // Check if subscription is active
  static bool isSubscriptionActive(SubscriptionTier tier) {
    final profile = AuthService.getCurrentProfile();
    if (profile == null) return false;

    final tierString = tier.toString().split('.').last;
    return profile.subscriptionTier == tierString &&
        profile.isSubscriptionActive;
  }

  // Get subscription features
  static List<String> getFeatures(SubscriptionTier tier) {
    switch (tier) {
      case SubscriptionTier.pro:
        return [
          'Unlimited exams',
          '2 attempts per test',
          'No ads',
          'Detailed solutions',
          'Access to leaderboards',
        ];
      case SubscriptionTier.premium:
        return [
          'Everything in Pro',
          'Unlimited attempts',
          'AI Tutor (Gemma chat)',
          'Battle Mode',
          'Study Groups',
          'Priority support',
          'Early access to new features',
        ];
      case SubscriptionTier.practicePack:
        return [
          'Unlimited attempts on selected subjects',
          'Civil Engineering full access',
          'Detailed solutions',
          'No time limit for practice',
        ];
      default:
        return [
          '5 free exams per month',
          '1 attempt per test',
          'Basic solutions',
          'Daily challenge',
        ];
    }
  }

  // Cancel subscription
  static Future<void> cancelSubscription() async {
    final userId = AuthService.currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    await SupabaseService.client.functions.invoke(
      'cancel-subscription',
      body: {'user_id': userId},
    );

    // Refresh profile
    await AuthService._fetchAndSaveUserProfile(userId);
  }

  // Restore purchases (for iOS)
  static Future<void> restorePurchases() async {
    final userId = AuthService.currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    await SupabaseService.client.functions.invoke(
      'restore-subscription',
      body: {'user_id': userId},
    );

    await AuthService._fetchAndSaveUserProfile(userId);
  }
}
