import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/models.dart';
import '../../core/progress_policy.dart';
import '../quiz/quiz_screen.dart';

/// Lector d'una lliçó: resum, idees clau, trampes, fonts i avisos de normativa.
class LessonScreen extends StatelessWidget {
  const LessonScreen({super.key, required this.appState, required this.unit, required this.lesson});
  final AppState appState;
  final Unit unit;
  final Lesson lesson;

  List<Question> get _questions => unit.questions.where((q) => lesson.questionIds.contains(q.id)).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(lesson.title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(lesson.summaryMd, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 20),
          _Section(title: 'Idees clau', children: [
            for (final p in lesson.keyPoints)
              Bullet(text: p),
          ]),
          if (lesson.examTraps.isNotEmpty) ...[
            const SizedBox(height: 12),
            _Section(title: "Trampa d'examen", children: [
              for (final t in lesson.examTraps) Bullet(text: t, icon: Icons.warning_amber),
            ]),
          ],
          if (lesson.normFlags.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (final nf in lesson.normFlags) _NormWarning(flag: nf),
          ],
          const SizedBox(height: 16),
          _Sources(sources: lesson.sources),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _questions.isEmpty
                ? null
                : () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => QuizScreen(
                          title: 'Minitest',
                          questions: _questions,
                          onFinish: (correct, total) async => (
                            stars: await appState.completeLesson(lesson, correct, total),
                            passed: isPassed(correct, total),
                          ),
                        ),
                      ),
                    ),
            icon: const Icon(Icons.quiz),
            label: Text('Comença el minitest (${_questions.length})'),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        ...children,
      ],
    );
  }
}

class Bullet extends StatelessWidget {
  const Bullet({super.key, required this.text, this.icon});
  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? Icons.check_circle, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _NormWarning extends StatelessWidget {
  const _NormWarning({required this.flag});
  final NormFlag flag;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.gpp_bad, size: 18, color: scheme.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text('Normativa a contrastar (${flag.issue}): ${flag.norm}. ${flag.note}',
                style: TextStyle(color: scheme.onErrorContainer, fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

class _Sources extends StatelessWidget {
  const _Sources({required this.sources});
  final List<Source> sources;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.menu_book, size: 16, color: scheme.primary),
            const SizedBox(width: 6),
            Text('Font', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 4),
          for (final s in sources) Text('${s.heading} · ${s.chunkId}', style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}