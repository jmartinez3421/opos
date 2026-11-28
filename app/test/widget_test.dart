// Prova de fums de l'esquelet (fase 1): el camí mostra la lliçó de prova i
// en obrir-la es pot respondre el minitest i veure el resultat.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:opos/main.dart';

Future<void> _scrollTo(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    200,
    scrollable: find.byType(Scrollable).first,
  );
}

void main() {
  testWidgets('El camí obre la lliçó i el minitest', (WidgetTester tester) async {
    await tester.pumpWidget(const OposApp());

    // El camí mostra la lliçó de prova.
    expect(find.text('La Constitució espanyola'), findsOneWidget);

    // Obre la lliçó.
    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pumpAndSettle();

    // Baixa fins al botó del minitest i entra-hi.
    await _scrollTo(tester, find.text('Comença el minitest'));
    await tester.tap(find.text('Comença el minitest'));
    await tester.pumpAndSettle();
    expect(find.text('Quan va entrar en vigor la Constitució espanyola?'),
        findsOneWidget);

    // Respon correctament (29 de desembre de 1978).
    await tester.tap(find.text('El 29 de desembre de 1978'));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Següent'));
    await tester.tap(find.text('Següent'));
    await tester.pumpAndSettle();

    // Segona pregunta i resposta correcta.
    await tester.tap(find.text('Les Corts Generals'));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Veure el resultat'));
    await tester.tap(find.text('Veure el resultat'));
    await tester.pumpAndSettle();

    // Resultat: 2/2.
    expect(find.text('2 / 2'), findsOneWidget);
  });
}