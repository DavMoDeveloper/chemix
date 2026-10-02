import 'dart:math';

import 'package:chemix/features/elements/data/elements_repository.dart';
import 'package:chemix/features/quiz/domain/quiz_generator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('filtra las preguntas generadas por elemento sin perder distractores',
      () {
    final questions = QuizGenerator.generate(
      elements: _elements,
      compounds: const [],
      mode: QuizMode.elementsBasics,
      targetElementId: 'H',
      total: null,
      random: Random(42),
    );

    expect(questions, isNotEmpty);
    expect(
      questions.every(
        (question) =>
            question.itemType == 'element' && question.allItemIds.contains('H'),
      ),
      isTrue,
    );
    expect(
      questions.every((question) => question.options.length == 4),
      isTrue,
    );
  });
}

const _elements = [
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
    id: 'He',
    name: 'Helio',
    symbol: 'He',
    atomicNumber: 2,
    category: 'Gas noble',
    summary: '',
    uses: [],
    funFact: '',
    x: 18,
    y: 1,
  ),
  ElementItem(
    id: 'Li',
    name: 'Litio',
    symbol: 'Li',
    atomicNumber: 3,
    category: 'Metal alcalino',
    summary: '',
    uses: [],
    funFact: '',
    x: 1,
    y: 2,
  ),
  ElementItem(
    id: 'Be',
    name: 'Berilio',
    symbol: 'Be',
    atomicNumber: 4,
    category: 'Metal alcalinotérreo',
    summary: '',
    uses: [],
    funFact: '',
    x: 2,
    y: 2,
  ),
];
