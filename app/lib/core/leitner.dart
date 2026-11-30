// Repàs espaciat (Leitner) — docs/PLAN.md §6. Lògica pura, testeable.
//
// 5 caixes amb intervals d'1, 3, 7, 14 i 30 dies. Encertar puja de caixa;
// fallar torna a la caixa 1. Una pregunta cau de la caixa si ja s'ha vist i
// la data de venciment és passada.

/// Intervals en dies per a cada caixa (índex 0 = caixa 1 ... 4 = caixa 5).
const List<int> leitnerIntervalDays = [1, 3, 7, 14, 30];

const int maxBox = 5;

/// Nova caixa després de respondre: puja un nivell si és correcte, torna a 1 si falla.
int nextBox(int currentBox, bool correct) {
  if (!correct) return 1;
  if (currentBox >= maxBox) return maxBox;
  return currentBox + 1;
}

/// Data de venciment a partir del dia actual i la caixa resultant.
DateTime nextDue(int box, DateTime now) {
  final idx = box.clamp(1, maxBox) - 1;
  final days = leitnerIntervalDays[idx];
  final d = DateTime(now.year, now.month, now.day);
  return d.add(Duration(days: days));
}

/// Una pregunta és demà si ja s'ha vist i el venciment és avui o abans.
bool isDue(DateTime due, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  return !today.isBefore(due);
}