// Models dels simulacres (exàmens oficials anteriors). El format de dades de
// l'examen viu a content/exams/<id>.json i es carrega des dels assets.
//
// Les regles de puntuació (punts, penalització, reserva, temps) s'han de llegir
// de les bases de la convocatòria 01/26 abans de donar-les per definitives; aquí
// queden com a paràmetres configurables i marcats com a provisionals.

class ExamQuestion {
  const ExamQuestion({
    required this.n,
    required this.reserve,
    required this.text,
    required this.options,
    required this.correct,
  });
  final int n;
  final bool reserve;
  final String text;
  final Map<String, String> options; // a..d
  final String correct; // 'a'|'b'|'c'|'d'

  factory ExamQuestion.fromJson(Map<String, dynamic> j) => ExamQuestion(
        n: j['n'] as int,
        reserve: (j['reserve'] ?? false) as bool,
        text: j['text'] as String,
        options: (j['options'] as Map).map((k, v) => MapEntry(k as String, v as String)),
        correct: j['correct'] as String,
      );
}

class Exam {
  const Exam({
    required this.id,
    required this.convocatoria,
    required this.model,
    required this.torn,
    required this.questions,
  });
  final String id;
  final String convocatoria;
  final String model;
  final String torn;
  final List<ExamQuestion> questions;

  List<ExamQuestion> get mainQuestions => questions.where((q) => !q.reserve).toList();
  List<ExamQuestion> get reserveQuestions => questions.where((q) => q.reserve).toList();

  String get title {
    final t = torn.isNotEmpty ? torn : 'Torn lliure';
    return '$convocatoria · Model $model · $t';
  }

  factory Exam.fromJson(Map<String, dynamic> j) => Exam(
        id: j['id'] as String,
        convocatoria: (j['convocatoria'] ?? '') as String,
        model: (j['model'] ?? 'A') as String,
        torn: (j['torn'] ?? '') as String,
        questions: ((j['questions'] ?? []) as List)
            .map((e) => ExamQuestion.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// Configuració de puntuació del simulacre (PROVISIONAL fins a les bases 01/26).
class ExamConfig {
  const ExamConfig({
    this.penaltyPerWrong = 0.33,
    this.passRatio = 0.5,
    this.durationMinutes = 105,
    this.useReserve = false,
  });

  /// Penalització per resposta incorrecta (punts que resten).
  final double penaltyPerWrong;

  /// Proporció d'encerts (sobre el total) per considerar aprovat.
  final double passRatio;

  /// Durada del temps del simulacre (minuts).
  final int durationMinutes;

  /// Si s'afegeixen les preguntes de reserva al final.
  final bool useReserve;

  static const provisional = ExamConfig();
}

/// Resultat d'un simulacre.
class ExamResult {
  const ExamResult({
    required this.correct,
    required this.wrong,
    required this.blank,
    required this.total,
    required this.rawScore,
    required this.passed,
    required this.answers,
  });
  final int correct;
  final int wrong;
  final int blank;
  final int total;
  final double rawScore;
  final bool passed;

  /// Índex de resposta triat per pregunta (null = en blanc).
  final List<String?> answers;
}

/// Calcula el resultat d'un simulacre a partir de les respostes (funció pura).
ExamResult computeExamResult(
  List<ExamQuestion> questions,
  List<String?> answers,
  ExamConfig config,
) {
  var correct = 0, wrong = 0, blank = 0;
  for (var i = 0; i < questions.length; i++) {
    final a = i < answers.length ? answers[i] : null;
    if (a == null) {
      blank++;
    } else if (a == questions[i].correct) {
      correct++;
    } else {
      wrong++;
    }
  }
  final raw = correct - config.penaltyPerWrong * wrong;
  final passed = questions.isEmpty ? false : (correct / questions.length) >= config.passRatio;
  return ExamResult(
    correct: correct,
    wrong: wrong,
    blank: blank,
    total: questions.length,
    rawScore: raw,
    passed: passed,
    answers: List.unmodifiable(List<String?>.from(answers)),
  );
}