// Panel inferior d'una classe: títol, progrés i botons per començar, continuar
// o repetir. No obre res si la classe està bloquejada (el camí ja ho gestiona).

import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/path_model.dart';
import '../class/class_screen.dart';

Future<void> showLessonSheet(BuildContext context, AppState appState, LessonNode node) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetCtx) => _LessonSheet(appState: appState, node: node),
  );
}

class _LessonSheet extends StatelessWidget {
  const _LessonSheet({required this.appState, required this.node});
  final AppState appState;
  final LessonNode node;

  void _open(BuildContext context, {required bool fresh}) {
    if (fresh) appState.clearSession(node.lesson.id);
    Navigator.of(context).pop(); // tanca el full
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ClassScreen(appState: appState, unit: node.unit, lesson: node.lesson),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final completed = node.isCompleted;
    final resumable = node.resumable;
    final progress = node.progress;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(node.lesson.title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(
              '${node.lesson.cards.length} targetes · ${node.lesson.questionIds.length} preguntes · ${node.lesson.minutes} min',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                for (var s = 0; s < 3; s++)
                  Icon(s < node.stars ? Icons.star_rounded : Icons.star_outline_rounded,
                      size: 22, color: s < node.stars ? const Color(0xFFF2B705) : scheme.outlineVariant),
                const SizedBox(width: 12),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(value: progress, minHeight: 10),
                  ),
                ),
                const SizedBox(width: 8),
                Text('${(progress * 100).round()}%'),
              ],
            ),
            const SizedBox(height: 24),
            if (completed)
              FilledButton.icon(
                onPressed: () => _open(context, fresh: true),
                icon: const Icon(Icons.refresh),
                label: const Text('Repetir la classe'),
              )
            else if (resumable) ...[
              FilledButton.icon(
                onPressed: () => _open(context, fresh: false),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Continuar on ho vas deixar'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => _open(context, fresh: true),
                child: const Text('Començar de nou'),
              ),
            ] else
              FilledButton.icon(
                onPressed: () => _open(context, fresh: true),
                icon: const Icon(Icons.play_arrow),
                label: Text(node.bestTotal > 0 ? 'Torna a la classe' : 'Comença la classe'),
              ),
          ],
        ),
      ),
    );
  }
}