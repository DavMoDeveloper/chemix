import 'package:chemix/features/quiz/presentation/answer_feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('muestra una explicación útil', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AnswerFeedback(
            isCorrect: true,
            selectedAnswer: 'H₂O',
            correctAnswer: 'H₂O',
            explanation: 'El agua está formada por hidrógeno y oxígeno.',
          ),
        ),
      ),
    );

    expect(find.text('Correcto'), findsOneWidget);
    expect(
      find.text('El agua está formada por hidrógeno y oxígeno.'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Respuesta correcta. El agua está formada por hidrógeno y oxígeno.',
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('omite una explicación vacía sin ocultar la corrección', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AnswerFeedback(
            isCorrect: false,
            selectedAnswer: 'CO₂',
            correctAnswer: 'H₂O',
            explanation: '   ',
          ),
        ),
      ),
    );

    expect(find.text('Incorrecto'), findsOneWidget);
    expect(find.text('Tu respuesta: CO₂'), findsOneWidget);
    expect(find.text('Respuesta correcta: H₂O'), findsOneWidget);
    expect(find.text('   '), findsNothing);
    expect(
      find.bySemanticsLabel(
        'Respuesta incorrecta. Tu respuesta: CO₂. '
        'Respuesta correcta: H₂O.',
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });
}
