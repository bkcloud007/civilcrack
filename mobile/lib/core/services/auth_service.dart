import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import '../services/hive_service.dart';
import '../models/question_model.dart';

class AuthService {
  static final _client = SupabaseService.client;

  // Send OTP to phone number
  static Future<void> sendOTP(String phoneNumber) async {
    await _client.auth.signInWithOtp(
      phone: phoneNumber,
      shouldCreateUser: true,
    );
  }

  // Verify OTP
  static Future<AuthResponse> verifyOTP({
    required String phoneNumber,
    required String otp,
  }) async {
    final response = await _client.auth.verifyOTP(
      phone: phoneNumber,
      token: otp,
      type: OtpType.sms,
    );

    if (response.user != null) {
      // Fetch user profile from database
      await _fetchAndSaveUserProfile(response.user!.id);
    }

    return response;
  }

  // Sign up new user
  static Future<void> signUp({
    required String phoneNumber,
    required String name,
    String? referralCode,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    // Generate unique referral code
    final userReferralCode = _generateReferralCode();

    // Create user profile
    await _client.from('users').insert({
      'id': userId,
      'phone_number': phoneNumber,
      'name': name,
      'referral_code': userReferralCode,
      'referred_by': referralCode != null
          ? await _getUserIdByReferralCode(referralCode)
          : null,
    });

    // Create user stats
    await _client.from('user_stats').insert({
      'user_id': userId,
    });

    // If referred, create referral record
    if (referralCode != null) {
      final referrerId = await _getUserIdByReferralCode(referralCode);
      if (referrerId != null) {
        await _client.from('referrals').insert({
          'referrer_id': referrerId,
          'referred_user_id': userId,
          'reward_amount': 50,
          'reward_type': 'credit',
        });
      }
    }

    // Fetch and save profile locally
    await _fetchAndSaveUserProfile(userId);
  }

  // Fetch user profile from Supabase and save to Hive
  static Future<void> _fetchAndSaveUserProfile(String userId) async {
    final response = await _client
        .from('users')
        .select()
        .eq('id', userId)
        .single();

    final profile = UserProfile.fromJson(response);
    await HiveService.saveProfile(profile);
  }

  // Get current user profile (from Hive)
  static UserProfile? getCurrentProfile() {
    return HiveService.getCurrentProfile();
  }

  // Update profile
  static Future<void> updateProfile({
    String? name,
    String? email,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name;
    if (email != null) updates['email'] = email;

    if (updates.isNotEmpty) {
      await _client.from('users').update(updates).eq('id', userId);
      await _fetchAndSaveUserProfile(userId);
    }
  }

  // Sign out
  static Future<void> signOut() async {
    await _client.auth.signOut();
    await HiveService.clearAllData();
  }

  // Check if user is authenticated
  static bool get isAuthenticated => _client.auth.currentUser != null;

  // Get current user ID
  static String? get currentUserId => _client.auth.currentUser?.id;

  // Helper: Generate referral code
  static String _generateReferralCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = DateTime.now().millisecondsSinceEpoch.toString();
    return random.substring(random.length - 6);
  }

  // Helper: Get user ID by referral code
  static Future<String?> _getUserIdByReferralCode(String code) async {
    try {
      final response = await _client
          .from('users')
          .select('id')
          .eq('referral_code', code)
          .maybeSingle();

      return response?['id'];
    } catch (e) {
      return null;
    }
  }

  // Update streak
  static Future<void> updateStreak() async {
    final userId = currentUserId;
    if (userId == null) return;

    final profile = getCurrentProfile();
    if (profile == null) return;

    final today = DateTime.now();
    final lastActive = profile.lastActiveDate;

    // Check if user was active yesterday
    final daysSinceLastActive = today.difference(lastActive).inDays;

    int newStreak = profile.currentStreak;

    if (daysSinceLastActive == 0) {
      // Same day, no change
      return;
    } else if (daysSinceLastActive == 1) {
      // Consecutive day, increment streak
      newStreak += 1;
    } else {
      // Streak broken, reset to 1
      newStreak = 1;
    }

    // Update locally
    profile.currentStreak = newStreak;
    if (newStreak > profile.longestStreak) {
      profile.longestStreak = newStreak;
    }
    profile.lastActiveDate = today;
    await HiveService.saveProfile(profile);

    // Update in database
    await _client.from('user_stats').update({
      'current_streak': newStreak,
      'longest_streak': profile.longestStreak,
      'last_active_date': today.toIso8601String(),
    }).eq('user_id', userId);
  }
}
