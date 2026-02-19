import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/question_model.dart';

class HiveService {
  static const String _encryptionKeyName = 'hive_encryption_key';
  static const _secureStorage = FlutterSecureStorage();

  static late Box<Question> questionsBox;
  static late Box<Exam> examsBox;
  static late Box<ExamAttempt> attemptsBox;
  static late Box<UserProfile> profileBox;

  static Future<void> initialize() async {
    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(QuestionAdapter());
    Hive.registerAdapter(ExamAdapter());
    Hive.registerAdapter(ExamAttemptAdapter());
    Hive.registerAdapter(UserProfileAdapter());

    // Get or create encryption key
    var encryptionKey = await _secureStorage.read(key: _encryptionKeyName);
    if (encryptionKey == null) {
      final key = Hive.generateSecureKey();
      await _secureStorage.write(
        key: _encryptionKeyName,
        value: base64UrlEncode(key),
      );
      encryptionKey = base64UrlEncode(key);
    }

    final key = base64Url.decode(encryptionKey);
    final encryptionCipher = HiveAesCipher(key);

    // Open encrypted boxes
    questionsBox = await Hive.openBox<Question>(
      'questions',
      encryptionCipher: encryptionCipher,
    );

    examsBox = await Hive.openBox<Exam>(
      'exams',
      encryptionCipher: encryptionCipher,
    );

    attemptsBox = await Hive.openBox<ExamAttempt>(
      'attempts',
      encryptionCipher: encryptionCipher,
    );

    profileBox = await Hive.openBox<UserProfile>(
      'profile',
      encryptionCipher: encryptionCipher,
    );
  }

  // Question methods
  static Future<void> saveQuestions(List<Question> questions) async {
    for (var question in questions) {
      await questionsBox.put(question.id, question);
    }
  }

  static Question? getQuestion(String id) {
    return questionsBox.get(id);
  }

  static List<Question> getQuestionsForExam(String examId) {
    return questionsBox.values
        .where((q) => q.examId == examId)
        .toList()
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
  }

  // Exam methods
  static Future<void> saveExam(Exam exam) async {
    await examsBox.put(exam.id, exam);
  }

  static Exam? getExam(String id) {
    return examsBox.get(id);
  }

  static List<Exam> getAllExams() {
    return examsBox.values.toList();
  }

  static List<Exam> getAvailableExams({bool premiumOnly = false}) {
    return examsBox.values
        .where((e) => premiumOnly ? e.isPremium : !e.isPremium)
        .toList();
  }

  static Exam? getDailyChallenge() {
    return examsBox.values.firstWhere(
      (e) => e.isDailyChallenge,
      orElse: () => null as Exam,
    );
  }

  // Exam Attempt methods
  static Future<void> saveAttempt(ExamAttempt attempt) async {
    await attemptsBox.put(attempt.id, attempt);
  }

  static ExamAttempt? getAttempt(String id) {
    return attemptsBox.get(id);
  }

  static List<ExamAttempt> getAttemptsForExam(String examId) {
    return attemptsBox.values
        .where((a) => a.examId == examId)
        .toList()
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
  }

  static int getAttemptCount(String userId, String examId) {
    return attemptsBox.values
        .where((a) => a.userId == userId && a.examId == examId && a.isCompleted)
        .length;
  }

  // Profile methods
  static Future<void> saveProfile(UserProfile profile) async {
    await profileBox.put('current_user', profile);
  }

  static UserProfile? getCurrentProfile() {
    return profileBox.get('current_user');
  }

  static Future<void> clearAllData() async {
    await questionsBox.clear();
    await examsBox.clear();
    await attemptsBox.clear();
    await profileBox.clear();
  }
}
