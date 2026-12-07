import 'package:chemix/features/elements/data/elements_repository.dart';
import 'package:chemix/features/elements/bloc/elements_bloc.dart';
import 'package:chemix/features/elements/bloc/elements_event.dart';
import 'package:chemix/features/elements/bloc/elements_state.dart';
import 'package:chemix/features/elements/presentation/element_detail_page.dart';
import 'package:chemix/features/elements/presentation/home_page.dart';
import 'package:chemix/features/premium/bloc/premium_bloc.dart';
import 'package:chemix/features/premium/data/purchase_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockElementsRepository extends Mock implements ElementsRepository {}

class _MockPurchaseService extends Mock implements PurchaseService {}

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
    expect(find.text('Masa atómica relativa: 238.02891'), findsOneWidget);
    expect(find.byKey(const Key('electron-configuration')), findsOneWidget);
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

  testWidgets('Elementos → Detalle → Atrás conserva los datos reales',
      (tester) async {
    tester.view.physicalSize = const Size(390, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final realRepository = ElementsRepository();
    await tester.runAsync(() => realRepository.getAll());
    final elementsBloc = ElementsBloc(repo: realRepository)
      ..add(ElementsStarted());
    final premiumBloc = PremiumBloc(purchaseService: _MockPurchaseService());
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HomePage(),
          routes: [
            GoRoute(
              path: 'element/:id',
              builder: (context, state) => ElementDetailPage(
                elementId: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    addTearDown(elementsBloc.close);
    addTearDown(premiumBloc.close);

    await tester.pumpWidget(
      RepositoryProvider<ElementsRepository>.value(
        value: realRepository,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<ElementsBloc>.value(value: elementsBloc),
            BlocProvider<PremiumBloc>.value(value: premiumBloc),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      ),
    );
    await tester.pump();
    expect(elementsBloc.state, isA<ElementsLoaded>());

    await tester.enterText(find.byType(TextField), 'Helio');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Helio').last);
    await tester.pumpAndSettle();

    expect(find.text('Masa atómica relativa: 4.002602'), findsOneWidget);
    expect(find.byKey(const Key('electron-configuration')), findsOneWidget);
    expect(find.text('Desconocido'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('¿Dónde se encuentra?'), 250);
    expect(find.textContaining('yacimientos de gas natural'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Elementos'), findsOneWidget);
    expect(find.text('Helio').last, findsOneWidget);
  });

  testWidgets('muestra estados científicos distintos en una pantalla estrecha',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final realRepository = ElementsRepository();
    await tester.runAsync(() => realRepository.getAll());

    Future<void> show(String id) async {
      await tester.pumpWidget(
        RepositoryProvider<ElementsRepository>.value(
          value: realRepository,
          child: MaterialApp(home: ElementDetailPage(elementId: id)),
        ),
      );
      await tester.pumpAndSettle();
    }

    await show('Tc');
    expect(find.text('Sin peso atómico estándar'), findsOneWidget);
    await show('La');
    expect(find.text('No aplica'), findsOneWidget);
    await show('Og');
    expect(find.text('Gas (predicho)'), findsOneWidget);
    expect(find.text('Desconocido'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('¿Dónde se encuentra?'), 250);
    expect(find.text('Pendiente de verificar'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await show('He');
    await tester.scrollUntilVisible(find.text('¿Dónde se encuentra?'), 250);
    expect(find.textContaining('yacimientos de gas natural'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dibuja exponentes sin depender de glifos Unicode',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final realRepository = ElementsRepository();
    await tester.runAsync(() => realRepository.getAll());

    for (final (id, digits) in [
      ('Cl', ['2', '5']),
      ('Tc', ['2', '5']),
      ('Og', ['2', '6', '14', '10']),
      ('He', ['2']),
      ('C', ['2', '2']),
    ]) {
      await tester.pumpWidget(
        RepositoryProvider<ElementsRepository>.value(
          value: realRepository,
          child: MaterialApp(home: ElementDetailPage(elementId: id)),
        ),
      );
      await tester.pumpAndSettle();

      final source = (await realRepository.getById(id))!.electronConfiguration;
      final rendered = tester.widget<Text>(
        find.byKey(const Key('electron-configuration')),
      );
      expect(rendered.semanticsLabel, source);
      final spans = (rendered.textSpan! as TextSpan).children!;
      final raisedDigits = spans.whereType<WidgetSpan>().map((span) {
        final translated = span.child as Transform;
        return (translated.child! as Text).data;
      }).toList();
      expect(raisedDigits, digits, reason: id);
      expect(spans.whereType<TextSpan>().map((span) => span.text).join(),
          isNot(contains(RegExp(r'[⁰¹²³⁴⁵⁶⁷⁸⁹]'))));
      expect(tester.takeException(), isNull, reason: id);
    }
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
