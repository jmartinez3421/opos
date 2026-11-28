import 'package:material_ui/material_ui.dart';

import 'core/app_state.dart';
import 'core/content_repository.dart';
import 'core/progress.dart';
import 'features/path/path_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await ProgressStore.open();
  final progress = store.load();
  final repo = ContentRepository();
  final appState = AppState(repo: repo, progress: progress, store: store);
  await appState.load();
  runApp(OposApp(appState: appState));
}

/// Arrel de l'aplicació. Tot el text de la interfície en català.
class OposApp extends StatelessWidget {
  const OposApp({super.key, required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Opos · Agent Rural',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: PathScreen(appState: appState),
    );
  }
}