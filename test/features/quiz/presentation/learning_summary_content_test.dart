import 'package:chemix/features/quiz/presentation/learning_summary_content.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LearningSummaryContent.forCompound', () {
    test('omite seguridad en preguntas de seguridad', () {
      final lines = _compoundLines('safety');

      expect(lines, isNot(contains(startsWith('Seguridad:'))));
      expect(lines, contains(startsWith('Tipo:')));
      expect(lines, contains(startsWith('Usos:')));
    });

    test('omite usos en preguntas sobre usos', () {
      final lines = _compoundLines('compound_use');

      expect(lines, isNot(contains(startsWith('Usos:'))));
      expect(lines, contains(startsWith('Seguridad:')));
    });

    test('omite el tipo en preguntas de categoría', () {
      final lines = _compoundLines('curated_compound_category');

      expect(lines, isNot(contains(startsWith('Tipo:'))));
      expect(lines, contains(startsWith('Usos:')));
    });

    test('omite campos vacíos', () {
      final lines = LearningSummaryContent.forCompound(
        questionType: 'name_to_formula',
        summary: '',
        category: '',
        uses: const [],
        safety: '',
      );

      expect(lines, isEmpty);
    });
  });

  group('LearningSummaryContent.forElement', () {
    test('omite categoría en preguntas de categorías', () {
      final lines = _elementLines('category_to_element');

      expect(lines, isNot(contains(startsWith('Categoría:'))));
      expect(lines, contains(startsWith('Usos:')));
    });

    test('omite usos en preguntas sobre usos', () {
      final lines = _elementLines('use_to_element');

      expect(lines, isNot(contains(startsWith('Usos:'))));
      expect(lines, contains(startsWith('Categoría:')));
    });
  });
}

List<String> _compoundLines(String questionType) {
  return LearningSummaryContent.forCompound(
    questionType: questionType,
    summary: 'Resumen',
    category: 'Alcohol',
    uses: const ['Disolvente'],
    safety: 'Inflamable',
  );
}

List<String> _elementLines(String questionType) {
  return LearningSummaryContent.forElement(
    questionType: questionType,
    summary: 'Resumen',
    category: 'Metal',
    uses: const ['Aleaciones'],
    funFact: 'Dato',
  );
}
