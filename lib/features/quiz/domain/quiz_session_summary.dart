import '../../progress/data/progress_repository.dart';
import '../../progress/domain/quiz_topic_labels.dart';

class QuizSessionSummary {
  final List<String> reinforcedTopics;
  final List<String> pendingTopics;

  const QuizSessionSummary({
    this.reinforcedTopics = const [],
    this.pendingTopics = const [],
  });

  factory QuizSessionSummary.fromAnswers(
    Iterable<QuizAnswerRecord> answers,
  ) {
    final reinforced = <String>{};
    final pending = <String>{};

    for (final answer in answers) {
      final topic = QuizTopicLabels.labelFor(answer.question.topicKey);
      if (answer.isCorrect) {
        reinforced.add(topic);
      } else {
        pending.add(topic);
      }
    }

    reinforced.removeAll(pending);

    return QuizSessionSummary(
      reinforcedTopics: (reinforced.toList()..sort()),
      pendingTopics: (pending.toList()..sort()),
    );
  }
}
