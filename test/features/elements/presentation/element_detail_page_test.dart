import 'package:chemix/features/elements/data/elements_repository.dart';
import 'package:chemix/features/elements/presentation/element_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockElementsRepository extends Mock implements ElementsRepository {}

void main() {
  late _MockElementsRepository repository;

  setUp(() {
    repository = _MockElementsRepository();
    when(() => repository.getById('U')).thenAnswer((_) async => _uranium);
  });

  testWidgets('muestra la ficha educativa y permite volver', (tester) async {
    final router = _router();
    addTearDown(router.dispose);

    await tester.pumpWidget(
      RepositoryProvider<ElementsRepository>.value(
        value: repository,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Uranio'), findsWidgets);
    expect(find.text('U'), findsOneWidget);
    expect(find.text('92'), findsWidgets);
    expect(find.text('238.02891 u'), findsWidgets);
    expect(find.text('[Rn] 5f³ 6d¹ 7s²'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('¿Dónde se encuentra?'),
      300,
    );
    expect(find.text('¿Dónde se encuentra?'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Practicar este elemento'),
      300,
    );
    expect(find.text('Practicar este elemento'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Elementos'), findsOneWidget);
  });

  testWidgets('abre un quiz filtrado para el elemento', (tester) async {
    final router = _router();
    addTearDown(router.dispose);

    await tester.pumpWidget(
      RepositoryProvider<ElementsRepository>.value(
        value: repository,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Practicar este elemento'),
      300,
    );
    await tester.tap(find.text('Practicar este elemento'));
    await tester.pumpAndSettle();

    expect(find.text('Quiz: elementsBasics/U'), findsOneWidget);
  });
}

GoRouter _router() {
  return GoRouter(
    initialLocation: '/element/U',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const Scaffold(body: Text('Elementos')),
        routes: [
          GoRoute(
            path: 'element/:id',
            builder: (context, state) => ElementDetailPage(
              elementId: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: 'quiz',
            builder: (context, state) => Scaffold(
              body: Text(
                'Quiz: ${state.uri.queryParameters['mode']}/'
                '${state.uri.queryParameters['elementId']}',
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

const _uranium = ElementItem(
  id: 'U',
  name: 'Uranio',
  symbol: 'U',
  atomicNumber: 92,
  category: 'Actínido',
  summary: 'Metal pesado radiactivo usado como combustible nuclear.',
  uses: ['Energía nuclear', 'Investigación'],
  funFact: 'El uranio-235 puede mantener una reacción nuclear en cadena.',
  atomicMass: '238.02891',
  physicalState: 'Sólido',
  electronConfiguration: '[Rn] 5f³ 6d¹ 7s²',
  group: 3,
  period: 7,
  electronegativity: 1.38,
  occurrence: 'Se encuentra en minerales como la uraninita.',
  x: 6,
  y: 9,
);
