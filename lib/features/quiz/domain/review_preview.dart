import '../../progress/domain/quiz_topic_labels.dart';

class ReviewPreview {
  final Set<String> masteryKeys;
  final List<String> prioritizedMasteryKeys;
  final List<String> topics;

  const ReviewPreview({
    required this.masteryKeys,
    required this.prioritizedMasteryKeys,
    required this.topics,
  });

  factory ReviewPreview.fromMasteryKeys(Iterable<String> keys) {
    final masteryKeys = keys.where((key) => key.trim().isNotEmpty).toSet();
    final topics = masteryKeys.map(_topicForMasteryKey).toSet().toList()
      ..sort();
    return ReviewPreview(
      masteryKeys: Set.unmodifiable(masteryKeys),
      prioritizedMasteryKeys: List.unmodifiable(masteryKeys),
      topics: List.unmodifiable(topics),
    );
  }

  int get pendingCount => masteryKeys.length;
  bool get isEmpty => masteryKeys.isEmpty;

  static String _topicForMasteryKey(String masteryKey) {
    final parts = masteryKey.split(':');
    if (parts.length < 3) return QuizTopicLabels.labelFor(masteryKey);
    return QuizTopicLabels.labelFor(
      '${parts.first}:${parts.sublist(2).join(':')}',
    );
  }
}
