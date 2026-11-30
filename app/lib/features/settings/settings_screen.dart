import 'package:flutter/services.dart';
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
          const SizedBox(height: 16),
          Center(
            child: Column(
              children: [
                Image.asset('assets/logo/logo-512.png', height: 72),
                const SizedBox(height: 8),
                Text('Opos · Agent Rural',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              ],
            ),
          ),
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
          ListTile(
            leading: const Icon(Icons.download),
            title: const Text('Exporta el progrés'),
            subtitle: const Text('Copia el progrés al portapaples'),
            onTap: () => _export(context),
          ),
          ListTile(
            leading: const Icon(Icons.upload),
            title: const Text('Importa el progrés'),
            subtitle: const Text('Enganxa un progrés desat'),
            onTap: () => _import(context),
          ),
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

  Future<void> _export(BuildContext context) async {
    final json = appState.exportProgress();
    await Clipboard.setData(ClipboardData(text: json));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Progrés copiat al portapaples. Guarda\'l en un lloc segur.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _import(BuildContext context) async {
    final initial = await Clipboard.getData(Clipboard.kTextPlain);
    final controller = TextEditingController(text: initial?.text ?? '');
    if (!context.mounted) return;
    final raw = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Importa el progrés'),
        content: TextField(
          controller: controller,
          minLines: 3,
          maxLines: 6,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Enganxa aquí el JSON del progrés',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel·la')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Importa'),
          ),
        ],
      ),
    );
    if (raw == null || raw.trim().isEmpty) return;
    final ok = await appState.importProgress(raw.trim());
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Progrés importat correctament.' : 'No s\'ha pogut importar (JSON no vàlid o incompatible).'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    if (ok) Navigator.of(context).pop();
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