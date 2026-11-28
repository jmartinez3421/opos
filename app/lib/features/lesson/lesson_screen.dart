import 'package:material_ui/material_ui.dart';

import '../../data/test_lesson.dart';
import '../quiz/quiz_screen.dart';

/// Lector de la lliçó: resum, idees clau i cites d'origen.
class LessonScreen extends StatelessWidget {
  const LessonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const lesson = testLesson;
    return Scaffold(
      appBar: AppBar(title: Text(lesson.title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(lesson.summary, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 24),
          Text('Idees clau',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  )),
          const SizedBox(height: 8),
          ...lesson.keyPoints.map(
            (p) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_circle,
                      size: 18, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(child: Text(p)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          _SourceBox(sources: lesson.sources),
          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const QuizScreen(),
              ),
            ),
            icon: const Icon(Icons.quiz),
            label: const Text('Comença el minitest'),
          ),
        ],
      ),
    );
  }
}

/// Cita d'origen (chunkId + títol de l'apartat), sempre visible.
class _SourceBox extends StatelessWidget {
  const _SourceBox({required this.sources});

  final List<Source> sources;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.menu_book,
                  size: 16, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 6),
              Text('Font',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      )),
            ],
          ),
          const SizedBox(height: 4),
          ...sources.map(
            (s) => Text('${s.heading} · ${s.chunkId}',
                style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}