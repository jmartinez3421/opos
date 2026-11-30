// Tests de la persistència de la sessió de classe (sortir i retomar).

import 'package:flutter_test/flutter_test.dart';
import 'package:opos/core/progress.dart';

void main() {
  group('ClassSession JSON', () {
    test('round-trip preserva l\'estat', () {
      final s = ClassSession(
        lessonId: 'g3-l01',
        cardIndex: 2,
        answers: [1, null, 0],
        qIndex: 1,
        phase: 'test',
        retryQuestionIds: ['g3-l01-q1'],
      );
      final back = ClassSession.fromJson(s.toJson());
      expect(back.lessonId, 'g3-l01');
      expect(back.cardIndex, 2);
      expect(back.answers, [1, null, 0]);
      expect(back.qIndex, 1);
      expect(back.phase, 'test');
      expect(back.retryQuestionIds, ['g3-l01-q1']);
      expect(back.answeredCount, 2);
      expect(back.totalQuestions, 3);
    });

    test('Progress round-trip conserva les sessions', () {
      final p = Progress();
      p.sessions['g3-l01'] = ClassSession(lessonId: 'g3-l01', cardIndex: 1, answers: [0, 1]);
      final back = Progress.fromJson(p.toJson());
      expect(back.sessions.containsKey('g3-l01'), isTrue);
      expect(back.sessions['g3-l01']!.cardIndex, 1);
      expect(back.sessions['g3-l01']!.answers, [0, 1]);
    });
  });
}