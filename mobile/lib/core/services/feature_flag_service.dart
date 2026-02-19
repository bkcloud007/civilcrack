import 'dart:math';
import './supabase_service.dart';
import './auth_service.dart';

class FeatureFlagService {
  static final Map<String, dynamic> _cache = {};
  static DateTime? _lastFetch;

  /// Check if a feature is enabled for current user
  static Future<bool> isEnabled(String featureKey) async {
    await _refreshCacheIfNeeded();

    final flag = _cache[featureKey];
    if (flag == null) return false;

    // Check if feature is enabled globally
    if (flag['is_enabled'] != true) return false;

    // Check rollout percentage
    final rolloutPercentage = flag['rollout_percentage'] as int;
    if (rolloutPercentage < 100) {
      final userId = AuthService.currentUserId ?? '';
      final userHash = userId.hashCode.abs() % 100;
      if (userHash >= rolloutPercentage) return false;
    }

    // Check subscription tier
    final targetTiers = (flag['target_tiers'] as List?)?.cast<String>() ?? [];
    if (targetTiers.isNotEmpty) {
      final userTier = await _getUserTier();
      if (!targetTiers.contains(userTier)) return false;
    }

    return true;
  }

  /// Refresh cache if older than 5 minutes
  static Future<void> _refreshCacheIfNeeded() async {
    if (_lastFetch != null &&
        DateTime.now().difference(_lastFetch!).inMinutes < 5) {
      return; // Cache is fresh
    }

    await refreshCache();
  }

  /// Force refresh feature flags from server
  static Future<void> refreshCache() async {
    try {
      final flags = await SupabaseService.client
          .from('feature_flags')
          .select('*');

      _cache.clear();
      for (final flag in flags) {
        _cache[flag['feature_key']] = flag;
      }

      _lastFetch = DateTime.now();
      print('✅ Feature flags refreshed (${_cache.length} flags)');
    } catch (e) {
      print('Failed to refresh feature flags: $e');
    }
  }

  static Future<String> _getUserTier() async {
    try {
      final userId = AuthService.currentUserId;
      if (userId == null) return 'free';

      final user = await SupabaseService.client
          .from('users')
          .select('subscription_tier')
          .eq('id', userId)
          .maybeSingle();

      return user?['subscription_tier'] ?? 'free';
    } catch (e) {
      return 'free';
    }
  }

  /// Get feature flag value (for non-boolean flags)
  static Future<dynamic> getValue(String featureKey, {dynamic defaultValue}) async {
    await _refreshCacheIfNeeded();
    final flag = _cache[featureKey];
    return flag?['value'] ?? defaultValue;
  }
}

// Usage examples:
// if (await FeatureFlagService.isEnabled('battle_mode')) {
//   // Show Battle Mode
// }
//
// if (await FeatureFlagService.isEnabled('ai_tutor')) {
//   // Show AI Tutor
// }
