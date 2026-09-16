import 'package:chemix/features/quiz/presentation/quiz_load_failure_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('muestra el error y permite reintentar o volver', (tester) async {
    var retries = 0;
    var backs = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QuizLoadFailureView(
            message: 'No se pudo cargar el quiz.',
            onRetry: () => retries++,
            onBack: () => backs++,
          ),
        ),
      ),
    );

    expect(find.text('No se pudo cargar el quiz.'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);

    await tester.tap(find.text('Reintentar'));
    await tester.tap(find.text('Volver'));

    expect(retries, 1);
    expect(backs, 1);
  });
}
