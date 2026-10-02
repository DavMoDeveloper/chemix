import 'package:equatable/equatable.dart';
import '../domain/quiz_generator.dart';

sealed class QuizEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class QuizStarted extends QuizEvent {
  final QuizMode mode;
  final String? targetElementId;

  QuizStarted({
    this.mode = QuizMode.mixed,
    this.targetElementId,
  });

  @override
  List<Object?> get props => [mode, targetElementId];
}

class AnswerSelected extends QuizEvent {
  final int index;
  AnswerSelected(this.index);

  @override
  List<Object?> get props => [index];
}

class NextQuestion extends QuizEvent {}

class QuizFinished extends QuizEvent {}

class QuizAbandoned extends QuizEvent {}

class ReviewQuizStarted extends QuizEvent {
  final QuizMode mode;
  final Set<String>? targetMasteryKeys;
  final List<String>? prioritizedMasteryKeys;

  ReviewQuizStarted({
    this.mode = QuizMode.reviewDue,
    this.targetMasteryKeys,
    this.prioritizedMasteryKeys,
  });

  @override
  List<Object?> get props => [mode, targetMasteryKeys, prioritizedMasteryKeys];
}
