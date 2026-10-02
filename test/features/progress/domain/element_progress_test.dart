import 'package:chemix/features/progress/data/progress_repository.dart';
import 'package:chemix/features/progress/domain/element_progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ElementProgressRules', () {
    ElementProgress progress(int correct, int incorrect) => ElementProgress(
          elementId: 'Ca',
          answeredCount: correct + incorrect,
          correctCount: correct,
          incorrectCount: incorrect,
          lastPracticedAt: null,
        );

    test('clasifica con las reglas educativas configurables', () {
      expect(progress(1, 1).status, ElementLearningStatus.newElement);
      expect(progress(2, 1).status, ElementLearningStatus.learning);
      expect(progress(4, 1).status, ElementLearningStatus.inProgress);
      expect(progress(4, 0).status, ElementLearningStatus.inProgress);
      expect(progress(9, 1).status, ElementLearningStatus.mastered);
    });
  });

  test('agrega respuestas y conserva la práctica más reciente', () {
    final result = ElementProgressAggregator.fromMasteryItems([
      _item('element:Ca:symbol', correct: 2, wrong: 1, date: '2026-09-18'),
      _item('element:Ca:use', correct: 1, wrong: 1, date: '2026-09-20'),
    ]).single;

    expect(result.elementId, 'Ca');
    expect(result.answeredCount, 5);
    expect(result.correctCount, 3);
    expect(result.incorrectCount, 2);
    expect(result.accuracy, 0.6);
    expect(result.lastPracticedAt, DateTime(2026, 9, 20));
  });
}

MasteryItem _item(
  String key, {
  required int correct,
  required int wrong,
  required String date,
}) {
  return MasteryItem(
    key: key,
    itemId: 'Ca',
    itemType: 'element',
    questionType: key.split(':').last,
    topic: 'element:${key.split(':').last}',
    correctCount: correct,
    wrongCount: wrong,
    lastAnsweredAt: date,
    nextReviewAt: date,
    mastery: 0.5,
  );
}
