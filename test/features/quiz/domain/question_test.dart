import 'package:chemix/features/quiz/domain/question.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Question.resolvedDifficulty', () {
    test('respeta la dificultad editorial configurada', () {
      final question = _question(
        questionType: 'curated_symbol',
        difficulty: 'basic',
      );

      expect(question.resolvedDifficulty, 'basic');
    });

    test('clasifica símbolos como básicos', () {
      final question = _question(
        questionType: 'name_to_symbol',
      );

      expect(question.resolvedDifficulty, 'basic');
    });

    test('clasifica categorías como intermedias', () {
      final question = _question(
        questionType: 'shared_category',
      );

      expect(question.resolvedDifficulty, 'intermediate');
    });

    test('clasifica masa molar como avanzada', () {
      final question = _question(
        questionType: 'molar_mass',
      );

      expect(question.resolvedDifficulty, 'advanced');
    });

    test('clasifica tipos desconocidos como intermedios', () {
      final question = _question(
        questionType: 'unknown_type',
      );

      expect(question.resolvedDifficulty, 'intermediate');
    });

    test('normaliza la dificultad configurada', () {
      final question = _question(
        questionType: 'molar_mass',
        difficulty: ' BASIC ',
      );

      expect(question.resolvedDifficulty, 'basic');
    });

    test('genera una clave de dominio por cada itemId', () {
      final question = Question(
        itemId: 'He',
        itemIds: const ['He', 'Ne'],
        itemType: 'element',
        questionType: 'shared_category',
        prompt: '¿Qué categoría comparten?',
        options: const [
          'Gas noble',
          'Halógeno',
          'Metaloide',
          'No metal',
        ],
        correctIndex: 0,
        explanation: 'Ambos son gases nobles.',
      );

      expect(
        question.masteryKeys,
        [
          'element:He:shared_category',
          'element:Ne:shared_category',
        ],
      );

      expect(
        question.masteryKey,
        'element:He:shared_category',
      );
    });
    test('prioriza objetivos educativos explícitos', () {
      final question = Question(
        itemId: 'He',
        itemIds: const ['He', 'Ne'],
        itemType: 'element',
        questionType: 'shared_category',
        prompt: '¿Qué categoría comparten?',
        options: const [
          'Gas noble',
          'Halógeno',
          'Metaloide',
          'No metal',
        ],
        correctIndex: 0,
        explanation: 'Ambos son gases nobles.',
        learningObjectives: const [
          'category:noble-gas',
          'element:He:category',
          'element:Ne:category',
        ],
      );

      expect(
        question.masteryKeys,
        [
          'category:noble-gas',
          'element:He:category',
          'element:Ne:category',
        ],
      );
    });
  });
}

Question _question({
  required String questionType,
  String difficulty = 'unspecified',
}) {
  return Question(
    itemId: 'test-item',
    itemType: 'element',
    questionType: questionType,
    prompt: 'Pregunta de prueba',
    options: const ['A', 'B', 'C', 'D'],
    correctIndex: 0,
    explanation: 'Explicación de prueba',
    difficulty: difficulty,
  );
}
