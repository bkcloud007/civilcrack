import 'package:supabase_flutter/supabase_flutter.dart';
import './supabase_service.dart';
import './auth_service.dart';

class DailyChallengeService {
  /// Check if user has completed today's challenge
  static Future<bool> hasCompletedToday() async {
    final userId = AuthService.currentUserId;
    if (userId == null) return false;

    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);

      final completion = await SupabaseService.client
          .from('daily_challenge_completions')
          .select('id')
          .eq('user_id', userId)
          .gte('completed_at', startOfDay.toIso8601String())
          .maybeSingle();

      return completion != null;
    } catch (e) {
      return false;
    }
  }

  /// Get today's challenge
  static Future<Map<String, dynamic>?> getTodaysChallenge() async {
    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);

      final challenge = await SupabaseService.client
          .from('daily_challenges')
          .select('*')
          .gte('challenge_date', startOfDay.toIso8601String())
          .lt('challenge_date', startOfDay.add(const Duration(days: 1)).toIso8601String())
          .maybeSingle();

      return challenge;
    } catch (e) {
      print('Failed to get daily challenge: $e');
      return null;
    }
  }

  /// Complete today's challenge
  static Future<void> completeChallenge(String challengeId) async {
    final userId = AuthService.currentUserId;
    if (userId == null) return;

    try {
      // Check if already completed
      final alreadyCompleted = await hasCompletedToday();
      if (alreadyCompleted) return;

      // Get challenge details
      final challenge = await SupabaseService.client
          .from('daily_challenges')
          .select('xp_reward')
          .eq('id', challengeId)
          .single();

      final xpReward = challenge['xp_reward'] as int;

      // Mark as completed
      await SupabaseService.client.from('daily_challenge_completions').insert({
        'user_id': userId,
        'challenge_id': challengeId,
        'completed_at': DateTime.now().toIso8601String(),
      });

      // Award XP
      await SupabaseService.client.rpc('add_user_xp', params: {
        'user_id': userId,
        'xp_amount': xpReward,
      });

      print('✅ Daily challenge completed! +$xpReward XP');
    } catch (e) {
      print('Failed to complete challenge: $e');
    }
  }

  /// Auto-create challenges (admin function, can be called from backend scheduler)
  static Future<void> generateDailyChallenge() async {
    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);

      // Check if challenge already exists
      final existingChallenge = await SupabaseService.client
          .from('daily_challenges')
          .select('id')
          .eq('challenge_date', startOfDay.toIso8601String())
          .maybeSingle();

      if (existingChallenge != null) return; // Already created

      // Get random subject
      final subjects = await SupabaseService.client.from('subjects').select('id');
      final randomSubject = (subjects as List).isNotEmpty
          ? subjects[DateTime.now().day % subjects.length]['id']
          : null;

      // Create challenge
      await SupabaseService.client.from('daily_challenges').insert({
        'challenge_date': startOfDay.toIso8601String(),
        'challenge_type': 'complete_exam',
        'target_count': 1,
        'subject_filter': randomSubject,
        'xp_reward': 50,
        'is_active': true,
      });

      print('📅 Daily challenge created for ${startOfDay.toIso8601String()}');
    } catch (e) {
      print('Failed to generate daily challenge: $e');
    }
  }
}
