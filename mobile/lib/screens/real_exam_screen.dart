import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../core/controllers/exam_controller.dart';
import '../widgets/glass_card.dart';

class RealExamScreen extends StatefulWidget {
  final String examId;
  
  const RealExamScreen({Key? key, required this.examId}) : super(key: key);

  @override
  State<RealExamScreen> createState() => _RealExamScreenState();
}

class _RealExamScreenState extends State<RealExamScreen> {
  late ExamController _controller;
  bool _showQuestionPalette = false;

  @override
  void initState() {
    super.initState();
    _controller = ExamController();
    _loadExam();
  }

  Future<void> _loadExam() async {
    await _controller.loadExam(widget.examId);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showSubmitConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardDark,
        title: Text(
          'Submit Exam?',
          style: GoogleFonts.outfit(color: Colors.white),
        ),
        content: Text(
          'Are you sure you want to submit? You have answered ${_controller.answeredCount}/${_controller.totalQuestions} questions.',
          style: GoogleFonts.dmSans(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.dmSans(color: Colors.white60)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _controller.submitExam().then((_) {
                Navigator.pushReplacementNamed(
                  context,
                  '/exam-results',
                  arguments: _controller.currentAttempt,
                );
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.neonEmerald),
            child: Text('Submit', style: GoogleFonts.dmSans(color: AppTheme.deepSpaceBlue)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _controller,
      child: Scaffold(
        backgroundColor: AppTheme.deepSpaceBlue,
       appBar: AppBar(
          backgroundColor: AppTheme.cardDark,
          title: Consumer<ExamController>(
            builder: (context, controller, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.exam?.title ?? 'Loading...',
                  style: GoogleFonts.outfit(fontSize: 16, color: Colors.white),
                ),
                if (controller.state == ExamState.active)
                  Text(
                    'Time: ${controller.timeDisplay}',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 12,
                      color: controller.remainingSeconds < 300
                          ? Colors.red
                          : AppTheme.neonEmerald,
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            Consumer<ExamController>(
              builder: (context, controller, _) {
                if (controller.state != ExamState.active) return const SizedBox();
                
                return IconButton(
                  icon: Icon(
                    _showQuestionPalette ? Icons.close : Icons.grid_view,
                    color: AppTheme.neonEmerald,
                  ),
                  onPressed: () {
                    setState(() => _showQuestionPalette = !_showQuestionPalette);
                  },
                );
              },
            ),
          ],
        ),
        body: Consumer<ExamController>(
          builder: (context, controller, _) {
            if (controller.state == ExamState.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (controller.state == ExamState.error) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      'Failed to load exam',
                      style: GoogleFonts.dmSans(color: Colors.white),
                    ),
                  ],
                ),
              );
            }

            if (controller.state == ExamState.ready) {
              return _buildStartScreen(controller);
            }

            if (controller.state == ExamState.active) {
              return Stack(
                children: [
                  _buildExamContent(controller),
                  if (_showQuestionPalette) _buildQuestionPalette(controller),
                ],
              );
            }

            if (controller.state == ExamState.submitting) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Submitting...', style: TextStyle(color: Colors.white)),
                  ],
                ),
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }

  Widget _buildStartScreen(ExamController controller) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: GlassCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(Icons.quiz, size: 64, color: AppTheme.neonEmerald),
              const SizedBox(height: 16),
              Text(
                controller.exam!.title,
                style: GoogleFonts.outfit(fontSize: 24, color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                controller.exam!.description ?? '',
                style: GoogleFonts.dmSans(color: Colors.white60),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildInfoChip(
                    Icons.timer,
                    '${controller.exam!.durationMinutes} min',
                  ),
                  _buildInfoChip(
                    Icons.quiz_outlined,
                    '${controller.totalQuestions} questions',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => controller.startExam(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.neonEmerald,
                  padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                ),
                child: Text(
                  'Start Exam',
                  style: GoogleFonts.dmSans(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.deepSpaceBlue,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.neonEmerald.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.neonEmerald.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppTheme.neonEmerald),
          const SizedBox(width: 8),
          Text(text, style: GoogleFonts.dmSans(color: AppTheme.neonEmerald)),
        ],
      ),
    );
  }

  Widget _buildExamContent(ExamController controller) {
    final question = controller.currentQuestion;
    if (question == null) return const SizedBox();

    return Column(
      children: [
        // Progress bar
        LinearProgressIndicator(
          value: (controller.currentQuestionIndex + 1) / controller.totalQuestions,
          backgroundColor: Colors.white10,
          valueColor: AlwaysStoppedAnimation(AppTheme.neonEmerald),
        ),
        
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Question number & mark for review
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Question ${controller.currentQuestionIndex + 1}/${controller.totalQuestions}',
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        controller.isMarkedForReview
                            ? Icons.bookmark
                            : Icons.bookmark_border,
                        color: AppTheme.electricPurple,
                      ),
                      onPressed: () => controller.toggleMarkForReview(),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Question text
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    question.questionText,
                    style: GoogleFonts.dmSans(
                      fontSize: 16,
                      color: Colors.white,
                      height: 1.5,
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Options
                ..._buildOptions(controller, question),
              ],
            ),
          ),
        ),
        
        // Navigation buttons
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.cardDark,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              if (controller.currentQuestionIndex > 0)
                Expanded(
                  child: OutlinedButton(
                    onPressed: controller.previousQuestion,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.neonEmerald,
                      side: const BorderSide(color: AppTheme.neonEmerald),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text('Previous', style: GoogleFonts.dmSans()),
                  ),
                ),
              if (controller.currentQuestionIndex > 0) const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: controller.currentQuestionIndex < controller.totalQuestions - 1
                      ? controller.nextQuestion
                      : _showSubmitConfirmation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.neonEmerald,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    controller.currentQuestionIndex < controller.totalQuestions - 1
                        ? 'Next'
                        : 'Submit',
                    style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.deepSpaceBlue,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildOptions(ExamController controller, question) {
    final options = [
      ('A', question.optionA),
      ('B', question.optionB),
      ('C', question.optionC),
      ('D', question.optionD),
    ];

    return options.map((opt) {
      final isSelected = controller.currentAnswer == opt.$1;
      
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: GestureDetector(
          onTap: () => controller.selectAnswer(opt.$1),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.neonEmerald.withOpacity(0.2)
                  : Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? AppTheme.neonEmerald
                    : Colors.white.withOpacity(0.1),
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected
                        ? AppTheme.neonEmerald
                        : Colors.white.withOpacity(0.1),
                  ),
                  child: Center(
                    child: Text(
                      opt.$1,
                      style: GoogleFonts.jetBrainsMono(
                        color: isSelected ? AppTheme.deepSpaceBlue : Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    opt.$2,
                    style: GoogleFonts.dmSans(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }).toList();
  }

  Widget _buildQuestionPalette(ExamController controller) {
    return Positioned(
      right: 0,
      top: 0,
      bottom: 0,
      width: 250,
      child: Container(
        color: AppTheme.cardDark,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Questions',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: controller.totalQuestions,
                itemBuilder: (context, index) {
                  final questionId = controller.questions[index].id;
                  final isAnswered = controller.currentAttempt!.answers[questionId] != null;
                  final isMarked = controller.currentAttempt!.markedForReview.contains(questionId);
                  final isCurrent = index == controller.currentQuestionIndex;

                  return GestureDetector(
                    onTap: () {
                      controller.goToQuestion(index);
                      setState(() => _showQuestionPalette = false);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? AppTheme.neonEmerald
                            : isAnswered
                                ? AppTheme.neonEmerald.withOpacity(0.3)
                                : Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: isMarked
                            ? Border.all(color: AppTheme.electricPurple, width: 2)
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: GoogleFonts.dmSans(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const Divider(color: Colors.white24),
            _buildLegend('Answered', AppTheme.neonEmerald.withOpacity(0.3)),
            _buildLegend('Not Answered', Colors.white.withOpacity(0.1)),
            _buildLegend('Marked', AppTheme.electricPurple, hasBorder: true),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(String label, Color color, {bool hasBorder = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
              border: hasBorder ? Border.all(color: AppTheme.electricPurple, width: 2) : null,
            ),
          ),
          const SizedBox(width: 8),
          Text(label, style: GoogleFonts.dmSans(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}
