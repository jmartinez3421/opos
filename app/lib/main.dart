import 'package:material_ui/material_ui.dart';

import 'features/lesson/lesson_screen.dart';
import 'features/path/path_screen.dart';

void main() {
  runApp(const OposApp());
}

/// Arrel de l'aplicació. Tot el text de la interfície en català.
class OposApp extends StatelessWidget {
  const OposApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Opos · Agent Rural',
      debugShowCheckedModeBanner: false,
      // Fase 1: tot el text de la UI és codi a codi en català. La localització
      // completa dels widgets del sistema (dates, botons) es configura més endavant.
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const PathScreen(),
    );
  }
}

/// Punt d'entrada de la lliçó de prova (navegació simple, sense go_router a la fase 1).
void openLesson(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => const LessonScreen(),
    ),
  );
}