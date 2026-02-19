import 'package:flutter/material.dart';
import 'package:redis/redis.dart';

class LeaderboardService {
  static final _command = RedisConnection();
  static late RedisClient _client;

  static Future<void> initialize() async {
    final conn = await _command.connect(
      'YOUR_REDIS_HOST', // From .env
      6379,
    );
    _client = await conn.auth('YOUR_REDIS_PASSWORD');
  }

  // Update user score in leaderboard
  static Future<void> updateScore({
    required String userId,
    required String userName,
    required double score,
    String? subjectId,
  }) async {
    try {
      // Global leaderboard
      await _client.send_object([
        'ZADD',
        'leaderboard:global',
        score.toString(),
        userId,
      ]);

      // Store user name mapping
      await _client.send_object([
        'HSET',
        'user:$userId:info',
        'name',
        userName,
        'score',
        score.toString(),
      ]);

      // Subject-specific leaderboard
      if (subjectId != null) {
        await _client.send_object([
          'ZADD',
          'leaderboard:subject:$subjectId',
          score.toString(),
          userId,
        ]);
      }
    } catch (e) {
      debugPrint('Redis update failed: $e');
      // Fallback to Supabase if Redis fails
    }
  }

  // Get top N users
  static Future<List<LeaderboardEntry>> getTopUsers({
    int limit = 10,
    String? subjectId,
  }) async {
    try {
      final key = subjectId != null
          ? 'leaderboard:subject:$subjectId'
          : 'leaderboard:global';

      // Get top users with scores (descending order)
      final response = await _client.send_object([
        'ZREVRANGE',
        key,
        '0',
        (limit - 1).toString(),
        'WITHSCORES',
      ]);

      final results = <LeaderboardEntry>[];
      final list = response as List;

      for (var i = 0; i < list.length; i += 2) {
        final userId = list[i] as String;
        final score = double.parse(list[i + 1] as String);

        // Get user name
        final userInfo = await _client.send_object([
          'HGET',
          'user:$userId:info',
          'name',
        ]);

        results.add(LeaderboardEntry(
          rank: (i ~/ 2) + 1,
          userId: userId,
          userName: userInfo as String? ?? 'User',
          score: score,
        ));
      }

      return results;
    } catch (e) {
      debugPrint('Redis fetch failed: $e');
      return [];
    }
  }

  // Get user rank
  static Future<int?> getUserRank({
    required String userId,
    String? subjectId,
  }) async {
    try {
      final key = subjectId != null
          ? 'leaderboard:subject:$subjectId'
          : 'leaderboard:global';

      final response = await _client.send_object([
        'ZREVRANK',
        key,
        userId,
      ]);

      if (response == null) return null;
      return (response as int) + 1; // Rank is 0-indexed
    } catch (e) {
      debugPrint('Redis rank fetch failed: $e');
      return null;
    }
  }

  // Get users around current user
  static Future<List<LeaderboardEntry>> getUsersAround({
    required String userId,
    int range = 5,
    String? subjectId,
  }) async {
    try {
      final rank = await getUserRank(userId: userId, subjectId: subjectId);
      if (rank == null) return [];

      final start = (rank - range - 1).clamp(0, double.infinity).toInt();
      final end = rank + range - 1;

      final key = subjectId != null
          ? 'leaderboard:subject:$subjectId'
          : 'leaderboard:global';

      final response = await _client.send_object([
        'ZREVRANGE',
        key,
        start.toString(),
        end.toString(),
        'WITHSCORES',
      ]);

      final results = <LeaderboardEntry>[];
      final list = response as List;

      for (var i = 0; i < list.length; i += 2) {
        final uid = list[i] as String;
        final score = double.parse(list[i + 1] as String);

        final userInfo = await _client.send_object([
          'HGET',
          'user:$uid:info',
          'name',
        ]);

        results.add(LeaderboardEntry(
          rank: start + (i ~/ 2) + 1,
          userId: uid,
          userName: userInfo as String? ?? 'User',
          score: score,
          isCurrentUser: uid == userId,
        ));
      }

      return results;
    } catch (e) {
      debugPrint('Redis users around fetch failed: $e');
      return [];
    }
  }

  // Clear leaderboard (admin only)
  static Future<void> clearLeaderboard({String? subjectId}) async {
    final key = subjectId != null
        ? 'leaderboard:subject:$subjectId'
        : 'leaderboard:global';

    await _client.send_object(['DEL', key]);
  }
}

class LeaderboardEntry {
  final int rank;
  final String userId;
  final String userName;
  final double score;
  final bool isCurrentUser;

  LeaderboardEntry({
    required this.rank,
    required this.userId,
    required this.userName,
    required this.score,
    this.isCurrentUser = false,
  });

  String get displayRank {
    if (rank == 1) return '🥇';
    if (rank == 2) return '🥈';
    if (rank == 3) return '🥉';
    return '#$rank';
  }
}
