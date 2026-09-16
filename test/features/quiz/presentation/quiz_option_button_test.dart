import 'package:chemix/features/quiz/presentation/quiz_option_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('expone posición y acción al lector de pantalla', (tester) async {
    var taps = 0;
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QuizOptionButton(
            text: 'Hidrógeno',
            index: 0,
            total: 4,
            hasAnswered: false,
            isSelected: false,
            isCorrect: true,
            onPressed: () => taps++,
          ),
        ),
      ),
    );

    expect(
      find.bySemanticsLabel('Opción 1 de 4: Hidrógeno'),
      findsOneWidget,
    );
    expect(tester.getSize(find.byType(ElevatedButton)).height,
        greaterThanOrEqualTo(48));

    await tester.tap(find.text('Hidrógeno'));
    expect(taps, 1);
    semantics.dispose();
  });

  testWidgets('comunica los estados sin depender del color', (tester) async {
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              QuizOptionButton(
                text: 'Sodio',
                index: 0,
                total: 2,
                hasAnswered: true,
                isSelected: true,
                isCorrect: false,
                onPressed: () {},
              ),
              QuizOptionButton(
                text: 'Potasio',
                index: 1,
                total: 2,
                hasAnswered: true,
                isSelected: false,
                isCorrect: true,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      find.bySemanticsLabel(
        'Opción 1 de 2: Sodio, seleccionada, incorrecta',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Opción 2 de 2: Potasio, respuesta correcta',
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  test('los colores de respuesta tienen contraste AA con texto blanco', () {
    for (final color in [
      Colors.green.shade800,
      Colors.red.shade800,
      Colors.grey.shade700,
    ]) {
      expect(_contrastRatio(color, Colors.white), greaterThanOrEqualTo(4.5));
    }
  });
}

double _contrastRatio(Color first, Color second) {
  final lighter = first.computeLuminance() > second.computeLuminance()
      ? first.computeLuminance()
      : second.computeLuminance();
  final darker = first.computeLuminance() > second.computeLuminance()
      ? second.computeLuminance()
      : first.computeLuminance();
  return (lighter + 0.05) / (darker + 0.05);
}
