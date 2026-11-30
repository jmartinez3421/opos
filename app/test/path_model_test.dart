// Tests unitaris del model de camí (illes, nodes, estats i classe actual).
// Tot és lògica pura: no cal Flutter ni persistència.

import 'package:flutter_test/flutter_test.dart';
import 'package:opos/core/models.dart';
import 'package:opos/core/path_model.dart';
import 'package:opos/core/progress.dart';
import 'package:shared_preferences/shared_preferences.dart';

Unit _unit(String id, int nLessons) {
  final lessons = <Lesson>[
    for (var i = 0; i < nLessons; i++)
      Lesson(
        id: '$id-l$i',
        unitId: id,
        order: i,
        title: '$id lliçó $i',
        minutes: 5,
        cards: const ['targeta'],
        keyPoints: const [],
        examTraps: const [],
        sources: const [],
        normFlags: const [],
        questionIds: const ['q'],
      ),
  ];
  return Unit(
    id: id,
    block: 'general',
    title: 'Tema $id',
    lessonIds: lessons.map((l) => l.id).toList(),
    reviewQuestionIds: const ['rq'],
    lessons: lessons,
    questions: const [],
  );
}

/// Marca una lliçó com a superada (5/5, 3 estrelles).
void _pass(Progress p, String lessonId) {
  p.lessons[lessonId] = LessonProgress(bestCorrect: 5, bestTotal: 5, stars: 3);
}

void main() {
  final units = [_unit('g3', 3), _unit('e4', 2)];

  group('estat inicial', () {
    test('només la primera lliçó està disponible; la resta bloquejada', () {
      final model = buildPathModel(units, Progress());
      final g3 = model.islands[0];
      expect(g3.nodes[0].state, LessonState.available);
      expect(g3.nodes[1].state, LessonState.locked);
      expect(g3.nodes[2].state, LessonState.locked);
      // El tema 2 està bloquejat (el repàs del 1 no està superat).
      expect(model.islands[1].unlocked, isFalse);
      expect(model.islands[1].nodes.every((n) => n.isLocked), isTrue);
    });

    test('la classe actual és la primera lliçó', () {
      final model = buildPathModel(units, Progress());
      expect(model.current?.lesson.id, 'g3-l0');
      expect(model.currentIsland?.unit.id, 'g3');
    });
  });

  group('completar una lliçó', () {
    test('desbloqueja la següent i mou la classe actual', () {
      final p = Progress();
      _pass(p, 'g3-l0');
      final model = buildPathModel(units, p);
      expect(model.islands[0].nodes[0].state, LessonState.completed);
      expect(model.islands[0].nodes[1].state, LessonState.available);
      expect(model.current?.lesson.id, 'g3-l1');
      // Les estrelles es conserven.
      expect(model.islands[0].nodes[0].stars, 3);
    });

    test('completar totes les lliçons d’una illa no obre la següent sense repàs', () {
      final p = Progress();
      for (var i = 0; i < 3; i++) {
        _pass(p, 'g3-l$i');
      }
      final model = buildPathModel(units, p);
      expect(model.islands[0].allLessonsFinished, isTrue);
      expect(model.islands[1].unlocked, isFalse);
      // No hi ha cap classe disponible: la porta és el repàs.
      expect(model.current, isNull);
    });

    test('aprovar el repàs obre la primera lliçó de la illa següent', () {
      final p = Progress();
      for (var i = 0; i < 3; i++) {
        _pass(p, 'g3-l$i');
      }
      p.units['g3'] = UnitProgress(reviewPassed: true);
      final model = buildPathModel(units, p);
      expect(model.islands[1].unlocked, isTrue);
      expect(model.islands[1].nodes[0].state, LessonState.available);
      expect(model.current?.lesson.id, 'e4-l0');
      expect(model.currentIsland?.unit.id, 'e4');
    });
  });

  group('acabar sense aprovar', () {
    test('acabar el test (40%) desbloqueja la següent i no marca com a dominada', () {
      final p = Progress();
      // 2/5 = 40% -> acabada però no superada.
      p.lessons['g3-l0'] = LessonProgress(bestCorrect: 2, bestTotal: 5, stars: 0);
      final model = buildPathModel(units, p);
      final n0 = model.islands[0].nodes[0];
      expect(n0.state, LessonState.completed);
      expect(n0.passed, isFalse);
      expect(n0.isMastered, isFalse);
      expect(model.islands[0].nodes[1].state, LessonState.available);
      expect(model.current?.lesson.id, 'g3-l1');
    });
  });

  group('repuntar una lliçó ja feta', () {
    test('no canvia l’estat ni treu estrelles', () {
      final p = Progress();
      _pass(p, 'g3-l0');
      final before = buildPathModel(units, p);
      // Simula que el progrés no ha canviat (repuntar no toca res si no millora).
      final after = buildPathModel(units, p);
      expect(after.islands[0].nodes[0].state, LessonState.completed);
      expect(after.islands[0].nodes[0].stars, before.islands[0].nodes[0].stars);
      expect(after.current?.lesson.id, before.current?.lesson.id);
    });
  });

  group('resumable', () {
    test('el model marca el node amb sessió a mitges', () {
      final model = buildPathModel(units, Progress(), resumable: (id) => id == 'g3-l0');
      expect(model.islands[0].nodes[0].resumable, isTrue);
      expect(model.islands[0].nodes[1].resumable, isFalse);
    });
  });

  group('node de repàs (porta entre illes)', () {
    test('bloquejat al principi', () {
      final model = buildPathModel(units, Progress());
      expect(model.islands[0].review.state, ReviewState.locked);
    });

    test('disponible quan totes les lliçons del tema estan completes', () {
      final p = Progress();
      for (var i = 0; i < 3; i++) {
        _pass(p, 'g3-l$i');
      }
      final model = buildPathModel(units, p);
      expect(model.islands[0].review.state, ReviewState.available);
      // El pas actual és el repàs, no una lliçó.
      expect(model.currentLesson, isNull);
      expect(model.currentReview?.islandIndex, 0);
      expect(model.hasCurrent, isTrue);
    });

    test('completat després d’aprovar el repàs', () {
      final p = Progress();
      for (var i = 0; i < 3; i++) {
        _pass(p, 'g3-l$i');
      }
      p.units['g3'] = UnitProgress(reviewPassed: true);
      final model = buildPathModel(units, p);
      expect(model.islands[0].review.state, ReviewState.completed);
    });

    test('completar la darrera lliçó d’un tema deixa el repàs com a pas següent', () {
      final p = Progress();
      _pass(p, 'g3-l0');
      _pass(p, 'g3-l1');
      final model = buildPathModel(units, p);
      expect(model.currentLesson?.lesson.id, 'g3-l2');
      _pass(p, 'g3-l2');
      final model2 = buildPathModel(units, p);
      expect(model2.currentLesson, isNull);
      expect(model2.currentReview?.islandIndex, 0);
    });
  });

  group('reobrir l’app (persistència)', () {
    test('el progrés desat es recupera i manté els estats', () async {
      SharedPreferences.setMockInitialValues({});
      final store = await ProgressStore.open();
      final p = Progress();
      _pass(p, 'g3-l0');
      await store.save(p);

      final reloaded = store.load();
      final model = buildPathModel(units, reloaded);
      expect(model.islands[0].nodes[0].state, LessonState.completed);
      expect(model.islands[0].nodes[1].state, LessonState.available);
      expect(model.current?.lesson.id, 'g3-l1');
    });
  });
}