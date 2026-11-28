// Model de dades mínim per a l'esquelet (fase 1).
// El model complet (Unit, Lesson, Question, NormFlag) viu a docs/PLAN.md §4.
// Aquesta lliçó de prova és contingut real de la guia, amb la seva cita d'origen.

/// Una pregunta de minitest: 4 opcions i una sola correcta.
class Question {
  const Question({
    required this.id,
    required this.stem,
    required this.options,
    required this.correct,
    required this.explanation,
    required this.sourceChunkId,
  });

  final String id;
  final String stem;
  final List<String> options;
  final int correct; // índex 0..3
  final String explanation;
  final String sourceChunkId;
}

/// Una lliçó: resum + idees clau + cites d'origen + preguntes.
class Lesson {
  const Lesson({
    required this.id,
    required this.unitId,
    required this.title,
    required this.summary,
    required this.keyPoints,
    required this.sources,
    required this.questions,
  });

  final String id;
  final String unitId;
  final String title;
  final String summary;
  final List<String> keyPoints;
  final List<Source> sources;
  final List<Question> questions;
}

/// Cita d'origen: fragment de la guia (chunkId + títol de l'apartat).
class Source {
  const Source({required this.chunkId, required this.heading});

  final String chunkId;
  final String heading;
}

/// Lliçó de prova per validar la sensació de joc (fase 1).
/// Origen: GUIA_ESTUDI_AGENTRURAL.pdf.md, apartat 1.1.1 «La Constitució espanyola».
const testLesson = Lesson(
  id: 'g1-l01',
  unitId: 'g1',
  title: 'La Constitució espanyola',
  summary: 'La Constitució espanyola fou aprovada per les Corts Generals en sessions '
      'plenàries del Congrés dels Diputats i del Senat el 31 d’octubre de 1978, '
      'ratificada per la ciutadania per referèndum popular el 6 de desembre de 1978, '
      'sancionada pel rei davant les Corts el 27 de desembre, i va entrar en vigor '
      'el 29 de desembre de 1978, en publicar-se en el Butlletí Oficial de l’Estat.',
  keyPoints: [
    'Aprovada per les Corts Generals el 31 d’octubre de 1978.',
    'Ratificada per referèndum popular el 6 de desembre de 1978.',
    'Sancionada pel rei el 27 de desembre de 1978.',
    'Va entrar en vigor el 29 de desembre de 1978, en publicar-se al Butlletí Oficial de l’Estat.',
  ],
  sources: [
    Source(chunkId: 'g1-c001', heading: '1.1.1. La Constitució espanyola'),
  ],
  questions: [
    Question(
      id: 'g1-l01-q1',
      stem: 'Quan va entrar en vigor la Constitució espanyola?',
      options: [
        'El 6 de desembre de 1978',
        'El 29 de desembre de 1978',
        'El 31 d’octubre de 1978',
        'El 27 de desembre de 1978',
      ],
      correct: 1,
      explanation: 'La Constitució va entrar en vigor el 29 de desembre de 1978, en '
          'publicar-se en el Butlletí Oficial de l’Estat. El 6 de desembre és la data '
          'del referèndum popular; el 31 d’octubre, l’aprovació per les Corts; i el '
          '27 de desembre, la sanció reial.',
      sourceChunkId: 'g1-c001',
    ),
    Question(
      id: 'g1-l01-q2',
      stem: 'Quin òrgan va aprovar la Constitució espanyola el 31 d’octubre de 1978?',
      options: [
        'Les Corts Generals',
        'El Tribunal Constitucional',
        'El Senat tot sol',
        'El rei',
      ],
      correct: 0,
      explanation: 'La Constitució fou aprovada per les Corts Generals (Congrés dels '
          'Diputats i Senat) en sessions plenàries el 31 d’octubre de 1978.',
      sourceChunkId: 'g1-c001',
    ),
  ],
);