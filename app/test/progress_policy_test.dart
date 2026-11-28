// Tests unitaris de la lògica de puntuació i desbloqueig (docs/PLAN.md §6, fase 3).

import 'package:flutter_test/flutter_test.dart';
import 'package:opos/core/progress_policy.dart';

void main() {
  group('isPassed (80%)', () {
    test('4/5 aprova', () => expect(isPassed(4, 5), isTrue));
    test('3/5 no aprova', () => expect(isPassed(3, 5), isFalse));
    test('5/5 aprova', () => expect(isPassed(5, 5), isTrue));
    test('0/0 no aprova', () => expect(isPassed(0, 0), isFalse));
    test('8/10 aprova (exact 80%)', () => expect(isPassed(8, 10), isTrue));
    test('7/10 no aprova', () => expect(isPassed(7, 10), isFalse));
  });

  group('starsFor', () {
    test('sense fallos -> 3 estrelles', () => expect(starsFor(5, 5), 3));
    test('un fallo -> 2 estrelles', () => expect(starsFor(4, 5), 2));
    test('dos fallos però aprova -> 1 estrella', () => expect(starsFor(8, 10), 1));
    test('no aprova -> 0 estrelles', () => expect(starsFor(3, 5), 0));
    test('un fallo en 10 -> 2 estrelles', () => expect(starsFor(9, 10), 2));
  });

  group('isLessonUnlocked', () {
    test('la primera lliçó sempre està desbloquejada', () {
      expect(isLessonUnlocked(0, []), isTrue);
    });
    test('la segona es desbloqueja si la primera està superada', () {
      expect(isLessonUnlocked(1, [true]), isTrue);
    });
    test('la segona no es desbloqueja si la primera no està superada', () {
      expect(isLessonUnlocked(1, [false]), isFalse);
    });
    test('la tercera depèn de la segona', () {
      expect(isLessonUnlocked(2, [true, true]), isTrue);
      expect(isLessonUnlocked(2, [true, false]), isFalse);
    });
    test('índex sense estat previ -> bloquejada', () {
      expect(isLessonUnlocked(1, []), isFalse);
    });
  });

  group('isUnitUnlocked', () {
    test('el primer tema sempre està desbloquejat', () {
      expect(isUnitUnlocked(0, []), isTrue);
    });
    test('el segon tema es desbloqueja si el repàs del primer està superat', () {
      expect(isUnitUnlocked(1, [true]), isTrue);
      expect(isUnitUnlocked(1, [false]), isFalse);
    });
    test('el tercer depèn del repàs del segon', () {
      expect(isUnitUnlocked(2, [true, true]), isTrue);
      expect(isUnitUnlocked(2, [true, false]), isFalse);
    });
  });
}