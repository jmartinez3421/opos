// Models de domini (docs/PLAN.md §4). Versió fase 3: Unit, Lesson, Question i
// Progress. Els IDs són estables i no es regeneren (clau del progrés guardat).

class Source {
  const Source({required this.chunkId, required this.heading});
  final String chunkId;
  final String heading;

  factory Source.fromJson(Map<String, dynamic> j) =>
      Source(chunkId: j['chunkId'] as String, heading: j['heading'] as String);
}

class NormFlag {
  const NormFlag({required this.norm, required this.issue, required this.note, required this.verified});
  final String norm;
  final String issue;
  final String note;
  final bool verified;

  factory NormFlag.fromJson(Map<String, dynamic> j) => NormFlag(
        norm: j['norm'] as String,
        issue: j['issue'] as String,
        note: j['note'] as String,
        verified: j['verified'] as bool,
      );
}

class Question {
  const Question({
    required this.id,
    required this.lessonId,
    required this.stem,
    required this.options,
    required this.correct,
    required this.explanation,
    required this.sourceChunkId,
    required this.difficulty,
  });
  final String id;
  final String lessonId;
  final String stem;
  final List<String> options;
  final int correct;
  final String explanation;
  final String sourceChunkId;
  final int difficulty;

  factory Question.fromJson(Map<String, dynamic> j) => Question(
        id: j['id'] as String,
        lessonId: j['lessonId'] as String,
        stem: j['stem'] as String,
        options: (j['options'] as List).cast<String>(),
        correct: j['correct'] as int,
        explanation: j['explanation'] as String,
        sourceChunkId: j['sourceChunkId'] as String,
        difficulty: j['difficulty'] as int,
      );
}

class Lesson {
  const Lesson({
    required this.id,
    required this.unitId,
    required this.order,
    required this.title,
    required this.minutes,
    required this.cards,
    required this.keyPoints,
    required this.examTraps,
    required this.sources,
    required this.normFlags,
    required this.questionIds,
  });
  final String id;
  final String unitId;
  final int order;
  final String title;
  final int minutes;
  final List<String> cards;
  final List<String> keyPoints;
  final List<String> examTraps;
  final List<Source> sources;
  final List<NormFlag> normFlags;
  final List<String> questionIds;

  factory Lesson.fromJson(Map<String, dynamic> j) => Lesson(
        id: j['id'] as String,
        unitId: j['unitId'] as String,
        order: j['order'] as int,
        title: j['title'] as String,
        minutes: j['minutes'] as int,
        cards: ((j['cards'] ?? []) as List).cast<String>(),
        keyPoints: (j['keyPoints'] as List).cast<String>(),
        examTraps: ((j['examTraps'] ?? []) as List).cast<String>(),
        sources: (j['sources'] as List).map((e) => Source.fromJson(e as Map<String, dynamic>)).toList(),
        normFlags: ((j['normFlags'] ?? []) as List).map((e) => NormFlag.fromJson(e as Map<String, dynamic>)).toList(),
        questionIds: (j['questionIds'] as List).cast<String>(),
      );
}

class Unit {
  const Unit({
    required this.id,
    required this.block,
    required this.title,
    required this.lessonIds,
    required this.reviewQuestionIds,
    required this.lessons,
    required this.questions,
  });
  final String id;
  final String block;
  final String title;
  final List<String> lessonIds;
  final List<String> reviewQuestionIds;
  final List<Lesson> lessons; // ordenades per order
  final List<Question> questions;

  factory Unit.fromJson(Map<String, dynamic> j) {
    final unit = j['unit'] as Map<String, dynamic>;
    final lessons = ((j['lessons'] ?? []) as List)
        .map((e) => Lesson.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    final questions = ((j['questions'] ?? []) as List)
        .map((e) => Question.fromJson(e as Map<String, dynamic>))
        .toList();
    return Unit(
      id: unit['id'] as String,
      block: unit['block'] as String,
      title: unit['title'] as String,
      lessonIds: (unit['lessonIds'] as List).cast<String>(),
      reviewQuestionIds: (unit['reviewQuestionIds'] as List).cast<String>(),
      lessons: lessons,
      questions: questions,
    );
  }
}