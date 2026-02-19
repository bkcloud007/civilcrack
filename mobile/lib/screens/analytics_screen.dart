import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../core/theme/app_theme.dart';
import '../core/services/supabase_service.dart';
import '../core/services/auth_service.dart';
import '../widgets/glass_card.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({Key? key}) : super(key: key);

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  bool _loading = true;
  Map<String, dynamic> _analytics = {};

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    try {
      final userId = AuthService.currentUserId;
      if (userId == null) return;

      // Get all exam attempts
      final attemptsData = await SupabaseService.client
          .from('exam_attempts')
          .select('*, exams!inner(subject_id, subjects(name))')
          .eq('user_id', userId)
          .order('created_at', ascending: true);

      final attempts = attemptsData as List;

      // Calculate analytics
      _analytics = {
        'totalAttempts': attempts.length,
        'averageScore': attempts.isEmpty
            ? 0
            : attempts.map((a) => a['score'] ?? 0).reduce((a, b) => a + b) / attempts.length,
        'bestScore': attempts.isEmpty
            ? 0
            : attempts.map((a) => a['score'] ?? 0).reduce((a, b) => a > b ? a : b),
        'worstScore': attempts.isEmpty
            ? 0
            : attempts.map((a) => a['score'] ?? 0).reduce((a, b) => a < b ? a : b),
        'subjectWiseScores': _calculateSubjectScores(attempts),
        'weeklyProgress': _calculateWeeklyProgress(attempts),
        'weakTopics': await _identifyWeakTopics(userId),
      };

      setState(() => _loading = false);
    } catch (e) {
      print('Failed to load analytics: $e');
      setState(() => _loading = false);
    }
  }

  Map<String, double> _calculateSubjectScores(List attempts) {
    final Map<String, List<int>> subjectScores = {};

    for (final attempt in attempts) {
      final subjectName = attempt['exams']['subjects']['name'] as String;
      final score = attempt['score'] as int? ?? 0;

      if (!subjectScores.containsKey(subjectName)) {
        subjectScores[subjectName] = [];
      }
      subjectScores[subjectName]!.add(score);
    }

    return subjectScores.map((subject, scores) {
      final avg = scores.reduce((a, b) => a + b) / scores.length;
      return MapEntry(subject, avg);
    });
  }

  List<Map<String, dynamic>> _calculateWeeklyProgress(List attempts) {
    final now = DateTime.now();
    final weeklyData = <Map<String, dynamic>>[];

    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dayStart = DateTime(date.year, date.month, date.day);
      final dayEnd = dayStart.add(const Duration(days: 1));

      final dayAttempts = attempts.where((a) {
        final createdAt = DateTime.parse(a['created_at']);
        return createdAt.isAfter(dayStart) && createdAt.isBefore(dayEnd);
      }).toList();

      final avgScore = dayAttempts.isEmpty
          ? 0.0
          : dayAttempts.map((a) => a['score'] ?? 0).reduce((a, b) => a + b) / dayAttempts.length;

      weeklyData.add({
        'day': _getDayName(date.weekday),
        'score': avgScore,
        'attempts': dayAttempts.length,
      });
    }

    return weeklyData;
  }

  Future<List<String>> _identifyWeakTopics(String userId) async {
    try {
      // Get wrong answers grouped by topic
      final wrongAnswers = await SupabaseService.client
          .from('user_answers')
          .select('question_id, questions!inner(topic_tags)')
          .eq('user_id', userId)
          .eq('is_correct', false);

      final topicCounts = <String, int>{};

      for (final answer in wrongAnswers) {
        final topics = answer['questions']['topic_tags'] as List?;
        if (topics != null) {
          for (final topic in topics) {
            topicCounts[topic] = (topicCounts[topic] ?? 0) + 1;
          }
        }
      }

      // Sort by count and return top 3
      final sorted = topicCounts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      return sorted.take(3).map((e) => e.key as String).toList();
    } catch (e) {
      return [];
    }
  }

  String _getDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepSpaceBlue,
      appBar: AppBar(
        backgroundColor: AppTheme.cardDark,
        title: Text(
          'Analytics',
          style: GoogleFonts.outfit(color: Colors.white),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Key Metrics
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricCard(
                          'Average Score',
                          '${_analytics['averageScore'].toStringAsFixed(1)}%',
                          Icons.trending_up,
                          AppTheme.neonEmerald,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricCard(
                          'Best Score',
                          '${_analytics['bestScore']}%',
                          Icons.star,
                          Colors.amber,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricCard(
                          'Total Attempts',
                          '${_analytics['totalAttempts']}',
                          Icons.quiz,
                          AppTheme.electricPurple,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricCard(
                          'Improvement',
                          '+${((_analytics['bestScore'] - _analytics['worstScore']) as int).abs()}%',
                          Icons.arrow_upward,
                          Colors.green,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Weekly Progress Chart
                  GlassCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Weekly Progress',
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 200,
                          child: _buildWeeklyChart(),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Subject-wise Performance
                  GlassCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Subject-wise Performance',
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ..._buildSubjectBars(),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Weak Topics
                  if ((_analytics['weakTopics'] as List).isNotEmpty)
                    GlassCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.warning_amber, color: Colors.orange, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Topics Needing Attention',
                                style: GoogleFonts.outfit(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ...(_analytics['weakTopics'] as List<String>).map((topic) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.bookmark, color: Colors.orange, size: 16),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        topic,
                                        style: GoogleFonts.dmSans(color: Colors.white),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        // Navigate to practice for this topic
                                      },
                                      child: Text(
                                        'Practice',
                                        style: GoogleFonts.dmSans(color: Colors.orange),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildMetricCard(String label, String value, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.dmSans(fontSize: 12, color: Colors.white60),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart() {
    final weeklyData = _analytics['weeklyProgress'] as List<Map<String, dynamic>>;
    
    return LineChart(
      LineChartData(
        gridData: FlGridData(show: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= 0 && value.toInt() < weeklyData.length) {
                  return Text(
                    weeklyData[value.toInt()]['day'],
                    style: GoogleFonts.dmSans(color: Colors.white60, fontSize: 10),
                  );
                }
                return const Text('');
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: weeklyData.asMap().entries.map((e) {
              return FlSpot(e.key.toDouble(), e.value['score'] as double);
            }).toList(),
            isCurved: true,
            color: AppTheme.neonEmerald,
            barWidth: 3,
            dotData: FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: AppTheme.neonEmerald.withOpacity(0.2),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSubjectBars() {
    final subjectScores = _analytics['subjectWiseScores'] as Map<String, double>;
    
    return subjectScores.entries.map((entry) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  entry.key,
                  style: GoogleFonts.dmSans(color: Colors.white),
                ),
                Text(
                  '${entry.value.toStringAsFixed(1)}%',
                  style: GoogleFonts.dmSans(
                    color: AppTheme.neonEmerald,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: entry.value / 100,
              backgroundColor: Colors.white10,
              valueColor: AlwaysStoppedAnimation(AppTheme.neonEmerald),
              minHeight: 8,
            ),
          ],
        ),
      );
    }).toList();
  }
}
