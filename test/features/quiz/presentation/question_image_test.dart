import 'package:chemix/features/quiz/presentation/question_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('muestra la imagen y su descripción semántica', (tester) async {
    const prompt = '¿Qué significa este pictograma?';
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: QuestionImage(
            assetPath: 'assets/images/ghs/ghs03-oxidizer.png',
            prompt: prompt,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        'Imagen asociada a la pregunta: $prompt',
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.broken_image_outlined), findsNothing);

    semantics.dispose();
  });

  testWidgets('no reserva espacio cuando imageAsset es nulo', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: QuestionImage(
              assetPath: null,
              prompt: 'Pregunta sin imagen',
            ),
          ),
        ),
      ),
    );

    expect(find.byType(Image), findsNothing);
    expect(tester.getSize(find.byType(QuestionImage)), Size.zero);
  });

  testWidgets('muestra un indicador si la imagen no carga', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: QuestionImage(
            assetPath: 'assets/images/missing.png',
            prompt: 'Pregunta con imagen inválida',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
  });
}
