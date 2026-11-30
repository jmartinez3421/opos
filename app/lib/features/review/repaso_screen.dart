import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../quiz/quiz_screen.dart';

/// Sessió de repàs espaciat: preguntes que vencen avui (Leitner).
class RepasoScreen extends StatelessWidget {
  const RepasoScreen({super.key, required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final due = appState.dueQuestions(DateTime.now());
    return Scaffold(
      appBar: AppBar(title: const Text('Repàs')),
      body: due.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, size: 64, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(height: 12),
                    const Text('No hi ha preguntes per repassar avui.',
                        style: TextStyle(fontSize: 16)),
                    const SizedBox(height: 4),
                    Text('Torna demà per continuar el repàs espaciat.',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            )
          : QuizScreen(
              title: 'Repàs',
              isReview: true,
              resultMessage: 'Repàs completat!',
              questions: due,
              onFinish: (results) => appState.completeReviewSession(due, results),
            ),
    );
  }
}