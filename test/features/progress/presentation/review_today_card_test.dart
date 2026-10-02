import 'package:chemix/features/progress/presentation/review_today_card.dart';
import 'package:chemix/features/quiz/domain/review_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ofrece acceso cuando hay un error pendiente', (tester) async {
    var reviewsStarted = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReviewTodayCard(
            preview: ReviewPreview.fromMasteryKeys(
              const ['compound:water:formula'],
            ),
            onReview: () => reviewsStarted++,
          ),
        ),
      ),
    );

    expect(find.text('Repaso de hoy'), findsOneWidget);
    expect(find.text('1 pregunta lista para reforzar.'), findsOneWidget);

    await tester.tap(find.byTooltip('Repasar'));
    expect(reviewsStarted, 1);
  });

  testWidgets('muestra Vas al día cuando no hay pendientes', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReviewTodayCard(
            preview: ReviewPreview.fromMasteryKeys(const []),
          ),
        ),
      ),
    );

    expect(find.text('Vas al día'), findsOneWidget);
    expect(find.byTooltip('Repasar'), findsOneWidget);
    expect(
        tester.widget<IconButton>(find.byType(IconButton)).onPressed, isNull);
  });
}
