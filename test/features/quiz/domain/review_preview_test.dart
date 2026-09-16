import 'package:chemix/features/quiz/domain/review_preview.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('combina claves, elimina duplicados y obtiene los temas', () {
    final preview = ReviewPreview.fromMasteryKeys([
      'element:H:symbol_to_name',
      'element:He:symbol_to_name',
      'compound:water:molar_mass',
      'compound:water:molar_mass',
    ]);

    expect(preview.pendingCount, 3);
    expect(
      preview.topics,
      ['Masas molares', 'Símbolo a nombre'],
    );
  });

  test('ignora claves vacías y representa un repaso al día', () {
    final preview = ReviewPreview.fromMasteryKeys(['', '   ']);

    expect(preview.isEmpty, isTrue);
    expect(preview.pendingCount, 0);
    expect(preview.topics, isEmpty);
  });
}
