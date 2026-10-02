import '../../progress/data/progress_repository.dart';
import 'review_service.dart';

class ReviewPriorityService {
  const ReviewPriorityService._();

  static List<String> prioritize({
    required Iterable<String> masteryKeys,
    required Iterable<ReviewMistake> mistakes,
    required Iterable<MasteryItem> masteryItems,
  }) {
    final keys = masteryKeys.where((key) => key.trim().isNotEmpty).toSet();
    final mistakesByKey = {
      for (final mistake in mistakes) mistake.masteryKey: mistake,
    };
    final masteryByKey = {
      for (final item in masteryItems) item.key: item,
    };
    final result = keys.toList();
    result.sort((a, b) {
      final mistakeA = mistakesByKey[a];
      final mistakeB = mistakesByKey[b];
      if ((mistakeA != null) != (mistakeB != null)) {
        return mistakeA != null ? -1 : 1;
      }
      if (mistakeA != null && mistakeB != null) {
        final recent = _date(mistakeB.answeredAt).compareTo(
          _date(mistakeA.answeredAt),
        );
        if (recent != 0) return recent;
      }

      final itemA = masteryByKey[a];
      final itemB = masteryByKey[b];
      final accuracyA = _accuracy(itemA);
      final accuracyB = _accuracy(itemB);
      final accuracy = accuracyA.compareTo(accuracyB);
      if (accuracy != 0) return accuracy;

      final lastA = _date(itemA?.lastAnsweredAt);
      final lastB = _date(itemB?.lastAnsweredAt);
      final stale = lastA.compareTo(lastB);
      if (stale != 0) return stale;
      return a.compareTo(b);
    });
    return List.unmodifiable(result);
  }

  static DateTime _date(String? value) =>
      DateTime.tryParse(value ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);

  // A key without persisted answers is treated as 0% accurate so it is not
  // incorrectly ranked as mastered. Accuracy is intentionally per masteryKey.
  static double _accuracy(MasteryItem? item) {
    if (item == null) return 0;
    final answeredCount = item.correctCount + item.wrongCount;
    if (answeredCount == 0) return 0;
    return item.correctCount / answeredCount;
  }
}
