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
      'group': 3,
      'period': 7,
      'electronegativity': 1.38,
      'occurrence': 'Aparece en minerales como la uraninita.',
    }, 6, 9);

    expect(element.atomicMass, '238.02891');
    expect(element.physicalState, 'Sólido');
    expect(element.electronConfiguration, '[Rn] 5f³ 6d¹ 7s²');
    expect(element.group, 3);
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

  test('conserva los 118 elementos y carga una ficha enriquecida', () async {
    final elements = await ElementsRepository().getAll();
    final uranium = elements.singleWhere((element) => element.id == 'U');

    expect(elements, hasLength(118));
    expect(uranium.atomicMass, isNotEmpty);
    expect(uranium.physicalState, 'Sólido');
    expect(uranium.electronConfiguration, isNotEmpty);
    expect(uranium.period, 7);
    expect(uranium.occurrence, isNotEmpty);
  });
}
