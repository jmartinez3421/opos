import 'package:material_ui/material_ui.dart';

import 'core/app_state.dart';
import 'core/content_repository.dart';
import 'core/progress.dart';
import 'features/path/path_screen.dart';

/// Observador de rutes perquè el camí pugui reaccionar quan s'hi torna (animar
/// el desbloqueig i desplaçar fins a la classe actual).
final RouteObserver<ModalRoute<void>> routeObserver = RouteObserver<ModalRoute<void>>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await ProgressStore.open();
  final progress = store.load();
  final repo = ContentRepository();
  final appState = AppState(repo: repo, progress: progress, store: store);
  await appState.load();
  runApp(OposApp(appState: appState));
}

ThemeMode _themeMode(String m) => switch (m) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };

/// Arrel de l'aplicació. Tot el text de la interfície en català.
class OposApp extends StatelessWidget {
  const OposApp({super.key, required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) => MaterialApp(
        title: 'Opos · Agent Rural',
        debugShowCheckedModeBanner: false,
        navigatorObservers: [routeObserver],
        themeMode: _themeMode(appState.progress.themeMode),
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.green, brightness: Brightness.light),
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.green, brightness: Brightness.dark),
          useMaterial3: true,
        ),
        home: PathScreen(appState: appState, routeObserver: routeObserver),
      ),
    );
  }
}