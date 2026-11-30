import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/models.dart';

/// Estadístiques per tema: domini (lliçons superades), estrelles i punts febles.
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key, required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final units = appState.units;
    return Scaffold(
      appBar: AppBar(title: const Text('Estadístiques')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final u in units) _UnitStats(appState: appState, unit: u),
        ],
      ),
    );
  }
}

class _UnitStats extends StatelessWidget {
  const _UnitStats({required this.appState, required this.unit});
  final AppState appState;
  final Unit unit;

  @override
  Widget build(BuildContext context) {
    final mastery = appState.unitMastery(unit);
    final stars = unit.lessons.fold<int>(0, (a, l) => a + appState.stars(l.id));
    final weak = appState.weakQuestions(unit);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(unit.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(value: mastery, minHeight: 8),
                ),
              ),
              const SizedBox(width: 8),
              Text('${(mastery * 100).round()}%'),
            ]),
            const SizedBox(height: 6),
            Row(children: [
              Icon(Icons.star, size: 16, color: Colors.amber),
              const SizedBox(width: 4),
              Text('$stars estrelles'),
            ]),
            if (weak.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Punts febles:', style: Theme.of(context).textTheme.labelLarge),
              for (final (q, w) in weak.take(3))
                Text('• ${q.stem} (fallada $w vegades)', style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}