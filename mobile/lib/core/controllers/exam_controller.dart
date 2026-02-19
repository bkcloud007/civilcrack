import 'dart:async';
import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../services/hive_service.dart';
import '../services/auth_service.dart';
import '../models/question_model.dart';

enum ExamState {
  idle,
  loading,
  ready,
  active,
  paused,
  submitting,
  completed,
  error,
}

class ExamController extends ChangeNotifier {
  ExamState _state = ExamState.idle;
  Exam? _exam;
  List<Question> _questions = [];
  ExamAttempt? _currentAttempt;
  int _currentQuestionIndex = 0;
  Timer? _timer;
  int _remainingSeconds = 0;

  // Getters
  ExamState get state => _state;
  Exam? get exam => _exam;
  List<Question> get questions => _questions;
  ExamAttempt? get currentAttempt => _currentAttempt;
  int get currentQuestionIndex => _currentQuestionIndex;
  Question? get currentQuestion =>
      _questions.isNotEmpty ? _questions[_currentQuestionIndex] : null;
  int get remainingSeconds => _remainingSeconds;
  int get totalQuestions => _questions.length;

  String get timeDisplay {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  int get answeredCount => _currentAttempt?.answers.values
          .where((a) => a != null)
          .length ??
      0;

  int get unansweredCount => totalQuestions - answeredCount;

  int get markedForReviewCount =>
      _currentAttempt?.markedForReview.length ?? 0;

  String? get currentAnswer {
    if (_currentAttempt == null || currentQuestion == null) return null;
    return _currentAttempt!.answers[currentQuestion!.id];
  }

  bool get isMarkedForReview {
    if (_currentAttempt == null || currentQuestion == null) return false;
    return _currentAttempt!.markedForReview.contains(currentQuestion!.id);
  }

  // Load exam and questions
  Future<void> loadExam(String examId) async {
    try {
      _setState(ExamState.loading);

      // Try to load from Hive first (offline)
      _exam = HiveService.getExam(examId);
      _questions = HiveService.getQuestionsForExam(examId);

      // If not in Hive or stale, fetch from Supabase
      if (_exam == null || _questions.isEmpty) {
        await _fetchExamFromSupabase(examId);
      }

      if (_exam == null || _questions.isEmpty) {
        throw Exception('Exam not found');
      }

      _setState(ExamState.ready);
    } catch (e) {
      _setState(ExamState.error);
      rethrow;
    }
  }

  Future<void> _fetchExamFromSupabase(String examId) async {
    // Fetch exam
    final examData = await SupabaseService.client
        .from('exams')
        .select()
        .eq('id', examId)
        .single();

    _exam = Exam.fromJson(examData);
    await HiveService.saveExam(_exam!);

    // Fetch questions
    final questionsData = await SupabaseService.client
        .from('questions')
        .select()
        .eq('exam_id', examId)
        .order('order_index');

    _questions = (questionsData as List)
        .map((q) => Question.fromJson(q))
        .toList();

    await HiveService.saveQuestions(_questions);
  }

  // Start exam
  Future<void> startExam() async {
    if (_exam == null || _questions.isEmpty) {
      throw Exception('Exam not loaded');
    }

    final userId = AuthService.currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    // Check attempt limit
    final attemptCount = HiveService.getAttemptCount(userId, _exam!.id);
    final profile = AuthService.getCurrentProfile();

    // Check if user can take exam
    final canTake = await _checkCanTakeExam(userId, _exam!.id);
    if (!canTake) {
      throw Exception(
          'Attempt limit reached. Upgrade to ${profile?.isPremium == true ? "continue" : "Pro or Premium"}');
    }

    // Create new attempt
    _currentAttempt = ExamAttempt.create(
      userId: userId,
      examId: _exam!.id,
      attemptNumber: attemptCount + 1,
      questionIds: _questions.map((q) => q.id).toList(),
    );

    await HiveService.saveAttempt(_currentAttempt!);

    // Start timer
    _remainingSeconds = _exam!.durationMinutes * 60;
    _startTimer();

    _currentQuestionIndex = 0;
    _setState(ExamState.active);

    // Update streak
    await AuthService.updateStreak();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();

        if (_remainingSeconds == 0) {
          // Auto-submit when time runs out
          submitExam();
        }
      }
    });
  }

  void pauseTimer() {
    _timer?.cancel();
    _setState(ExamState.paused);
  }

  void resumeTimer() {
    _startTimer();
    _setState(ExamState.active);
  }

  // Navigation
  void goToQuestion(int index) {
    if (index >= 0 && index < _questions.length) {
      _currentQuestionIndex = index;
      notifyListeners();
    }
  }

  void nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      _currentQuestionIndex++;
      notifyListeners();
    }
  }

  void previousQuestion() {
    if (_currentQuestionIndex > 0) {
      _currentQuestionIndex--;
      notifyListeners();
    }
  }

  // Answer selection
  void selectAnswer(String answer) {
    if (_currentAttempt == null || currentQuestion == null) return;

    _currentAttempt!.selectAnswer(currentQuestion!.id, answer);
    notifyListeners();
  }

  void clearAnswer() {
    if (_currentAttempt == null || currentQuestion == null) return;

    _currentAttempt!.selectAnswer(currentQuestion!.id, null);
    notifyListeners();
  }

  void toggleMarkForReview() {
    if (_currentAttempt == null || currentQuestion == null) return;

    _currentAttempt!.toggleMarkForReview(currentQuestion!.id);
    notifyListeners();
  }

  // Submit exam
  Future<void> submitExam() async {
    try {
      _timer?.cancel();
      _setState(ExamState.submitting);

      // Calculate results
      int correct = 0;
      int wrong = 0;
      int unanswered = 0;

      for (var question in _questions) {
        final answer = _currentAttempt!.answers[question.id];
        if (answer == null) {
          unanswered++;
        } else if (answer == question.correctAnswer) {
          correct++;
        } else {
          wrong++;
        }
      }

      // Update attempt
      _currentAttempt!.complete(
        correct: correct,
        wrong: wrong,
        unanswered: unanswered,
      );

      // Save to Supabase
      await _submitToSupabase(correct, wrong, unanswered);

      _setState(ExamState.completed);
    } catch (e) {
      _setState(ExamState.error);
      rethrow;
    }
  }

  Future<void> _submitToSupabase(int correct, int wrong, int unanswered) async {
    final timeTaken = (_exam!.durationMinutes * 60) - _remainingSeconds;

    // Insert exam attempt
    final attemptData = await SupabaseService.client
        .from('exam_attempts')
        .insert({
          'user_id': _currentAttempt!.userId,
          'exam_id': _currentAttempt!.examId,
          'attempt_number': _currentAttempt!.attemptNumber,
          'total_questions': totalQuestions,
          'correct_answers': correct,
          'wrong_answers': wrong,
          'unanswered': unanswered,
          'time_taken_seconds': timeTaken,
          'started_at': _currentAttempt!.startedAt.toIso8601String(),
          'submitted_at': _currentAttempt!.submittedAt?.toIso8601String(),
          'is_completed': true,
        })
        .select()
        .single();

    final attemptId = attemptData['id'];

    // Insert all answers
    final answersToInsert = _questions.map((q) {
      final answer = _currentAttempt!.answers[q.id];
      return {
        'attempt_id': attemptId,
        'question_id': q.id,
        'selected_answer': answer,
        'is_correct': answer == q.correctAnswer,
        'is_marked_for_review':
            _currentAttempt!.markedForReview.contains(q.id),
      };
    }).toList();

    await SupabaseService.client.from('user_answers').insert(answersToInsert);
  }

  Future<bool> _checkCanTakeExam(String userId, String examId) async {
    try {
      final response = await SupabaseService.client
          .rpc('can_take_exam', params: {
        'p_user_id': userId,
        'p_exam_id': examId,
      });

      return response as bool;
    } catch (e) {
      // If RPC fails, allow (better UX than blocking)
      return true;
    }
  }

  void _setState(ExamState newState) {
    _state = newState;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // Reset controller
  void reset() {
    _timer?.cancel();
    _state = ExamState.idle;
    _exam = null;
    _questions = [];
    _currentAttempt = null;
    _currentQuestionIndex = 0;
    _remainingSeconds = 0;
    notifyListeners();
  }
}
