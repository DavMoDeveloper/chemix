import 'package:chemix/features/elements/data/elements_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('convierte los campos educativos desde JSON', () {
    final element = ElementItem.fromJson({
      'id': 'U',
      'name': 'Uranio',
      'symbol': 'U',
      'atomicNumber': 92,
      'category': 'Actínido',
      'summary': 'Metal pesado radiactivo.',
      'uses': ['Energía nuclear'],
      'funFact': 'El uranio-235 puede sostener una reacción en cadena.',
      'atomicMass': '238.02891',
      'state': 'Sólido',
      'electronConfiguration': '[Rn] 5f³ 6d¹ 7s²',
      'period': 7,
      'electronegativity': 1.38,
      'occurrence': 'Aparece en minerales como la uraninita.',
    }, 6, 9);

    expect(element.atomicMass, '238.02891');
    expect(element.physicalState, 'Sólido');
    expect(element.electronConfiguration, '[Rn] 5f³ 6d¹ 7s²');
    expect(element.group, isNull);
    expect(element.period, 7);
    expect(element.electronegativity, 1.38);
    expect(element.occurrence, contains('uraninita'));
  });

  test('mantiene compatibilidad con registros que aún no tienen detalle', () {
    final element = ElementItem.fromJson({
      'id': 'X',
      'name': 'Ejemplo',
      'symbol': 'X',
      'atomicNumber': 0,
    }, 0, 0);

    expect(element.atomicMass, isEmpty);
    expect(element.group, isNull);
    expect(element.electronegativity, isNull);
  });

  test('conserva los 118 elementos sin duplicar identificadores ni símbolos',
      () async {
    final elements = await ElementsRepository().getAll();
    final uranium = elements.singleWhere((element) => element.id == 'U');

    expect(elements, hasLength(118));
    expect(elements.map((element) => element.id).toSet(), hasLength(118));
    expect(elements.map((element) => element.symbol).toSet(), hasLength(118));
    expect(elements.map((element) => element.atomicNumber).toSet(),
        hasLength(118));
    expect(elements.every((element) => element.id == element.symbol), isTrue);
    expect(uranium.atomicMass, isNotEmpty);
    expect(uranium.physicalState, 'Sólido');
    expect(uranium.electronConfiguration, isNotEmpty);
    expect(uranium.period, 7);
    expect(uranium.group, isNull);
    expect(uranium.occurrence, isNotEmpty);
  });

  test('los valores de la fuente llegan al modelo sin perder tipos', () async {
    final elements = await ElementsRepository().getAll();
    final bySymbol = {for (final element in elements) element.symbol: element};

    expect(bySymbol['He']!.atomicMass, '4.002602');
    expect(bySymbol['He']!.physicalState, 'Gas');
    expect(bySymbol['He']!.electronConfiguration, '1s²');
    expect(bySymbol['He']!.occurrence, contains('gas natural'));
    expect(bySymbol['C']!.electronegativity, 2.55);
    expect(bySymbol['Na']!.electronConfiguration, '[Ne] 3s¹');
    expect(bySymbol['Cl']!.physicalState, 'Gas');
    expect(bySymbol['Cl']!.electronegativity, 3.16);
  });

  test('distingue dato desconocido, no aplicable y pendiente', () async {
    final elements = await ElementsRepository().getAll();
    final bySymbol = {for (final element in elements) element.symbol: element};

    expect(bySymbol['He']!.electronegativity, isNull);
    expect(bySymbol['He']!.propertyStatus['electronegativity'], 'unknown');
    expect(bySymbol['Tc']!.atomicMass, isEmpty);
    expect(bySymbol['Tc']!.propertyStatus['atomicMass'], 'notApplicable');
    expect(bySymbol['La']!.group, isNull);
    expect(bySymbol['Ac']!.group, isNull);
    expect(bySymbol['Og']!.physicalState, 'Gas (predicho)');
    expect(bySymbol['Og']!.occurrence, isEmpty);
  });
}
