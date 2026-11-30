// Estat global de l'app (fases 3–4): contingut + progrés + gamificació.
// ChangeNotifier senzill; Riverpod s'incorporarà més endavant.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'content_repository.dart';
import 'exam_models.dart';
import 'exam_repository.dart';
import 'leitner.dart';
import 'models.dart';
import 'path_model.dart';
import 'progress.dart';
import 'progress_policy.dart';

class AppState extends ChangeNotifier {
  AppState({required this.repo, required this.progress, this.store, ExamRepository? examRepo})
      : examRepo = examRepo ?? ExamRepository();
  final ContentRepository repo;
  final ExamRepository examRepo;
  Progress progress;
  final ProgressStore? store;

  bool loaded = false;
  bool loading = false;

  Future<void> _persist() async => store?.save(progress);

  Future<void> load() async {
    if (loaded || loading) return;
    loading = true;
    notifyListeners();
    await repo.loadAll();
    await examRepo.loadAll();
    loaded = true;
    loading = false;
    notifyListeners();
  }

  List<Unit> get units => repo.units;
  List<Exam> get exams => examRepo.exams;

  /// El camí complet (illes + nodes + classe actual), calculat a partir del
  /// progrés. És la font única d'estat per a la pantalla del camí.
  PathModel get path => buildPathModel(units, progress, resumable: hasResumable);

  /// Lliçó que s'acaba de desbloquejar i que la pantalla del camí ha d'il·luminar
  /// en tornar (animació de desbloqueig). Es consumeix una sola vegada.
  String? pendingUnlockLessonId;

  /// Retorna i esborra la lliçó pendent d'il·luminar.
  String? consumePendingUnlock() {
    final id = pendingUnlockLessonId;
    pendingUnlockLessonId = null;
    return id;
  }

  /// Id de la lliçó següent dins del mateix tema (o null si és l'última).
  String? _nextLessonId(String lessonId) {
    for (final u in units) {
      final idx = u.lessons.indexWhere((l) => l.id == lessonId);
      if (idx >= 0 && idx + 1 < u.lessons.length) return u.lessons[idx + 1].id;
    }
    return null;
  }

  LessonProgress lp(String lessonId) => progress.lesson(lessonId);
  bool lessonPassed(String lessonId) => lp(lessonId).passed;
  int stars(String lessonId) => lp(lessonId).stars;

  bool lessonUnlocked(Unit u, int index) {
    final prev = u.lessons.take(index).map((l) => progress.lessons[l.id]?.finished ?? false).toList();
    return isLessonUnlocked(index, prev);
  }

  bool unitUnlocked(int unitIndex) {
    final prev = units.take(unitIndex).map((u) => progress.units[u.id]?.reviewPassed ?? false).toList();
    return isUnitUnlocked(unitIndex, prev);
  }

  /// Lliçó següent dins del mateix tema (o null si és l'última).
  Lesson? nextLesson(Unit u, Lesson l) {
    final idx = u.lessons.indexWhere((x) => x.id == l.id);
    if (idx >= 0 && idx + 1 < u.lessons.length) return u.lessons[idx + 1];
    return null;
  }

  // ---- Sessió de classe (per sortir i retomar) ----

  ClassSession? session(String lessonId) => progress.sessions[lessonId];

  bool hasResumable(String lessonId) {
    final s = progress.sessions[lessonId];
    if (s == null || s.finished) return false;
    if (s.phase != 'reading' && s.phase != 'test') return false;
    return s.cardIndex > 0 || s.answeredCount > 0 || s.qIndex > 0;
  }

  /// Obté la sessió existent (si és vàlida) o en crea una de nova.
  ClassSession startOrResume(Lesson lesson, int nQuestions) {
    final existing = progress.sessions[lesson.id];
    if (existing != null && !existing.finished && existing.answers.length == nQuestions) {
      return existing;
    }
    final s = ClassSession(lessonId: lesson.id, answers: List<int?>.filled(nQuestions, null));
    progress.sessions[lesson.id] = s;
    return s;
  }

  Future<void> saveSession(ClassSession s) async {
    progress.sessions[s.lessonId] = s;
    notifyListeners();
    await _persist();
  }

  Future<void> clearSession(String lessonId) async {
    progress.sessions.remove(lessonId);
    notifyListeners();
    await _persist();
  }

  // ---- Gamificació ----

  void _applyLeitner(String questionId, bool ok) {
    final qp = progress.question(questionId);
    qp.seen++;
    if (!ok) qp.wrong++;
    qp.box = nextBox(qp.box, ok);
    qp.due = nextDue(qp.box, DateTime.now()).toIso8601String();
  }

  int _dayDiff(DateTime a, DateTime b) {
    final da = DateTime(a.year, a.month, a.day);
    final db = DateTime(b.year, b.month, b.day);
    return db.difference(da).inDays;
  }

  void _touchStreak() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day).toIso8601String();
    if (progress.streakLastDay != null) {
      final last = DateTime.tryParse(progress.streakLastDay!);
      if (last != null && DateTime(last.year, last.month, last.day).toIso8601String() == today) return;
      final gap = _dayDiff(last!, now);
      // 1 = dia seguit; 2 = dia de gràcia; altre = es trenca.
      progress.streakCurrent = (gap == 1 || gap == 2) ? progress.streakCurrent + 1 : 1;
    } else {
      progress.streakCurrent = 1;
    }
    progress.streakLastDay = now.toIso8601String();
    if (progress.streakCurrent > progress.streakBest) progress.streakBest = progress.streakCurrent;
  }

  int _count(List<bool> r) => r.where((e) => e).length;

  /// Completa una lliçó: actualitza lliçó, caixes, racha i XP. Retorna l'estat del minitest.
  Future<QuizOutcome> completeLesson(Lesson lesson, List<Question> questions, List<bool> results) async {
    final correct = _count(results);
    final total = results.length;
    final lp = progress.lesson(lesson.id);
    lp.attempts++;
    if (correct > lp.bestCorrect || lp.bestTotal == 0) {
      lp.bestCorrect = correct;
      lp.bestTotal = total;
    }
    final stars = starsFor(correct, total);
    if (stars > lp.stars) lp.stars = stars;
    lp.completedAt ??= DateTime.now().toIso8601String();
    for (var i = 0; i < questions.length && i < results.length; i++) {
      _applyLeitner(questions[i].id, results[i]);
    }
    _touchStreak();
    progress.xp += correct * 10 + stars * 5;
    // En acabar el test (s'hagi superat o no), la lliçó següent queda
    // desbloquejada: la marca perquè el camí l'il·lumini en tornar.
    final nextId = _nextLessonId(lesson.id);
    if (nextId != null && !(progress.lessons[nextId]?.finished ?? false)) {
      pendingUnlockLessonId = nextId;
    }
    notifyListeners();
    await _persist();
    return QuizOutcome(stars: stars, passed: isPassed(correct, total), correct: correct, total: total);
  }

  /// Completa el repàs de fi de tema: desbloqueja el tema següent si s'aprova.
  Future<QuizOutcome> completeReview(Unit unit, List<Question> questions, List<bool> results) async {
    final correct = _count(results);
    final total = results.length;
    final up = progress.unit(unit.id);
    up.reviewBest = correct;
    final passed = isPassed(correct, total);
    if (passed) up.reviewPassed = true;
    for (var i = 0; i < questions.length && i < results.length; i++) {
      _applyLeitner(questions[i].id, results[i]);
    }
    _touchStreak();
    progress.xp += correct * 10;
    notifyListeners();
    await _persist();
    return QuizOutcome(stars: 0, passed: passed, correct: correct, total: total);
  }

  /// Reintenta només les preguntes fallades: actualitza caixes, racha i XP.
  Future<QuizOutcome> completeRetry(List<Question> questions, List<bool> results) async {
    final correct = _count(results);
    final total = results.length;
    for (var i = 0; i < questions.length && i < results.length; i++) {
      _applyLeitner(questions[i].id, results[i]);
    }
    _touchStreak();
    progress.xp += correct * 10;
    notifyListeners();
    await _persist();
    return QuizOutcome(stars: 0, passed: isPassed(correct, total), correct: correct, total: total);
  }

  /// Completa una sessió de repàs espaciat (actualitza caixes, racha i XP).
  Future<QuizOutcome> completeReviewSession(List<Question> questions, List<bool> results) async {
    final correct = _count(results);
    final total = results.length;
    for (var i = 0; i < questions.length && i < results.length; i++) {
      _applyLeitner(questions[i].id, results[i]);
    }
    _touchStreak();
    progress.xp += correct * 10;
    notifyListeners();
    await _persist();
    return QuizOutcome(stars: 0, passed: isPassed(correct, total), correct: correct, total: total);
  }

  // ---- Repàs espaciat ----

  /// Preguntes que vencen avui (o abans), ordenades per caixa i venciment.
  List<Question> dueQuestions(DateTime now, {int limit = 20}) {
    final all = <Question>[];
    for (final u in units) {
      all.addAll(u.questions);
    }
    final due = all.where((q) {
      final qp = progress.questions[q.id];
      return qp != null && qp.seen > 0 && isDue(DateTime.tryParse(qp.due) ?? now, now);
    }).toList();
    due.sort((a, b) {
      final qa = progress.questions[a.id]!;
      final qb = progress.questions[b.id]!;
      final byBox = qa.box.compareTo(qb.box);
      if (byBox != 0) return byBox;
      return qa.due.compareTo(qb.due);
    });
    return due.take(limit).toList();
  }

  int get dueCount => dueQuestions(DateTime.now(), limit: 1000).length;

  // ---- Estadístiques ----

  /// Domini d'un tema: % de lliçons superades.
  double unitMastery(Unit u) {
    if (u.lessons.isEmpty) return 0;
    final passed = u.lessons.where((l) => lessonPassed(l.id)).length;
    return passed / u.lessons.length;
  }

  /// Preguntes fallides (wrong > 0) d'un tema, per punts febles.
  List<(Question, int)> weakQuestions(Unit u) {
    final out = <(Question, int)>[];
    for (final q in u.questions) {
      final w = progress.questions[q.id]?.wrong ?? 0;
      if (w > 0) out.add((q, w));
    }
    out.sort((a, b) => b.$2.compareTo(a.$2));
    return out;
  }

  // ---- Ajustos ----

  void setThemeMode(String mode) {
    progress.themeMode = mode;
    notifyListeners();
    _persist();
  }

  void setReduceAnimations(bool v) {
    progress.reduceAnimations = v;
    notifyListeners();
    _persist();
  }

  void setDailyGoal(int n) {
    progress.dailyGoalLessons = n;
    notifyListeners();
    _persist();
  }

  void setReminder(String? hhmm) {
    progress.reminderTime = hhmm;
    notifyListeners();
    _persist();
  }

  Future<void> resetProgress() async {
    progress = Progress();
    notifyListeners();
    await _persist();
  }

  // ---- Copia de seguretat (exportar / importar) ----

  /// Serialitza el progrés a un JSON portable (per copiar al portapaples).
  String exportProgress() => jsonEncode({
        'app': 'opos',
        'schemaVersion': progress.schemaVersion,
        'exportedAt': DateTime.now().toIso8601String(),
        'data': progress.toJson(),
      });

  /// Importa el progrés des d'un JSON (el format d'exportProgress o el JSON del
  /// progrés directament). Torna false si no és vàlid o incompatible.
  Future<bool> importProgress(String raw) async {
    try {
      final decoded = jsonDecode(raw);
      final Map<String, dynamic> j = decoded is Map<String, dynamic> ? decoded : {};
      final data = (j['data'] as Map<String, dynamic>?) ?? j;
      final p = Progress.fromJson(data);
      if (p.schemaVersion != progressSchemaVersion) return false;
      progress = p;
      notifyListeners();
      await _persist();
      return true;
    } catch (_) {
      return false;
    }
  }
}