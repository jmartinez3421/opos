// Estat global de l'app (fase 3): combina el contingut carregat i el progrés,
// i exposa les operacions de gamificació. ChangeNotifier senzill; Riverpod
// s'incorporarà més endavant sense canviar la lògica.

import 'package:flutter/foundation.dart';
import 'content_repository.dart';
import 'models.dart';
import 'progress.dart';
import 'progress_policy.dart';

class AppState extends ChangeNotifier {
  AppState({required this.repo, required this.progress, this.store});
  final ContentRepository repo;
  Progress progress;
  final ProgressStore? store;

  Future<void> _persist() async {
    await store?.save(progress);
  }

  bool loaded = false;
  bool loading = false;

  Future<void> load() async {
    if (loaded || loading) return;
    loading = true;
    notifyListeners();
    await repo.loadAll();
    loaded = true;
    loading = false;
    notifyListeners();
  }

  List<Unit> get units => repo.units;

  LessonProgress lp(String lessonId) => progress.lesson(lessonId);

  bool lessonPassed(String lessonId) => lp(lessonId).passed;

  int stars(String lessonId) => lp(lessonId).stars;

  /// Índex de desbloqueig de les lliçons d'un tema.
  bool lessonUnlocked(Unit u, int index) {
    final prev = u.lessons
        .take(index)
        .map((l) => progress.lessons[l.id]?.passed ?? false)
        .toList();
    return isLessonUnlocked(index, prev);
  }

  bool unitUnlocked(int unitIndex) {
    final prev = units
        .take(unitIndex)
        .map((u) => progress.units[u.id]?.reviewPassed ?? false)
        .toList();
    return isUnitUnlocked(unitIndex, prev);
  }

  /// Registra el resultat d'una lliçó i retorna les estrelles obtingudes.
  Future<int> completeLesson(Lesson lesson, int correct, int total) async {
    final lp = progress.lesson(lesson.id);
    lp.attempts++;
    if (correct > lp.bestCorrect || lp.bestTotal == 0) {
      lp.bestCorrect = correct;
      lp.bestTotal = total;
    }
    final stars = starsFor(correct, total);
    if (stars > lp.stars) lp.stars = stars;
    lp.completedAt ??= DateTime.now().toIso8601String();
    progress.xp += correct * 10 + stars * 5;
    notifyListeners();
    await _persist();
    return stars;
  }

  /// Registra el resultat del repàs de fi de tema; desbloqueja el tema següent.
  Future<bool> completeReview(Unit unit, int correct, int total) async {
    final up = progress.unit(unit.id);
    up.reviewBest = correct;
    final passed = isPassed(correct, total);
    if (passed) up.reviewPassed = true;
    progress.xp += correct * 10;
    notifyListeners();
    await _persist();
    return passed;
  }
}