import 'package:hive/hive.dart';

part 'question_model.g.dart';

@HiveType(typeId: 0)
class Question extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String examId;

  @HiveField(2)
  final String questionText;

  @HiveField(3)
  final String? questionImageUrl;

  @HiveField(4)
  final String optionA;

  @HiveField(5)
  final String optionB;

  @HiveField(6)
  final String optionC;

  @HiveField(7)
  final String optionD;

  @HiveField(8)
  final String correctAnswer;

  @HiveField(9)
  final String? explanation;

  @HiveField(10)
  final String? explanationImageUrl;

  @HiveField(11)
  final String difficulty;

  @HiveField(12)
  final int orderIndex;

  Question({
    required this.id,
    required this.examId,
    required this.questionText,
    this.questionImageUrl,
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
    required this.correctAnswer,
    this.explanation,
    this.explanationImageUrl,
    required this.difficulty,
    required this.orderIndex,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'],
      examId: json['exam_id'],
      questionText: json['question_text'],
      questionImageUrl: json['question_image_url'],
      optionA: json['option_a'],
      optionB: json['option_b'],
      optionC: json['option_c'],
      optionD: json['option_d'],
      correctAnswer: json['correct_answer'],
      explanation: json['explanation'],
      explanationImageUrl: json['explanation_image_url'],
      difficulty: json['difficulty'] ?? 'medium',
      orderIndex: json['order_index'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'exam_id': examId,
      'question_text': questionText,
      'question_image_url': questionImageUrl,
      'option_a': optionA,
      'option_b': optionB,
      'option_c': optionC,
      'option_d': optionD,
      'correct_answer': correctAnswer,
      'explanation': explanation,
      'explanation_image_url': explanationImageUrl,
      'difficulty': difficulty,
      'order_index': orderIndex,
    };
  }
}

@HiveType(typeId: 1)
class Exam extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String? description;

  @HiveField(3)
  final int durationMinutes;

  @HiveField(4)
  final int totalQuestions;

  @HiveField(5)
  final int maxAttempts;

  @HiveField(6)
  final String difficulty;

  @HiveField(7)
  final bool isPremium;

  @HiveField(8)
  final bool isDailyChallenge;

  @HiveField(9)
  final List<String> questionIds; // References to Question objects

  Exam({
    required this.id,
    required this.title,
    this.description,
    required this.durationMinutes,
    required this.totalQuestions,
    required this.maxAttempts,
    required this.difficulty,
    required this.isPremium,
    required this.isDailyChallenge,
    required this.questionIds,
  });

  factory Exam.fromJson(Map<String, dynamic> json) {
    return Exam(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      durationMinutes: json['duration_minutes'],
      totalQuestions: json['total_questions'],
      maxAttempts: json['max_attempts'] ?? 1,
      difficulty: json['difficulty'] ?? 'medium',
      isPremium: json['is_premium'] ?? false,
      isDailyChallenge: json['is_daily_challenge'] ?? false,
      questionIds: [],
    );
  }
}

@HiveType(typeId: 2)
class ExamAttempt extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final String examId;

  @HiveField(3)
  final int attemptNumber;

  @HiveField(4)
  final Map<String, String?> answers; // questionId -> selectedAnswer

  @HiveField(5)
  final Set<String> markedForReview;

  @HiveField(6)
  final DateTime startedAt;

  @HiveField(7)
  DateTime? submittedAt;

  @HiveField(8)
  bool isCompleted;

  @HiveField(9)
  int? score;

  @HiveField(10)
  int? correctAnswers;

  @HiveField(11)
  int? wrongAnswers;

  @HiveField(12)
  int? unanswered;

  ExamAttempt({
    required this.id,
    required this.userId,
    required this.examId,
    required this.attemptNumber,
    required this.answers,
    required this.markedForReview,
    required this.startedAt,
    this.submittedAt,
    this.isCompleted = false,
    this.score,
    this.correctAnswers,
    this.wrongAnswers,
    this.unanswered,
  });

  factory Exam Attempt.create({
    required String userId,
    required String examId,
    required int attemptNumber,
    required List<String> questionIds,
  }) {
    return ExamAttempt(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      examId: examId,
      attemptNumber: attemptNumber,
      answers: {for (var qid in questionIds) qid: null},
      markedForReview: {},
      startedAt: DateTime.now(),
    );
  }

  void selectAnswer(String questionId, String answer) {
    answers[questionId] = answer;
    save();
  }

  void toggleMarkForReview(String questionId) {
    if (markedForReview.contains(questionId)) {
      markedForReview.remove(questionId);
    } else {
      markedForReview.add(questionId);
    }
    save();
  }

  void complete({
    required int correct,
    required int wrong,
    required int unanswered,
  }) {
    isCompleted = true;
    submittedAt = DateTime.now();
    correctAnswers = correct;
    wrongAnswers = wrong;
    this.unanswered = unanswered;
    score = ((correct / answers.length) * 100).round();
    save();
  }
}

@HiveType(typeId: 3)
class UserProfile extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String phoneNumber;

  @HiveField(2)
  final String name;

  @HiveField(3)
  final String? email;

  @HiveField(4)
  final String subscriptionTier;

  @HiveField(5)
  final DateTime? subscriptionExpiresAt;

  @HiveField(6)
  final String referralCode;

  @HiveField(7)
  int currentStreak;

  @HiveField(8)
  int longestStreak;

  @HiveField(9)
  DateTime lastActiveDate;

  @HiveField(10)
  int xpPoints;

  UserProfile({
    required this.id,
    required this.phoneNumber,
    required this.name,
    this.email,
    required this.subscriptionTier,
    this.subscriptionExpiresAt,
    required this.referralCode,
    this.currentStreak = 0,
    this.longestStreak = 0,
    required this.lastActiveDate,
    this.xpPoints = 0,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'],
      phoneNumber: json['phone_number'],
      name: json['name'],
      email: json['email'],
      subscriptionTier: json['subscription_tier'] ?? 'free',
      subscriptionExpiresAt: json['subscription_expires_at'] != null
          ? DateTime.parse(json['subscription_expires_at'])
          : null,
      referralCode: json['referral_code'],
      currentStreak: 0,
      longestStreak: 0,
      lastActiveDate: DateTime.now(),
      xpPoints: 0,
    );
  }

  bool get isPremium => subscriptionTier == 'premium';
  bool get isPro => subscriptionTier == 'pro';
  bool get isFree => subscriptionTier == 'free';

  bool get isSubscriptionActive {
    if (subscriptionExpiresAt == null) return false;
    return DateTime.now().isBefore(subscriptionExpiresAt!);
  }
}
