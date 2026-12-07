import 'package:chemix/features/quiz/domain/quiz_generator.dart';
import 'package:chemix/features/quiz/presentation/quiz_result_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('muestra un estado seguro cuando el total es cero', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: QuizResultPage(score: 0, total: 0),
      ),
    );
    await tester.pump();

    expect(find.text('No hay resultados disponibles'), findsOneWidget);
    expect(find.text('0/0'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('limita el porcentaje visual al cien por ciento', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: QuizResultPage(score: 12, total: 10),
      ),
    );
    await tester.pump();

    expect(find.text('100%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('permite desplazamiento en una pantalla de poca altura', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: QuizResultPage(score: 6, total: 10),
      ),
    );
    await tester.pump();

    expect(find.byType(SingleChildScrollView), findsOneWidget);
    await tester.ensureVisible(find.text('Volver al inicio'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('muestra los temas reforzados y pendientes', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: QuizResultPage(
          score: 7,
          total: 10,
          reinforcedTopics: ['Símbolos de elementos'],
          pendingTopics: ['Estequiometría'],
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Resumen de aprendizaje'), findsOneWidget);
    expect(find.text('Temas reforzados'), findsOneWidget);
    expect(find.text('Símbolos de elementos'), findsOneWidget);
    expect(find.text('Temas pendientes'), findsOneWidget);
    expect(find.text('Estequiometría'), findsOneWidget);
    expect(find.text('Repasar temas pendientes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('presenta una invitación opcional sin tapar el resultado',
      (tester) async {
    tester.view.physicalSize = const Size(360, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Widget result() => const MaterialApp(
          home: QuizResultPage(
            score: 3,
            total: 10,
            showPremiumInvite: true,
          ),
        );
    await tester.pumpWidget(result());
    await tester.pump();

    expect(find.text('3/10'), findsOneWidget);
    expect(find.text('¿Quieres mejorar más rápido?'), findsOneWidget);
    expect(find.text('Ver Premium'), findsOneWidget);
    expect(find.text('Repetir quiz'), findsOneWidget);
    await tester.ensureVisible(find.text('Ahora no'));
    await tester.tap(find.text('Ahora no'));
    await tester.pump();
    await tester.pumpWidget(result());

    expect(find.text('¿Quieres mejorar más rápido?'), findsNothing);
    expect(find.text('3/10'), findsOneWidget);
    expect(find.text('Repetir quiz'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('omite la tarjeta si la sesión no es elegible', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: QuizResultPage(score: 3, total: 10),
    ));
    await tester.pump();

    expect(find.text('¿Quieres mejorar más rápido?'), findsNothing);
    expect(find.text('3/10'), findsOneWidget);
  });

  test('calcula la ruta de repetición para cada modalidad', () {
    expect(repeatLocationForQuizMode(QuizMode.mixed), '/quiz?mode=mixed');
    expect(
      repeatLocationForQuizMode(QuizMode.elementsBasics),
      '/quiz?mode=elementsBasics',
    );
    expect(
      repeatLocationForQuizMode(QuizMode.elementCategories),
      '/quiz?mode=elementCategories',
    );
    expect(
      repeatLocationForQuizMode(QuizMode.compounds),
      '/quiz?mode=compounds',
    );
    expect(
      repeatLocationForQuizMode(QuizMode.reviewDue),
      '/quiz/review',
    );
    expect(
      repeatLocationForQuizMode(
        QuizMode.elementsBasics,
        targetElementId: 'U',
      ),
      '/quiz?mode=elementsBasics&elementId=U',
    );
  });

  testWidgets('repite directamente la modalidad terminada', (tester) async {
    final router = GoRouter(
      initialLocation: '/result',
      routes: [
        GoRoute(
          path: '/result',
          builder: (context, state) => const QuizResultPage(
            score: 8,
            total: 10,
            mode: QuizMode.compounds,
          ),
        ),
        GoRoute(
          path: '/quiz',
          builder: (context, state) => Text(
            'Modo: ${state.uri.queryParameters['mode']}',
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Repetir quiz'));
    await tester.pumpAndSettle();

    expect(find.text('Modo: compounds'), findsOneWidget);
  });
}
