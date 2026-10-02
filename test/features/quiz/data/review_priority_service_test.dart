import 'package:chemix/features/progress/data/progress_repository.dart';
import 'package:chemix/features/quiz/data/review_priority_service.dart';
import 'package:chemix/features/quiz/data/review_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('prioriza error reciente, menor acierto y mayor antigüedad', () {
    final items = [
      _item('element:Ca:symbol', 'Ca', 8, 2, '2026-09-18'),
      _item('element:U:symbol', 'U', 3, 2, '2026-09-10'),
      _item('element:H:symbol', 'H', 3, 2, '2026-09-01'),
    ];
    final ordered = ReviewPriorityService.prioritize(
      masteryKeys: items.map((item) => item.key),
      masteryItems: items,
      mistakes: [_mistake('element:Ca:symbol', '2026-09-20')],
    );

    expect(
      ordered,
      ['element:Ca:symbol', 'element:H:symbol', 'element:U:symbol'],
    );
  });

  test('prioriza el compuesto con menor porcentaje de aciertos', () {
    final items = [
      _item('compound:water:formula', 'water', 8, 2, '2026-09-18',
          itemType: 'compound'),
      _item('compound:salt:formula', 'salt', 2, 3, '2026-09-18',
          itemType: 'compound'),
    ];

    final ordered = ReviewPriorityService.prioritize(
      masteryKeys: items.map((item) => item.key),
      masteryItems: items,
      mistakes: const [],
    );

    expect(ordered, ['compound:salt:formula', 'compound:water:formula']);
  });

  test('ordena objetivos del mismo elemento por su propia precisión', () {
    final items = [
      _item('element:Ca:symbol', 'Ca', 9, 1, '2026-09-18'),
      _item('element:Ca:category', 'Ca', 1, 3, '2026-09-18'),
    ];

    final ordered = ReviewPriorityService.prioritize(
      masteryKeys: items.map((item) => item.key),
      masteryItems: items,
      mistakes: const [],
    );

    expect(ordered, ['element:Ca:category', 'element:Ca:symbol']);
  });

  test('un error reciente prevalece sobre un porcentaje menor', () {
    final items = [
      _item('compound:water:formula', 'water', 9, 1, '2026-09-18',
          itemType: 'compound'),
      _item('compound:salt:formula', 'salt', 1, 4, '2026-09-18',
          itemType: 'compound'),
    ];

    final ordered = ReviewPriorityService.prioritize(
      masteryKeys: items.map((item) => item.key),
      masteryItems: items,
      mistakes: [_mistake('compound:water:formula', '2026-09-20')],
    );

    expect(ordered.first, 'compound:water:formula');
  });

  test('una clave sin respuestas usa cero por ciento y mantiene desempate', () {
    final items = [
      _item('compound:water:formula', 'water', 0, 0, '2026-09-18',
          itemType: 'compound'),
      _item('compound:salt:formula', 'salt', 0, 0, '2026-09-18',
          itemType: 'compound'),
    ];

    final ordered = ReviewPriorityService.prioritize(
      masteryKeys: items.map((item) => item.key),
      masteryItems: items,
      mistakes: const [],
    );

    expect(ordered, ['compound:salt:formula', 'compound:water:formula']);
  });

  test('ordenar no modifica las colecciones de progreso recibidas', () {
    final items = [
      _item('compound:water:formula', 'water', 4, 1, '2026-09-18',
          itemType: 'compound'),
      _item('compound:salt:formula', 'salt', 1, 3, '2026-09-17',
          itemType: 'compound'),
    ];
    final keys = items.map((item) => item.key).toList();
    final originalKeys = List<String>.from(keys);
    final originalItems = List<MasteryItem>.from(items);

    ReviewPriorityService.prioritize(
      masteryKeys: keys,
      masteryItems: items,
      mistakes: const [],
    );

    expect(keys, originalKeys);
    expect(items, originalItems);
  });
}

MasteryItem _item(
  String key,
  String id,
  int correct,
  int wrong,
  String date, {
  String itemType = 'element',
}) {
  return MasteryItem(
    key: key,
    itemId: id,
    itemType: itemType,
    questionType: 'symbol',
    topic: 'element:symbol',
    correctCount: correct,
    wrongCount: wrong,
    lastAnsweredAt: date,
    nextReviewAt: date,
    mastery: 0.5,
  );
}

ReviewMistake _mistake(String key, String date) {
  return ReviewMistake(
    masteryKey: key,
    itemId: 'Ca',
    itemType: 'element',
    questionType: 'symbol',
    prompt: '',
    selectedAnswer: '',
    correctAnswer: '',
    explanation: '',
    answeredAt: date,
    count: 1,
  );
}
