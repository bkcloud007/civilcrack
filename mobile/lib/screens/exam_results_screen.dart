import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';
import '../core/models/question_model.dart';
import '../widgets/glass_card.dart';

class ExamResultsScreen extends StatelessWidget {
  final ExamAttempt attempt;
  final List<Question> questions;

  const ExamResultsScreen({
    Key? key,
    required this.attempt,
    required this.questions,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final score = attempt.score ?? 0;
    final correct = attempt.correctAnswers ?? 0;
    final wrong = attempt.wrongAnswers ?? 0;
    final unanswered = attempt.unanswered ?? 0;

    return Scaffold(
      backgroundColor: AppTheme.deepSpaceBlue,
      appBar: AppBar(
        backgroundColor: AppTheme.cardDark,
        title: Text(
          'Exam Results',
          style: GoogleFonts.outfit(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home, color: AppTheme.neonEmerald),
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              '/dashboard',
              (route) => false,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Score Circle
            _buildScoreCircle(score),
            
            const SizedBox(height: 32),
            
            // Stats Cards
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Correct',
                    correct.toString(),
                    AppTheme.neonEmerald,
                    Icons.check_circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Wrong',
                    wrong.toString(),
                    Colors.red,
                    Icons.cancel,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Unanswered',
                    unanswered.toString(),
                    Colors.orange,
                    Icons.help_outline,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Accuracy',
                    '${(correct / (correct + wrong) * 100).toStringAsFixed(1)}%',
                    AppTheme.electricPurple,
                    Icons.analytics,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 32),
            
            // Performance Analysis
            GlassCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Performance Analysis',
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildAnalysisRow(
                    'Time Taken',
                    _formatDuration(attempt.submittedAt!.difference(attempt.startedAt)),
                  ),
                  _buildAnalysisRow('Total Questions', '${correct + wrong + unanswered}'),
                  _buildAnalysisRow('Score', '$score%'),
                  _buildAnalysisRow(
                    'Result',
                    score >= 75 ? 'Excellent' : score >= 50 ? 'Good' : 'Needs Improvement',
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Actions
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '/exam-review',
                  arguments: {'attempt': attempt, 'questions': questions},
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.neonEmerald,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.visibility, color: AppTheme.deepSpaceBlue),
                  const SizedBox(width: 8),
                  Text(
                    'Review Answers',
                    style: GoogleFonts.dmSans(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.deepSpaceBlue,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 12),
            
            OutlinedButton(
              onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context,
                '/dashboard',
                (route) => false,
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.neonEmerald,
                side: const BorderSide(color: AppTheme.neonEmerald),
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              child: Text(
                'Back to Dashboard',
                style: GoogleFonts.dmSans(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreCircle(int score) {
    final color = score >= 75
        ? AppTheme.neonEmerald
        : score >= 50
            ? Colors.orange
            : Colors.red;

    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withOpacity(0.3),
            color.withOpacity(0.1),
            Colors.transparent,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.5),
            blurRadius: 40,
            spreadRadius: 10,
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$score%',
              style: GoogleFonts.outfit(
                fontSize: 56,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              score >= 75
                  ? 'Excellent!'
                  : score >= 50
                      ? 'Good Job!'
                      : 'Keep Practicing',
              style: GoogleFonts.dmSans(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color, IconData icon) {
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
            style: GoogleFonts.dmSans(
              fontSize: 12,
              color: Colors.white60,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.dmSans(color: Colors.white70),
          ),
          Text(
            value,
            style: GoogleFonts.dmSans(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes}m ${seconds}s';
  }
}
