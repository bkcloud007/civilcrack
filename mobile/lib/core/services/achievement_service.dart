import 'package:supabase_flutter/supabase_flutter.dart';
import './supabase_service.dart';
import './auth_service.dart';

class AchievementService {
  static Future<void> checkAndUnlock(String achievementType, {int? value}) async {
    final userId = AuthService.currentUserId;
    if (userId == null) return;

    try {
      // Get all achievements of this type
      final achievements = await SupabaseService.client
          .from('achievements')
          .select('*')
          .eq('achievement_type', achievementType)
          .order('required_count', ascending: true);

      for (final achievement in achievements) {
        final requiredCount = achievement['required_count'] as int;

        // Check if already unlocked
        final existingUnlock = await SupabaseService.client
            .from('user_achievements')
            .select('id')
            .eq('user_id', userId)
            .eq('achievement_id', achievement['id'])
            .maybeSingle();

        if (existingUnlock != null) continue; // Already unlocked

        // Check if user qualifies
        bool qualifies = false;

        switch (achievementType) {
          case 'exams_completed':
            final examCount = await SupabaseService.client
                .from('exam_attempts')
                .select('id', const FetchOptions(count: CountOption.exact))
                .eq('user_id', userId)
                .eq('is_completed', true);
            qualifies = (examCount.count ?? 0) >= requiredCount;
            break;

          case 'streak':
            final userStats = await SupabaseService.client
                .from('user_stats')
                .select('current_streak')
                .eq('user_id', userId)
                .maybeSingle();
            qualifies = (userStats?['current_streak'] ?? 0) >= requiredCount;
            break;

          case 'perfect_score':
            if (value == 100) {
              qualifies = true;
            }
            break;

          case 'referrals':
            final referralCount = await SupabaseService.client
                .from('referrals')
                .select('id', const FetchOptions(count: CountOption.exact))
                .eq('referrer_id', userId);
            qualifies = (referralCount.count ?? 0) >= requiredCount;
            break;

          case 'battles_won':
            // Check battle history (would need battle_history table)
            qualifies = false; // TODO: Implement
            break;
        }

        if (qualifies) {
          await _unlockAchievement(userId, achievement['id'], achievement);
        }
      }
    } catch (e) {
      print('Achievement check failed: $e');
    }
  }

  static Future<void> _unlockAchievement(
    String userId,
    String achievementId,
    Map<String, dynamic> achievement,
  ) async {
    try {
      // Insert user achievement
      await SupabaseService.client.from('user_achievements').insert({
        'user_id': userId,
        'achievement_id': achievementId,
        'unlocked_at': DateTime.now().toIso8601String(),
      });

      // Award XP
      final xpReward = achievement['xp_reward'] as int;
      await SupabaseService.client.rpc('add_user_xp', params: {
        'user_id': userId,
        'xp_amount': xpReward,
      });

      print('🏆 Achievement unlocked: ${achievement['display_name']}');

      // TODO: Show in-app notification/popup
    } catch (e) {
      print('Failed to unlock achievement: $e');
    }
  }

  // Trigger achievement checks at key moments
  static Future<void> onExamCompleted(int score) async {
    await checkAndUnlock('exams_completed');
    if (score == 100) {
      await checkAndUnlock('perfect_score', value: score);
    }
  }

  static Future<void> onStreakUpdated() async {
    await checkAndUnlock('streak');
  }

  static Future<void> onReferralCompleted() async {
    await checkAndUnlock('referrals');
  }

  static Future<void> onBattleWon() async {
    await checkAndUnlock('battles_won');
  }
}
