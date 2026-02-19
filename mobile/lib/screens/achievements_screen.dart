import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';
import '../core/services/supabase_service.dart';
import '../widgets/glass_card.dart';

class Achievement {
  final String id;
  final String code;
  final String name;
  final String description;
  final String iconUrl;
  final int xpReward;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  Achievement({
    required this.id,
    required this.code,
    required this.name,
    required this.description,
    required this.iconUrl,
    required this.xpReward,
    required this.isUnlocked,
    this.unlockedAt,
  });

  factory Achievement.fromJson(Map<String, dynamic> json, {bool unlocked = false}) {
    return Achievement(
      id: json['id'],
      code: json['code'],
      name: json['name'],
      description: json['description'],
      iconUrl: json['icon_url'] ?? '',
      xpReward: json['xp_reward'] ?? 0,
      isUnlocked: unlocked,
      unlockedAt: json['unlocked_at'] != null
          ? DateTime.parse(json['unlocked_at'])
          : null,
    );
  }
}

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({Key? key}) : super(key: key);

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  List<Achievement> _achievements = [];
  bool _loading = true;
  int _totalXP = 0;

  @override
  void initState() {
    super.initState();
    _loadAchievements();
  }

  Future<void> _loadAchievements() async {
    try {
      final userId = SupabaseService.currentUser?.id;
      if (userId == null) return;

      // Get all achievements
      final achievementsData = await SupabaseService.client
          .from('achievements')
          .select();

      // Get user's unlocked achievements
      final userAchievementsData = await SupabaseService.client
          .from('user_achievements')
          .select('achievement_id, unlocked_at')
          .eq('user_id', userId);

      final unlockedIds = userAchievementsData.map((ua) => ua['achievement_id']).toSet();

      _achievements = (achievementsData as List).map((a) {
        final unlocked = unlockedIds.contains(a['id']);
        final unlockedData = unlocked
            ? userAchievementsData.firstWhere((ua) => ua['achievement_id'] == a['id'])
            : null;

        return Achievement.fromJson(
          {...a, if (unlockedData != null) 'unlocked_at': unlockedData['unlocked_at']},
          unlocked: unlocked,
        );
      }).toList();

      _totalXP = _achievements.where((a) => a.isUnlocked).fold(0, (sum, a) => sum + a.xpReward);

      setState(() => _loading = false);
    } catch (e) {
      print('Failed to load achievements: $e');
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final unlockedCount = _achievements.where((a) => a.isUnlocked).length;
    final totalCount = _achievements.length;

    return Scaffold(
      backgroundColor: AppTheme.deepSpaceBlue,
      appBar: AppBar(
        backgroundColor: AppTheme.cardDark,
        title: Text(
          'Achievements',
          style: GoogleFonts.outfit(color: Colors.white),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Header Stats
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.neonEmerald.withOpacity(0.2),
                        AppTheme.electricPurple.withOpacity(0.2),
                      ],
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildHeaderStat(
                        'Unlocked',
                        '$unlockedCount / $totalCount',
                        Icons.emoji_events,
                      ),
                      _buildHeaderStat(
                        'Total XP',
                        _totalXP.toString(),
                        Icons.star,
                      ),
                    ],
                  ),
                ),
                
                // Achievement Grid
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: _achievements.length,
                    itemBuilder: (context, index) {
                      return _buildAchievementCard(_achievements[index]);
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildHeaderStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.neonEmerald, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.dmSans(color: Colors.white60, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildAchievementCard(Achievement achievement) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Opacity(
        opacity: achievement.isUnlocked ? 1.0 : 0.5,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: achievement.isUnlocked
                    ? LinearGradient(
                        colors: [
                          AppTheme.neonEmerald.withOpacity(0.3),
                          AppTheme.electricPurple.withOpacity(0.3),
                        ],
                      )
                    : null,
                color: achievement.isUnlocked ? null : Colors.white.withOpacity(0.1),
              ),
              child: Center(
                child: Text(
                  _getAchievementEmoji(achievement.code),
                  style: const TextStyle(fontSize: 32),
                ),
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Name
            Text(
              achievement.name,
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: achievement.isUnlocked ? AppTheme.neonEmerald : Colors.white60,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            
            const SizedBox(height: 4),
            
            // Description
            Text(
              achievement.description,
              style: GoogleFonts.dmSans(
                fontSize: 12,
                color: Colors.white60,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            
            const Spacer(),
            
            // XP Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: achievement.isUnlocked
                    ? AppTheme.neonEmerald.withOpacity(0.2)
                    : Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.star,
                    size: 14,
                    color: achievement.isUnlocked ? AppTheme.neonEmerald : Colors.white60,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '+${achievement.xpReward} XP',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: achievement.isUnlocked ? AppTheme.neonEmerald : Colors.white60,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getAchievementEmoji(String code) {
    switch (code) {
      case 'first_exam':
        return '🎯';
      case 'perfect_score':
        return '💯';
      case 'streak_7':
        return '🔥';
      case 'marathon':
        return '🏃';
      case 'speed_demon':
        return '⚡';
      default:
        return '🏆';
    }
  }
}
