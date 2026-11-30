import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/models.dart';
import '../class/class_entry_screen.dart';
import '../review/repaso_screen.dart';
import '../review/review_screen.dart';
import '../settings/settings_screen.dart';
import '../stats/stats_screen.dart';

/// Camí d'aprenentatge: temes (unitats) amb les seves lliçons.
class PathScreen extends StatelessWidget {
  const PathScreen({super.key, required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final units = appState.units;
    return Scaffold(
      appBar: AppBar(
        title: const Text('El teu camí'),
        actions: [
          if (appState.progress.streakCurrent > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Center(
                child: Row(children: [
                  const Icon(Icons.local_fire_department, color: Colors.deepOrange, size: 20),
                  Text('${appState.progress.streakCurrent}'),
                ]),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Center(
              child: Chip(
                avatar: const Icon(Icons.bolt, size: 18),
                label: Text('${appState.progress.xp} XP'),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Estadístiques',
            icon: const Icon(Icons.bar_chart),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => StatsScreen(appState: appState)),
            ),
          ),
          IconButton(
            tooltip: 'Ajustos',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => SettingsScreen(appState: appState)),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _RepasoBanner(appState: appState),
          const SizedBox(height: 8),
          for (var i = 0; i < units.length; i++) ...[
            if (i == 0 || units[i].block != units[i - 1].block)
              _BlockHeader(block: units[i].block),
            _UnitCard(appState: appState, unitIndex: i, unit: units[i]),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _RepasoBanner extends StatelessWidget {
  const _RepasoBanner({required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final due = appState.dueCount;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.primaryContainer,
      child: ListTile(
        leading: Icon(Icons.replay_circle_filled, color: scheme.onPrimaryContainer),
        title: Text(due > 0 ? 'Repàs: $due preguntes per avui' : 'Repàs al dia'),
        subtitle: Text(due > 0 ? 'Repassa el que ja has après' : 'No hi ha res per repassar avui'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => RepasoScreen(appState: appState)),
        ),
      ),
    );
  }
}

class _BlockHeader extends StatelessWidget {
  const _BlockHeader({required this.block});
  final String block;

  @override
  Widget build(BuildContext context) {
    final text = block == 'general' ? 'BLOC GENERAL' : 'BLOC ESPECÍFIC';
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
      ),
    );
  }
}

class _UnitCard extends StatelessWidget {
  const _UnitCard({required this.appState, required this.unitIndex, required this.unit});
  final AppState appState;
  final int unitIndex;
  final Unit unit;

  @override
  Widget build(BuildContext context) {
    final unlocked = appState.unitUnlocked(unitIndex);
    final allLessonsPassed = unit.lessons.every((l) => appState.lessonPassed(l.id));
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      color: unlocked ? null : Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(unlocked ? Icons.folder : Icons.lock, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(unit.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (var li = 0; li < unit.lessons.length; li++)
              _LessonTile(
                appState: appState,
                unit: unit,
                lesson: unit.lessons[li],
                index: li,
                unlocked: unlocked && appState.lessonUnlocked(unit, li),
              ),
            if (unlocked) ...[
              const Divider(height: 20),
              FilledButton.tonalIcon(
                onPressed: allLessonsPassed
                    ? () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ReviewScreen(appState: appState, unit: unit),
                          ),
                        )
                    : null,
                icon: const Icon(Icons.rate_review),
                label: Text(allLessonsPassed ? 'Repàs de fi del tema' : 'Repàs (completa totes les lliçons)'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({
    required this.appState,
    required this.unit,
    required this.lesson,
    required this.index,
    required this.unlocked,
  });
  final AppState appState;
  final Unit unit;
  final Lesson lesson;
  final int index;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final stars = appState.stars(lesson.id);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
      leading: CircleAvatar(
        radius: 14,
        backgroundColor: unlocked ? Theme.of(context).colorScheme.primary : Colors.grey,
        child: unlocked
            ? Text('${index + 1}', style: const TextStyle(color: Colors.white, fontSize: 12))
            : const Icon(Icons.lock, size: 14, color: Colors.white),
      ),
      title: Text(lesson.title),
      subtitle: Row(
        children: [
          for (var s = 0; s < 3; s++)
            Icon(Icons.star, size: 14, color: s < stars ? Colors.amber : Colors.grey.shade400),
          const SizedBox(width: 6),
          Text('${lesson.minutes} min'),
        ],
      ),
      onTap: unlocked
          ? () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ClassEntryScreen(appState: appState, unit: unit, lesson: lesson),
                ),
              )
          : null,
    );
  }
}