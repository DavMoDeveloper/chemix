import 'dart:math';

import 'package:chemix/features/quiz/domain/question.dart';
import 'package:chemix/features/quiz/domain/quiz_selection_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('QuizSelectionService', () {
    test('selecciona el total solicitado', () {
      final selected = QuizSelectionService.select(
        generatedQuestions: _questions(
          count: 20,
          source: 'generated',
        ),
        curatedQuestions: _questions(
          count: 6,
          source: 'curated',
        ),
        total: 10,
        random: Random(42),
      );

      expect(selected, hasLength(10));
    });

    test('incluye como máximo tres editoriales por defecto', () {
      final selected = QuizSelectionService.select(
        generatedQuestions: _questions(
          count: 20,
          source: 'generated',
        ),
        curatedQuestions: _questions(
          count: 6,
          source: 'curated',
        ),
        total: 10,
        random: Random(42),
      );

      final curatedCount =
          selected.where((question) => question.source == 'curated').length;

      expect(curatedCount, 3);
    });

    test('respeta un límite editorial personalizado', () {
      final selected = QuizSelectionService.select(
        generatedQuestions: _questions(
          count: 20,
          source: 'generated',
        ),
        curatedQuestions: _questions(
          count: 6,
          source: 'curated',
        ),
        total: 10,
        maxCurated: 2,
        random: Random(42),
      );

      final curatedCount =
          selected.where((question) => question.source == 'curated').length;

      expect(curatedCount, 2);
    });

    test('evita ids y preguntas duplicadas', () {
      final generated = [
        _question(
          id: 'generated-01',
          source: 'generated',
          prompt: 'Pregunta duplicada',
        ),
        _question(
          id: 'generated-02',
          source: 'generated',
        ),
        _question(
          id: 'generated-03',
          source: 'generated',
        ),
        _question(
          id: 'generated-04',
          source: 'generated',
        ),
      ];

      final curated = [
        _question(
          id: 'curated-01',
          source: 'curated',
          prompt: ' pregunta DUPLICADA ',
        ),
        _question(
          id: 'curated-02',
          source: 'curated',
        ),
      ];

      final selected = QuizSelectionService.select(
        generatedQuestions: generated,
        curatedQuestions: curated,
        total: 4,
        maxCurated: 2,
        random: Random(42),
      );

      final normalizedPrompts = selected
          .map((question) => question.prompt.trim().toLowerCase())
          .toList();

      expect(selected, hasLength(4));
      expect(
        normalizedPrompts.where(
          (prompt) => prompt == 'pregunta duplicada',
        ),
        hasLength(1),
      );
      expect(
        selected.map((question) => question.stableId).toSet(),
        hasLength(selected.length),
      );
    });

    test('usa más editoriales si no hay suficientes generadas', () {
      final selected = QuizSelectionService.select(
        generatedQuestions: _questions(
          count: 1,
          source: 'generated',
        ),
        curatedQuestions: _questions(
          count: 5,
          source: 'curated',
        ),
        total: 4,
        maxCurated: 1,
        random: Random(42),
      );

      final curatedCount =
          selected.where((question) => question.source == 'curated').length;

      expect(selected, hasLength(4));
      expect(curatedCount, 3);
    });

    test('funciona cuando no hay preguntas editoriales', () {
      final selected = QuizSelectionService.select(
        generatedQuestions: _questions(
          count: 10,
          source: 'generated',
        ),
        curatedQuestions: const [],
        total: 5,
        random: Random(42),
      );

      expect(selected, hasLength(5));
      expect(
        selected.every(
          (question) => question.source == 'generated',
        ),
        isTrue,
      );
    });

    test('es reproducible con la misma semilla', () {
      final generated = _questions(
        count: 20,
        source: 'generated',
      );
      final curated = _questions(
        count: 6,
        source: 'curated',
      );

      final first = QuizSelectionService.select(
        generatedQuestions: generated,
        curatedQuestions: curated,
        total: 10,
        random: Random(42),
      );

      final second = QuizSelectionService.select(
        generatedQuestions: generated,
        curatedQuestions: curated,
        total: 10,
        random: Random(42),
      );

      expect(
        first.map((question) => question.stableId).toList(),
        second.map((question) => question.stableId).toList(),
      );
    });

    test('devuelve una lista vacía cuando total no es positivo', () {
      final selected = QuizSelectionService.select(
        generatedQuestions: _questions(
          count: 10,
          source: 'generated',
        ),
        curatedQuestions: _questions(
          count: 5,
          source: 'curated',
        ),
        total: 0,
        random: Random(42),
      );

      expect(selected, isEmpty);
    });

    test('prioriza objetivos débiles sin ocupar más de la mitad del quiz', () {
      final generated = _questions(
        count: 12,
        source: 'generated',
      );
      final priorityKeys =
          generated.take(8).map((question) => question.masteryKey).toSet();

      final selected = QuizSelectionService.select(
        generatedQuestions: generated,
        curatedQuestions: const [],
        total: 6,
        priorityMasteryKeys: priorityKeys,
        random: Random(42),
      );

      final prioritized = selected.where(
        (question) => question.masteryKeys.any(priorityKeys.contains),
      );

      expect(selected, hasLength(6));
      expect(prioritized, hasLength(3));
    });

    test('completa el quiz con prioritarias si no existen alternativas', () {
      final generated = _questions(
        count: 6,
        source: 'generated',
      );

      final selected = QuizSelectionService.select(
        generatedQuestions: generated,
        curatedQuestions: const [],
        total: 6,
        priorityMasteryKeys:
            generated.map((question) => question.masteryKey).toSet(),
        random: Random(42),
      );

      expect(selected, hasLength(6));
      expect(
        selected.map((question) => question.stableId).toSet(),
        hasLength(6),
      );
    });
  });

  test('distribuye diez preguntas en 4 básicas, 4 intermedias y 2 avanzadas',
      () {
    final generated = [
      ..._questions(
        count: 10,
        source: 'generated',
        difficulty: 'basic',
      ),
      ..._questions(
        count: 10,
        source: 'generated',
        difficulty: 'intermediate',
      ),
      ..._questions(
        count: 10,
        source: 'generated',
        difficulty: 'advanced',
      ),
    ];

    final selected = QuizSelectionService.select(
      generatedQuestions: generated,
      curatedQuestions: const [],
      total: 10,
      random: Random(42),
    );

    int countDifficulty(String difficulty) {
      return selected
          .where(
            (question) => question.resolvedDifficulty == difficulty,
          )
          .length;
    }

    expect(countDifficulty('basic'), 4);
    expect(countDifficulty('intermediate'), 4);
    expect(countDifficulty('advanced'), 2);
  });
}

List<Question> _questions({
  required int count,
  required String source,
  String difficulty = 'basic',
}) {
  return List.generate(
    count,
    (index) => _question(
      id: '$source-$difficulty-$index',
      source: source,
      difficulty: difficulty,
    ),
  );
}

Question _question({
  required String id,
  required String source,
  String? prompt,
  String difficulty = 'basic',
}) {
  return Question(
    questionId: source == 'curated' ? id : null,
    itemId: id,
    itemIds: [id],
    itemType: 'element',
    questionType: 'test',
    prompt: prompt ?? 'Pregunta $id',
    options: const ['A', 'B', 'C', 'D'],
    correctIndex: 0,
    explanation: 'Explicación de prueba.',
    source: source,
    difficulty: difficulty,
  );
}
