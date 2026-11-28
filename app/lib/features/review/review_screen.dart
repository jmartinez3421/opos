import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/models.dart';
import '../quiz/quiz_screen.dart';

/// Repàs de fi de tema: minitest amb les preguntes de repàs del tema.
/// Si es supera (80%), es desbloqueja el tema següent.
class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key, required this.appState, required this.unit});
  final AppState appState;
  final Unit unit;

  @override
  Widget build(BuildContext context) {
    final questions = unit.questions.where((q) => unit.reviewQuestionIds.contains(q.id)).toList();
    return QuizScreen(
      title: 'Repàs de fi',
      isReview: true,
      questions: questions,
      onFinish: (correct, total) async {
        final passed = await appState.completeReview(unit, correct, total);
        return (stars: 0, passed: passed);
      },
    );
  }
}