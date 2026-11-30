// Tests unitaris del repàs espaciat (Leitner) — docs/PLAN.md §6.

import 'package:flutter_test/flutter_test.dart';
import 'package:opos/core/leitner.dart';

void main() {
  group('nextBox', () {
    test('encertar puja de caixa', () {
      expect(nextBox(1, true), 2);
      expect(nextBox(2, true), 3);
      expect(nextBox(4, true), 5);
    });
    test('encertar a la caixa 5 es manté', () => expect(nextBox(5, true), 5));
    test('fallar torna a la caixa 1', () {
      expect(nextBox(3, false), 1);
      expect(nextBox(5, false), 1);
    });
  });

  group('nextDue', () {
    test('caixa 1 -> 1 dia', () {
      final now = DateTime(2026, 11, 30, 15, 30);
      expect(nextDue(1, now), DateTime(2026, 12, 1));
    });
    test('caixa 2 -> 3 dies', () {
      final now = DateTime(2026, 11, 30);
      expect(nextDue(2, now), DateTime(2026, 12, 3));
    });
    test('caixa 5 -> 30 dies', () {
      final now = DateTime(2026, 11, 30);
      expect(nextDue(5, now), DateTime(2026, 12, 30));
    });
  });

  group('isDue', () {
    final due = DateTime(2026, 11, 30);
    test('avui és vencuda', () => expect(isDue(due, DateTime(2026, 11, 30, 23, 59)), isTrue));
    test('demà no és vencuda', () => expect(isDue(DateTime(2026, 12, 1), DateTime(2026, 11, 30)), isFalse));
    test('abans no és vencuda', () => expect(isDue(due, DateTime(2026, 11, 29)), isFalse));
  });
}