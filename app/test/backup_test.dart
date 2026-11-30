import 'package:flutter_test/flutter_test.dart';
import 'package:opos/core/app_state.dart';
import 'package:opos/core/content_repository.dart';
import 'package:opos/core/progress.dart';

void main() {
  group('copia de seguretat', () {
    AppState build(Progress p) => AppState(repo: ContentRepository(), progress: p);

    test('exporta i importa el progrés (anada i tornada)', () async {
      final p = Progress()
        ..xp = 120
        ..streakCurrent = 3;
      p.lessons['g1-l01'] = LessonProgress(bestCorrect: 5, bestTotal: 5, stars: 3, attempts: 2);
      final a = build(p);

      final json = a.exportProgress();
      final b = build(Progress());
      final ok = await b.importProgress(json);

      expect(ok, isTrue);
      expect(b.progress.xp, 120);
      expect(b.progress.streakCurrent, 3);
      expect(b.progress.lessons['g1-l01']?.stars, 3);
      expect(b.progress.lessons['g1-l01']?.bestTotal, 5);
    });

    test('importació d\'un JSON no vàlid retorna false', () async {
      final b = build(Progress());
      expect(await b.importProgress(' això no és JSON '), isFalse);
    });

    test('importació d\'un esquema incompatible retorna false', () async {
      final b = build(Progress());
      final incompatible = '{"app":"opos","data":{"schemaVersion":999}}';
      expect(await b.importProgress(incompatible), isFalse);
    });
  });
}