import '../data/progress_repository.dart';

enum ElementLearningStatus {
  newElement,
  learning,
  inProgress,
  mastered,
}

extension ElementLearningStatusLabel on ElementLearningStatus {
  String get label => switch (this) {
        ElementLearningStatus.newElement => 'Nuevo',
        ElementLearningStatus.learning => 'Aprendiendo',
        ElementLearningStatus.inProgress => 'En progreso',
        ElementLearningStatus.mastered => 'Dominado',
      };
}

class ElementProgress {
  final String elementId;
  final int answeredCount;
  final int correctCount;
  final int incorrectCount;
  final DateTime? lastPracticedAt;

  const ElementProgress({
    required this.elementId,
    required this.answeredCount,
    required this.correctCount,
    required this.incorrectCount,
    required this.lastPracticedAt,
  });

  double get accuracy => answeredCount == 0 ? 0 : correctCount / answeredCount;

  ElementLearningStatus get status => ElementProgressRules.classify(this);
}

class ElementProgressRules {
  const ElementProgressRules._();

  static const minimumAnswers = 3;
  static const minimumMasteredAnswers = 5;
  static const learningThreshold = 0.70;
  static const masteredThreshold = 0.90;

  static ElementLearningStatus classify(ElementProgress progress) {
    if (progress.answeredCount < minimumAnswers) {
      return ElementLearningStatus.newElement;
    }
    if (progress.accuracy < learningThreshold) {
      return ElementLearningStatus.learning;
    }
    if (progress.accuracy >= masteredThreshold &&
        progress.answeredCount >= minimumMasteredAnswers) {
      return ElementLearningStatus.mastered;
    }
    return ElementLearningStatus.inProgress;
  }
}

class ElementProgressAggregator {
  const ElementProgressAggregator._();

  static List<ElementProgress> fromMasteryItems(
    Iterable<MasteryItem> masteryItems,
  ) {
    final grouped = <String, List<MasteryItem>>{};
    for (final item in masteryItems.where(
      (item) => item.itemType == 'element' && item.itemId.isNotEmpty,
    )) {
      grouped.putIfAbsent(item.itemId, () => []).add(item);
    }

    return grouped.entries.map((entry) {
      final items = entry.value;
      final correct = items.fold<int>(
        0,
        (total, item) => total + item.correctCount,
      );
      final incorrect = items.fold<int>(
        0,
        (total, item) => total + item.wrongCount,
      );
      DateTime? lastPracticedAt;
      for (final item in items) {
        final date = DateTime.tryParse(item.lastAnsweredAt ?? '');
        if (date != null &&
            (lastPracticedAt == null || date.isAfter(lastPracticedAt))) {
          lastPracticedAt = date;
        }
      }
      return ElementProgress(
        elementId: entry.key,
        answeredCount: correct + incorrect,
        correctCount: correct,
        incorrectCount: incorrect,
        lastPracticedAt: lastPracticedAt,
      );
    }).toList(growable: false);
  }

  static List<ElementProgress> weakest(
    Iterable<MasteryItem> masteryItems, {
    int limit = 4,
  }) {
    final result = fromMasteryItems(masteryItems)
        .where(
          (item) =>
              item.answeredCount >= ElementProgressRules.minimumAnswers &&
              item.status != ElementLearningStatus.mastered,
        )
        .toList()
      ..sort((a, b) {
        final accuracy = a.accuracy.compareTo(b.accuracy);
        if (accuracy != 0) return accuracy;
        final incorrect = b.incorrectCount.compareTo(a.incorrectCount);
        if (incorrect != 0) return incorrect;
        return a.elementId.compareTo(b.elementId);
      });
    return result.take(limit).toList(growable: false);
  }
}
