import 'package:material_ui/material_ui.dart';

import '../../data/test_lesson.dart';
import '../lesson/lesson_screen.dart';

/// Camí de lliçons (fase 1: un sol tema amb una lliçó de prova).
class PathScreen extends StatelessWidget {
  const PathScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('El teu camí'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _SectionHeader(text: 'BLOC GENERAL'),
          const SizedBox(height: 8),
          _LessonNode(
            lesson: testLesson,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const LessonScreen(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
    );
  }
}

/// Node del camí: la lliçó, amb estat inicial (desbloquejada, pendent).
class _LessonNode extends StatelessWidget {
  const _LessonNode({required this.lesson, required this.onTap});

  final Lesson lesson;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          child: const Icon(Icons.play_arrow, color: Colors.white),
        ),
        title: Text(lesson.title),
        subtitle: Text('${lesson.questions.length} preguntes · ${lesson.id}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}