import 'package:chemix/features/quiz/domain/review_preview.dart';
import 'package:chemix/features/quiz/presentation/review_preview_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('muestra cantidad, temas y permite comenzar', (tester) async {
    var starts = 0;
    final preview = ReviewPreview.fromMasteryKeys({
      'element:H:symbol_to_name',
      'compound:water:molar_mass',
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReviewPreviewView(
            preview: preview,
            onStart: () => starts++,
            onBack: () {},
          ),
        ),
      ),
    );

    expect(find.text('2 preguntas pendientes'), findsOneWidget);
    expect(find.text('Temas incluidos'), findsOneWidget);
    expect(find.text('Símbolo a nombre'), findsOneWidget);
    expect(find.text('Masas molares'), findsOneWidget);

    await tester.tap(find.text('Comenzar repaso'));
    expect(starts, 1);
  });

  testWidgets('muestra un estado claro cuando no hay pendientes', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReviewPreviewView(
            preview: ReviewPreview.fromMasteryKeys(const []),
            onStart: () {},
            onBack: () {},
          ),
        ),
      ),
    );

    expect(find.text('Todo al día'), findsOneWidget);
    expect(
      find.text('No tienes preguntas pendientes por repasar.'),
      findsOneWidget,
    );
    expect(find.text('Comenzar repaso'), findsNothing);
  });

  testWidgets('el estado de error permite reintentar', (tester) async {
    var retries = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReviewPreviewErrorView(
            onRetry: () => retries++,
            onBack: () {},
          ),
        ),
      ),
    );

    expect(find.text('No se pudo preparar tu repaso.'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    expect(retries, 1);
  });
}
