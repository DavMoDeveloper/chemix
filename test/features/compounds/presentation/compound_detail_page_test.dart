import 'package:chemix/features/compounds/data/compounds_repository.dart';
import 'package:chemix/features/compounds/presentation/compound_detail_page.dart';
import 'package:chemix/features/elements/data/elements_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('muestra la ficha educativa del compuesto', (tester) async {
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<CompoundsRepository>.value(
            value: _FakeCompoundsRepository(_compound()),
          ),
          RepositoryProvider<ElementsRepository>.value(
            value: _FakeElementsRepository(),
          ),
        ],
        child: const MaterialApp(
          home: CompoundDetailPage(compoundId: 'water'),
        ),
      ),
    );
    await _pumpUntilLoaded(tester);

    expect(find.text('Agua'), findsWidgets);
    expect(find.text('Composición'), findsOneWidget);
    expect(find.text('18.015 g/mol'), findsOneWidget);
    expect(find.text('Hidrógeno'), findsOneWidget);
    expect(find.text('× 2'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('En la vida cotidiana'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('En la vida cotidiana'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Dato curioso'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Dato curioso'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Seguridad · Riesgo bajo'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Seguridad · Riesgo bajo'), findsOneWidget);
  });

  testWidgets('comunica el peligro con texto e icono además del color', (
    tester,
  ) async {
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<CompoundsRepository>.value(
            value: _FakeCompoundsRepository(_compound(level: 'high')),
          ),
          RepositoryProvider<ElementsRepository>.value(
            value: _FakeElementsRepository(),
          ),
        ],
        child: const MaterialApp(
          home: CompoundDetailPage(compoundId: 'sulfuric-acid'),
        ),
      ),
    );
    await _pumpUntilLoaded(tester);
    await tester.scrollUntilVisible(
      find.textContaining('Seguridad'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Seguridad · Peligro'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
  });
}

Future<void> _pumpUntilLoaded(WidgetTester tester) async {
  for (var attempt = 0; attempt < 30; attempt++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (find.byType(ListView).evaluate().isNotEmpty) return;
  }
  fail('La ficha del compuesto no terminó de cargar.');
}

CompoundItem _compound({String level = 'low'}) {
  return CompoundItem(
    id: level == 'high' ? 'sulfuric-acid' : 'water',
    name: level == 'high' ? 'Ácido sulfúrico' : 'Agua',
    commonName: level == 'high' ? 'Ácido de batería' : 'Agua',
    formula: level == 'high' ? 'H2SO4' : 'H2O',
    organicType: 'inorganic',
    family: level == 'high' ? 'Ácido' : 'Óxido',
    difficulty: 'basic',
    state: 'Líquido',
    composition: const [
      CompositionEntry(element: 'Hidrógeno', symbol: 'H', count: 2),
      CompositionEntry(element: 'Oxígeno', symbol: 'O', count: 1),
    ],
    molarMass: MolarMass(
      value: level == 'high' ? 98.079 : 18.015,
      unit: 'g/mol',
    ),
    summary: 'Descripción educativa.',
    properties: const CompoundProperties(
      color: 'Incoloro',
      odor: 'Inodoro',
      solubility: 'Miscible con agua',
    ),
    uses: const ['Uso educativo'],
    everydayExamples: const ['Ejemplo cotidiano'],
    safety: SafetyInfo(
      level: level,
      description: 'Información de seguridad.',
    ),
    funFact: 'Dato memorable.',
  );
}

class _FakeCompoundsRepository extends CompoundsRepository {
  final CompoundItem compound;

  _FakeCompoundsRepository(this.compound);

  @override
  Future<CompoundItem?> getById(String id) async => compound;
}

class _FakeElementsRepository extends ElementsRepository {
  @override
  Future<List<ElementItem>> getAll() async => const [
        ElementItem(
          id: 'H',
          name: 'Hidrógeno',
          symbol: 'H',
          atomicNumber: 1,
          category: 'No metal',
          summary: '',
          uses: [],
          funFact: '',
          x: 1,
          y: 1,
        ),
        ElementItem(
          id: 'O',
          name: 'Oxígeno',
          symbol: 'O',
          atomicNumber: 8,
          category: 'No metal',
          summary: '',
          uses: [],
          funFact: '',
          x: 16,
          y: 2,
        ),
      ];
}
