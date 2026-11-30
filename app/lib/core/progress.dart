// Progrés local (docs/PLAN.md §4). Fase 3: persistència amb shared_preferences
// (un únic JSON). Drift/SQLite s'incorporarà a fases posteriors.

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

const int progressSchemaVersion = 2;

class LessonProgress {
  int bestCorrect;
  int bestTotal;
  int stars;
  int attempts;
  String? completedAt;

  LessonProgress({
    this.bestCorrect = 0,
    this.bestTotal = 0,
    this.stars = 0,
    this.attempts = 0,
    this.completedAt,
  });

  bool get passed => bestTotal > 0 && bestCorrect / bestTotal >= 0.8;

  /// Una lliçó està "acabada" quan l'usuari va arribar al final del test, encara
  /// que no l'hagi superat (bestTotal > 0). És el que desbloqueja la següent.
  bool get finished => bestTotal > 0;

  factory LessonProgress.fromJson(Map<String, dynamic> j) => LessonProgress(
        bestCorrect: j['bestCorrect'] as int? ?? 0,
        bestTotal: j['bestTotal'] as int? ?? 0,
        stars: j['stars'] as int? ?? 0,
        attempts: j['attempts'] as int? ?? 0,
        completedAt: j['completedAt'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'bestCorrect': bestCorrect,
        'bestTotal': bestTotal,
        'stars': stars,
        'attempts': attempts,
        'completedAt': completedAt,
      };
}

class UnitProgress {
  bool reviewPassed;
  int reviewBest;
  UnitProgress({this.reviewPassed = false, this.reviewBest = 0});

  factory UnitProgress.fromJson(Map<String, dynamic> j) => UnitProgress(
        reviewPassed: j['reviewPassed'] as bool? ?? false,
        reviewBest: j['reviewBest'] as int? ?? 0,
      );
  Map<String, dynamic> toJson() => {'reviewPassed': reviewPassed, 'reviewBest': reviewBest};
}

/// Estat d'una pregunta al repàs espaciat (Leitner).
class QuestionProgress {
  int box; // 1..5
  String due; // ISO-8601
  int seen;
  int wrong;

  QuestionProgress({this.box = 1, String? due, this.seen = 0, this.wrong = 0})
      : due = due ?? DateTime.now().toIso8601String();

  factory QuestionProgress.fromJson(Map<String, dynamic> j) => QuestionProgress(
        box: j['box'] as int? ?? 1,
        due: j['due'] as String?,
        seen: j['seen'] as int? ?? 0,
        wrong: j['wrong'] as int? ?? 0,
      );
  Map<String, dynamic> toJson() => {'box': box, 'due': due, 'seen': seen, 'wrong': wrong};
}

/// Estat d'una classe en curs (per poder sortir i retomar on es va deixar).
class ClassSession {
  String lessonId;
  int cardIndex;
  List<int?> answers; // índex de l'opció escollida per pregunta (null = sense respondre)
  int qIndex;
  String phase; // 'reading' | 'test' | 'result'
  bool finished;
  List<String>? retryQuestionIds; // si es defineix, el test usa només aquestes preguntes
  List<int> cardsRead; // índexs de targetes ja llegides

  ClassSession({
    required this.lessonId,
    this.cardIndex = 0,
    List<int?>? answers,
    this.qIndex = 0,
    this.phase = 'reading',
    this.finished = false,
    this.retryQuestionIds,
    List<int>? cardsRead,
  })  : answers = answers ?? [],
        cardsRead = cardsRead ?? [];

  int get totalQuestions => answers.length;
  int get answeredCount => answers.where((a) => a != null).length;

  factory ClassSession.fromJson(Map<String, dynamic> j) => ClassSession(
        lessonId: j['lessonId'] as String,
        cardIndex: j['cardIndex'] as int? ?? 0,
        answers: ((j['answers'] ?? []) as List).map((e) => (e as num?)?.toInt()).toList(),
        qIndex: j['qIndex'] as int? ?? 0,
        phase: j['phase'] as String? ?? 'reading',
        finished: j['finished'] as bool? ?? false,
        retryQuestionIds: (j['retryQuestionIds'] as List?)?.cast<String>(),
        cardsRead: ((j['cardsRead'] ?? []) as List).map((e) => (e as num).toInt()).toList(),
      );

  Map<String, dynamic> toJson() => {
        'lessonId': lessonId,
        'cardIndex': cardIndex,
        'answers': answers,
        'qIndex': qIndex,
        'phase': phase,
        'finished': finished,
        'retryQuestionIds': retryQuestionIds,
        'cardsRead': cardsRead,
      };
}

class Progress {
  int schemaVersion;
  Map<String, LessonProgress> lessons;
  Map<String, UnitProgress> units;
  Map<String, QuestionProgress> questions;
  Map<String, ClassSession> sessions;
  int xp;
  int streakCurrent;
  int streakBest;
  String? streakLastDay;
  int dailyGoalLessons;
  String themeMode; // 'auto' | 'light' | 'dark'
  bool reduceAnimations;
  String? reminderTime; // 'HH:mm' o null

  Progress({
    this.schemaVersion = progressSchemaVersion,
    Map<String, LessonProgress>? lessons,
    Map<String, UnitProgress>? units,
    Map<String, QuestionProgress>? questions,
    Map<String, ClassSession>? sessions,
    this.xp = 0,
    this.streakCurrent = 0,
    this.streakBest = 0,
    this.streakLastDay,
    this.dailyGoalLessons = 2,
    this.themeMode = 'auto',
    this.reduceAnimations = false,
    this.reminderTime,
  })  : lessons = lessons ?? {},
        units = units ?? {},
        questions = questions ?? {},
        sessions = sessions ?? {};

  factory Progress.fromJson(Map<String, dynamic> j) {
    final lessons = (j['lessons'] as Map?) ?? {};
    final units = (j['units'] as Map?) ?? {};
    final questions = (j['questions'] as Map?) ?? {};
    final sessions = (j['sessions'] as Map?) ?? {};
    return Progress(
      schemaVersion: j['schemaVersion'] as int? ?? progressSchemaVersion,
      lessons: lessons.map((k, v) => MapEntry(k as String, LessonProgress.fromJson(v as Map<String, dynamic>))),
      units: units.map((k, v) => MapEntry(k as String, UnitProgress.fromJson(v as Map<String, dynamic>))),
      questions: questions.map((k, v) => MapEntry(k as String, QuestionProgress.fromJson(v as Map<String, dynamic>))),
      sessions: sessions.map((k, v) => MapEntry(k as String, ClassSession.fromJson(v as Map<String, dynamic>))),
      xp: j['xp'] as int? ?? 0,
      streakCurrent: j['streakCurrent'] as int? ?? 0,
      streakBest: j['streakBest'] as int? ?? 0,
      streakLastDay: j['streakLastDay'] as String?,
      dailyGoalLessons: j['dailyGoalLessons'] as int? ?? 2,
      themeMode: j['themeMode'] as String? ?? 'auto',
      reduceAnimations: j['reduceAnimations'] as bool? ?? false,
      reminderTime: j['reminderTime'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'schemaVersion': schemaVersion,
        'lessons': lessons.map((k, v) => MapEntry(k, v.toJson())),
        'units': units.map((k, v) => MapEntry(k, v.toJson())),
        'questions': questions.map((k, v) => MapEntry(k, v.toJson())),
        'sessions': sessions.map((k, v) => MapEntry(k, v.toJson())),
        'xp': xp,
        'streakCurrent': streakCurrent,
        'streakBest': streakBest,
        'streakLastDay': streakLastDay,
        'dailyGoalLessons': dailyGoalLessons,
        'themeMode': themeMode,
        'reduceAnimations': reduceAnimations,
        'reminderTime': reminderTime,
      };

  LessonProgress lesson(String id) => lessons.putIfAbsent(id, () => LessonProgress());
  UnitProgress unit(String id) => units.putIfAbsent(id, () => UnitProgress());
  QuestionProgress question(String id) => questions.putIfAbsent(id, () => QuestionProgress());
  ClassSession? session(String id) => sessions[id];
}

/// Càrrega i desament del progrés amb shared_preferences.
class ProgressStore {
  static const _key = 'opos_progress_v1';
  final SharedPreferences _prefs;
  ProgressStore(this._prefs);

  static Future<ProgressStore> open() async {
    final prefs = await SharedPreferences.getInstance();
    return ProgressStore(prefs);
  }

  Progress load() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return Progress();
    try {
      final p = Progress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      // Migració: si el progrés ve d'una versió antiga del esquema (o és
      // inconsistent), es comença de zero en comptes de deixar tot bloquejat.
      if (p.schemaVersion != progressSchemaVersion) return Progress();
      return p;
    } catch (_) {
      return Progress(); // dades corruptes: es comença de zero
    }
  }

  Future<void> save(Progress p) async {
    await _prefs.setString(_key, jsonEncode(p.toJson()));
  }
}