import 'package:flutter_test/flutter_test.dart';
import 'package:opos/core/exam_models.dart';

ExamQuestion _q(int n, String correct) => ExamQuestion(
      n: n,
      reserve: false,
      text: 'Pregunta $n',
      options: const {'a': 'A', 'b': 'B', 'c': 'C', 'd': 'D'},
      correct: correct,
    );

void main() {
  group('computeExamResult', () {
    final questions = [_q(1, 'a'), _q(2, 'b'), _q(3, 'c'), _q(4, 'd')];

    test('compta encerts, errors i blancs', () {
      final r = computeExamResult(questions, ['a', 'x', null, 'd'], ExamConfig.provisional);
      expect(r.correct, 2); // 1 i 4
      expect(r.wrong, 1); // 2
      expect(r.blank, 1); // 3
      expect(r.total, 4);
    });

    test('aplica la penalització per error', () {
      final cfg = const ExamConfig(penaltyPerWrong: 0.5, passRatio: 0.5);
      final r = computeExamResult(questions, ['a', 'x', 'c', 'd'], cfg);
      // 3 encerts - 0.5 per 1 error = 2.5
      expect(r.rawScore, 2.5);
      expect(r.passed, isTrue); // 3/4 = 0.75 >= 0.5
    });

    test('no aprova per sota del llindar', () {
      final cfg = const ExamConfig(passRatio: 0.5);
      final r = computeExamResult(questions, ['a', 'x', 'x', 'x'], cfg);
      expect(r.correct, 1);
      expect(r.passed, isFalse); // 1/4 = 0.25
    });

    test('resposta buida (null) no compta com a encert ni error', () {
      final r = computeExamResult(questions, [null, null, null, null], ExamConfig.provisional);
      expect(r.correct, 0);
      expect(r.wrong, 0);
      expect(r.blank, 4);
      expect(r.rawScore, 0);
    });
  });
}