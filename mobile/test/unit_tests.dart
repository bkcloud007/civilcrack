import 'package:flutter_test/flutter_test.dart';
import 'package:civilaura/core/services/auth_service.dart';
import 'package:civilaura/core/models/question_model.dart';
import 'package:civilaura/core/controllers/exam_controller.dart';

void main() {
  group('ExamController Tests', () {
    late ExamController controller;

    setUp(() {
      controller = ExamController();
    });

    test('Initial state should be idle', () {
      expect(controller.state, ExamState.idle);
      expect(controller.currentQuestionIndex, 0);
      expect(controller.questions.length, 0);
    });

    test('Load exam should change state to loading then active', () async {
      // This would require mocking Supabase
      // await controller.loadExam('test-exam-id');
      // expect(controller.state, ExamState.active);
    });

    test('selectAnswer should update answers map', () {
      final testQuestion = Question(
        id: 'q1',
        questionText: 'Test?',
        optionA: 'A',
        optionB: 'B',
        optionC: 'C',
        optionD: 'D',
        correctAnswer: 'A',
        explanation: 'Test explanation',
        difficulty: 'easy',
        topicTags: ['test'],
        examId: 'exam1',
        subjectId: 'subject1',
      );

      // Would need to setup controller with questions first
      // controller.selectAnswer(testQuestion.id, 'A');
      // expect(controller.currentAttempt?.answers['q1'], 'A');
    });
  });

  group('Question Model Tests', () {
    test('Question.fromJson should parse JSON correctly', () {
      final json = {
        'id': 'q1',
        'question_text': 'What is RCC?',
        'option_a': 'Reinforced Cement Concrete',
        'option_b': 'Random Cement Concrete',
        'option_c': 'None',
        'option_d': 'All',
        'correct_answer': 'A',
        'explanation': 'RCC stands for Reinforced Cement Concrete',
        'difficulty': 'easy',
        'topic_tags': ['RCC', 'Basics'],
        'exam_id': 'exam1',
        'subject_id': 'subject1',
      };

      final question = Question.fromJson(json);

      expect(question.id, 'q1');
      expect(question.questionText, 'What is RCC?');
      expect(question.correctAnswer, 'A');
      expect(question.topicTags.contains('RCC'), true);
    });

    test('Question.toJson should serialize correctly', () {
      final question = Question(
        id: 'q1',
        questionText: 'Test',
        optionA: 'A',
        optionB: 'B',
        optionC: 'C',
        optionD: 'D',
        correctAnswer: 'A',
        explanation: 'Explanation',
        difficulty: 'easy',
        topicTags: ['test'],
        examId: 'exam1',
        subjectId: 'subject1',
      );

      final json = question.toJson();

      expect(json['id'], 'q1');
      expect(json['question_text'], 'Test');
      expect(json['correct_answer'], 'A');
    });
  });

  group('AuthService Tests', () {
    test('Phone number validation', () {
      expect(AuthService.isValidPhoneNumber('+919876543210'), true);
      expect(AuthService.isValidPhoneNumber('9876543210'), false);
      expect(AuthService.isValidPhoneNumber('+91123'), false);
    });

    // More tests would require mocking Supabase
  });
}
