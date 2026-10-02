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

    expect(find.text('¡Correcto!'), findsOneWidget);
    expect(find.text('Explicación:'), findsOneWidget);
    expect(
      find.text('El agua está formada por hidrógeno y oxígeno.'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Respuesta correcta. Explicación: '
        'El agua está formada por hidrógeno y oxígeno.',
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
    expect(find.text('Explicación:'), findsNothing);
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

  testWidgets('muestra la respuesta correcta y explicación tras un error', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AnswerFeedback(
            isCorrect: false,
            selectedAnswer: '20',
            correctAnswer: '18',
            explanation: 'El ion Ca²⁺ pierde dos electrones: 20 - 2 = 18.',
          ),
        ),
      ),
    );

    expect(find.text('Incorrecto'), findsOneWidget);
    expect(find.text('Tu respuesta: 20'), findsOneWidget);
    expect(find.text('Respuesta correcta: 18'), findsOneWidget);
    expect(find.text('Explicación:'), findsOneWidget);
    expect(
      find.text('El ion Ca²⁺ pierde dos electrones: 20 - 2 = 18.'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Respuesta incorrecta. Tu respuesta: 20. Respuesta correcta: 18. '
        'Explicación: El ion Ca²⁺ pierde dos electrones: 20 - 2 = 18.',
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });
}
