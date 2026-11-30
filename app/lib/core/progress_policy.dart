// Lògica pura de puntuació i desbloqueig (docs/PLAN.md §6). Sense Flutter ni
// persistència: així es pot testejar de forma unitària.

/// Aprova un minitest amb el 80% o més d'encerts.
const double passThreshold = 0.8;

/// Resultat d'un minitest o repàs.
class QuizOutcome {
  const QuizOutcome({required this.stars, required this.passed, required this.correct, required this.total});
  final int stars;
  final bool passed;
  final int correct;
  final int total;
}

bool isPassed(int correct, int total) {
  if (total <= 0) return false;
  return correct / total >= passThreshold;
}

/// Estrelles: 3 sense fallos, 2 amb un fallo, 1 si aprova amb més d'un fallo, 0 si no aprova.
int starsFor(int correct, int total) {
  if (!isPassed(correct, total)) return 0;
  final fails = total - correct;
  if (fails == 0) return 3;
  if (fails == 1) return 2;
  return 1;
}

/// Una lliçó està desbloquejada si és la primera del tema o si l'anterior està superada.
/// `passedBefore` és la llista d'estats (superada o no) de les lliçons anteriors del tema.
bool isLessonUnlocked(int index, List<bool> previousPassed) {
  if (index == 0) return true;
  if (index - 1 >= previousPassed.length) return false;
  return previousPassed[index - 1];
}

/// Un tema està desbloquejat si és el primer o si el tema anterior té el repàs superat.
bool isUnitUnlocked(int unitIndex, List<bool> previousUnitReviewPassed) {
  if (unitIndex == 0) return true;
  if (unitIndex - 1 >= previousUnitReviewPassed.length) return false;
  return previousUnitReviewPassed[unitIndex - 1];
}