// Llista de simulacres (exàmens oficials anteriors). Accés des del camí.
// Avís: les regles de puntuació són provisionals fins a les bases 01/26.

import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/exam_models.dart';
import 'exam_runner_screen.dart';

class ExamListScreen extends StatelessWidget {
  const ExamListScreen({super.key, required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final exams = appState.exams;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Simulacres')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: scheme.onSecondaryContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Simulacres amb preguntes reals d’exàmens oficials. Les regles de '
                    'puntuació (punts, penalització, temps) són provisionals fins a les '
                    'bases de la convocatòria 01/26.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSecondaryContainer,
                        ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (exams.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('Encara no hi ha simulacres disponibles.')),
            ),
          for (final e in exams) _ExamCard(appState: appState, exam: e),
        ],
      ),
    );
  }
}

class _ExamCard extends StatelessWidget {
  const _ExamCard({required this.appState, required this.exam});
  final AppState appState;
  final Exam exam;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final n = exam.mainQuestions.length;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          child: Icon(Icons.fact_check, color: scheme.onPrimaryContainer),
        ),
        title: Text(exam.title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text('$n preguntes · ${ExamConfig.provisional.durationMinutes} min'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ExamRunnerScreen(appState: appState, exam: exam),
          ),
        ),
      ),
    );
  }
}