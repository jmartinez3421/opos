// Model de camí pur (sense Flutter ni persistència) per poder testejar-lo de
// forma unitària. A partir de les unitats ordenades i del progrés construeix:
//  - les illes (una per tema) amb els seus nodes (una per lliçó),
//  - un node de repàs per tema (la "porta" al tema següent),
//  - quina és la classe/pas actual (el primer pas disponible del camí).
//
// Regla d'estat, simple i única (docs/PLAN.md §6):
//  - La primera lliçó del tema 1 sempre està disponible.
//  - Una lliçó està completada si l'usuari va acabar el test i va arribar a la
//    pantalla final (és a dir, està superada: >= 80%).
//  - Una lliçó està disponible si és la primera del camí o si l'anterior està
//    completada (i el tema està desbloquejat).
//  - La resta està bloquejada.
//  - El repàs de fi de tema és un pas més: disponible quan totes les lliçons del
//    tema estan completes; en aprovar-lo s'obre el tema següent.

import 'models.dart';
import 'progress.dart';
import 'progress_policy.dart';

/// Estat d'un node de lliçó.
enum LessonState { locked, available, completed }

/// Estat del node de repàs d'un tema.
enum ReviewState { locked, available, completed }

/// Un node del camí: una lliçó dins del seu tema.
class LessonNode {
  const LessonNode({
    required this.unit,
    required this.lesson,
    required this.indexInUnit,
    required this.state,
    required this.stars,
    required this.bestCorrect,
    required this.bestTotal,
    required this.passed,
    this.resumable = false,
  });

  final Unit unit;
  final Lesson lesson;
  final int indexInUnit;
  final LessonState state;
  final int stars;
  final int bestCorrect;
  final int bestTotal;

  /// Si la lliçó està superada (>= 80%). Una lliçó acabada però no superada es
  /// mostra amb un altre color (no està al 100%).
  final bool passed;
  final bool resumable;

  bool get isLocked => state == LessonState.locked;
  bool get isAvailable => state == LessonState.available;
  bool get isCompleted => state == LessonState.completed;
  bool get isMastered => isCompleted && passed;
  double get progress => bestTotal > 0 ? bestCorrect / bestTotal : 0.0;
}

/// Node de repàs de fi de tema (la porta al tema següent).
class ReviewNode {
  const ReviewNode({required this.unit, required this.islandIndex, required this.state});
  final Unit unit;
  final int islandIndex;
  final ReviewState state;

  bool get isLocked => state == ReviewState.locked;
  bool get isAvailable => state == ReviewState.available;
  bool get isCompleted => state == ReviewState.completed;
}

/// Una illa del camí: un tema amb els seus nodes i el node de repàs.
class Island {
  const Island({
    required this.unit,
    required this.index,
    required this.unlocked,
    required this.reviewPassed,
    required this.allLessonsFinished,
    required this.nodes,
    required this.review,
  });

  final Unit unit;
  final int index;
  final bool unlocked;
  final bool reviewPassed;
  final bool allLessonsFinished;
  final List<LessonNode> nodes;
  final ReviewNode review;

  int get completedCount => nodes.where((n) => n.isCompleted).length;
  int get total => nodes.length;
}

/// El camí sencer.
class PathModel {
  const PathModel({
    required this.islands,
    required this.currentLesson,
    required this.currentReview,
  });

  final List<Island> islands;

  /// Classe actual (primer node de lliçó disponible), si n'hi ha.
  final LessonNode? currentLesson;

  /// Pas de repàs actual (si el següent pas és un repàs i no una lliçó).
  final ReviewNode? currentReview;

  /// La lliçó actual (compatibilitat amb codi antic).
  LessonNode? get current => currentLesson;

  bool get hasCurrent => currentLesson != null || currentReview != null;

  int get totalLessons => islands.fold(0, (a, i) => a + i.total);
  int get completedLessons => islands.fold(0, (a, i) => a + i.completedCount);

  Island? get currentIsland {
    final cl = currentLesson;
    if (cl != null) {
      for (final i in islands) {
        if (i.nodes.contains(cl)) return i;
      }
    }
    final cr = currentReview;
    if (cr != null) {
      for (final i in islands) {
        if (i.index == cr.islandIndex) return i;
      }
    }
    return null;
  }
}

/// Construeix el [PathModel] a partir de les unitats (ordenades) i el progrés.
PathModel buildPathModel(
  List<Unit> units,
  Progress progress, {
  bool Function(String lessonId)? resumable,
}) {
  final islands = <Island>[];
  LessonNode? currentLesson;
  ReviewNode? currentReview;

  for (var i = 0; i < units.length; i++) {
    final u = units[i];
    final prevUnitReview = <bool>[
      for (var k = 0; k < i; k++) progress.units[units[k].id]?.reviewPassed ?? false,
    ];
    final unlocked = isUnitUnlocked(i, prevUnitReview);

    final nodes = <LessonNode>[];
    final prevLessonFinished = <bool>[];
    for (var j = 0; j < u.lessons.length; j++) {
      final l = u.lessons[j];
      final lp = progress.lessons[l.id];
      final finished = lp?.finished ?? false;
      final passed = lp?.passed ?? false;
      // La primera lliçó del camí (índex 0 del tema 0) sempre està disponible.
      final lessonUnlocked = unlocked && isLessonUnlocked(j, prevLessonFinished);
      // Acabar el test (encara que no es superi) desbloqueja la següent.
      final state = finished
          ? LessonState.completed
          : (lessonUnlocked ? LessonState.available : LessonState.locked);
      final node = LessonNode(
        unit: u,
        lesson: l,
        indexInUnit: j,
        state: state,
        stars: lp?.stars ?? 0,
        bestCorrect: lp?.bestCorrect ?? 0,
        bestTotal: lp?.bestTotal ?? 0,
        passed: passed,
        resumable: resumable?.call(l.id) ?? false,
      );
      nodes.add(node);
      if (currentLesson == null && state == LessonState.available) currentLesson = node;
      prevLessonFinished.add(finished);
    }

    final allLessonsFinished = nodes.isNotEmpty && nodes.every((n) => n.isCompleted);
    final reviewPassed = progress.units[u.id]?.reviewPassed ?? false;
    final reviewState = !unlocked
        ? ReviewState.locked
        : (reviewPassed
            ? ReviewState.completed
            : (allLessonsFinished ? ReviewState.available : ReviewState.locked));
    final review = ReviewNode(unit: u, islandIndex: i, state: reviewState);

    islands.add(Island(
      unit: u,
      index: i,
      unlocked: unlocked,
      reviewPassed: reviewPassed,
      allLessonsFinished: allLessonsFinished,
      nodes: nodes,
      review: review,
    ));

    // Si no hi havia classe actual i el pas següent és el repàs, és aquest.
    if (currentLesson == null && currentReview == null && reviewState == ReviewState.available) {
      currentReview = review;
    }
  }

  return PathModel(islands: islands, currentLesson: currentLesson, currentReview: currentReview);
}