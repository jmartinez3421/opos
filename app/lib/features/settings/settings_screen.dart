import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';

/// Ajustos: tema, animacions, objectiu diari i reinici del progrés.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final p = appState.progress;
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustos')),
      body: ListView(
        children: [
          const _Header('Aparença'),
          ListTile(
            title: const Text('Tema'),
            subtitle: Text(_themeLabel(p.themeMode)),
            trailing: DropdownButton<String>(
              value: p.themeMode,
              onChanged: (v) => appState.setThemeMode(v ?? 'auto'),
              items: const [
                DropdownMenuItem(value: 'auto', child: Text('Auto')),
                DropdownMenuItem(value: 'light', child: Text('Clar')),
                DropdownMenuItem(value: 'dark', child: Text('Fosc')),
              ],
            ),
          ),
          SwitchListTile(
            title: const Text('Reduir animacions'),
            subtitle: const Text('Millor per a l\'accessibilitat'),
            value: p.reduceAnimations,
            onChanged: appState.setReduceAnimations,
          ),
          const _Header('Estudi'),
          ListTile(
            title: const Text('Objectiu diari (lliçons)'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                onPressed: p.dailyGoalLessons > 1 ? () => appState.setDailyGoal(p.dailyGoalLessons - 1) : null,
                icon: const Icon(Icons.remove),
              ),
              Text('${p.dailyGoalLessons}'),
              IconButton(
                onPressed: p.dailyGoalLessons < 10 ? () => appState.setDailyGoal(p.dailyGoalLessons + 1) : null,
                icon: const Icon(Icons.add),
              ),
            ]),
          ),
          const _Header('Dades'),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.tonalIcon(
              onPressed: () => _confirmReset(context),
              icon: const Icon(Icons.restart_alt),
              label: const Text('Reinicia el progrés'),
            ),
          ),
        ],
      ),
    );
  }

  String _themeLabel(String m) => switch (m) {
        'light' => 'Clar',
        'dark' => 'Fosc',
        _ => 'Auto',
      };

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reinicia el progrés?'),
        content: const Text('S\'esborraran XP, estrelles, racha i el repàs. Aquesta acció no es pot desfer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel·la')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Reinicia')),
        ],
      ),
    );
    if (ok == true) await appState.resetProgress();
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, left: 16, bottom: 4),
      child: Text(text, style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          )),
    );
  }
}