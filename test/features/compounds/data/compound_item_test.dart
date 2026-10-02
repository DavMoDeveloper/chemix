import 'package:chemix/features/compounds/data/compound_item.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('deserializa y serializa el esquema estructurado de Compound', () {
    final json = <String, dynamic>{
      'id': 'water',
      'name': 'Agua',
      'commonName': 'Agua',
      'formula': 'H2O',
      'organicType': 'inorganic',
      'family': 'Óxido',
      'difficulty': 'basic',
      'state': 'Líquido',
      'composition': [
        {'element': 'Hidrógeno', 'symbol': 'H', 'count': 2},
        {'element': 'Oxígeno', 'symbol': 'O', 'count': 1},
      ],
      'molarMass': {'value': 18.015, 'unit': 'g/mol'},
      'summary': 'Molécula esencial.',
      'properties': {
        'color': 'Incolora',
        'odor': 'Inodora',
        'solubility': 'Buen disolvente polar',
        'physical': ['Incolora'],
        'chemical': ['Polar'],
      },
      'uses': ['Hidratación'],
      'everydayExamples': ['Agua potable'],
      'safety': {'level': 'low', 'description': 'Generalmente segura.'},
      'funFact': 'Se expande al congelarse.',
      'learningTags': ['óxidos'],
      'quizData': {
        'enabled': true,
        'questionTypes': ['formula'],
      },
    };

    final compound = CompoundItem.fromJson(json);

    expect(compound.family, 'Óxido');
    expect(compound.composition.first.count, 2);
    expect(compound.molarMass.value, 18.015);
    expect(compound.formattedMolarMass, '18.015 g/mol');
    expect(compound.safety.description, 'Generalmente segura.');
    expect(compound.toJson(), json);
  });
}
