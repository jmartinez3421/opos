import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/models.dart';
import 'card_reader_screen.dart';

/// Pantalla d'entrada d'una classe: títol, nombre de targetes i progrés previ.
class ClassEntryScreen extends StatelessWidget {
  const ClassEntryScreen({super.key, required this.appState, required this.unit, required this.lesson});
  final AppState appState;
  final Unit unit;
  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final lp = appState.lp(lesson.id);
    final progress = lp.bestTotal > 0 ? lp.bestCorrect / lp.bestTotal : 0.0;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Center(
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.menu_book, size: 40, color: scheme.onPrimaryContainer),
                ),
              ),
              const SizedBox(height: 24),
              Text(lesson.title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Center(
                child: Text('${lesson.cards.length} targetes · ${lesson.questionIds.length} preguntes',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
              ),
              const SizedBox(height: 24),
              Row(children: [
                Icon(Icons.star, size: 18, color: Colors.amber),
                const SizedBox(width: 6),
                Text('${lp.stars}/3'),
                const SizedBox(width: 16),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(value: progress, minHeight: 8),
                  ),
                ),
                const SizedBox(width: 8),
                Text('${(progress * 100).round()}%'),
              ]),
              const Spacer(),
              FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CardReaderScreen(appState: appState, unit: unit, lesson: lesson),
                  ),
                ),
                child: Text(lp.attempts > 0 ? 'Torna a la classe' : 'Comença la classe'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}