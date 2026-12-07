import 'package:equatable/equatable.dart';
import '../../progress/data/progress_repository.dart';
import '../domain/question.dart';

sealed class QuizState extends Equatable {
  @override
  List<Object?> get props => [];
}

class QuizInitial extends QuizState {}

class QuizLocked extends QuizState {
  final String reason;
  final bool showPremiumAction;

  QuizLocked(this.reason, {this.showPremiumAction = false});

  @override
  List<Object?> get props => [reason, showPremiumAction];
}

class QuizLoadFailure extends QuizState {
  final String message;

  QuizLoadFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class QuizInProgress extends QuizState {
  final int index;
  final List<Question> questions;
  final int correctCount;
  final int? selected;
  final int wrongCount;

  /// IDs de elementos respondidos correctamente en este quiz
  final List<String> correctElementIds;
  final List<QuizAnswerRecord> answers;

  QuizInProgress({
    required this.index,
    required this.questions,
    required this.correctCount,
    this.selected,
    this.wrongCount = 0,
    this.correctElementIds = const [],
    this.answers = const [],
  });

  Question get current => questions[index];

  @override
  List<Object?> get props => [
        index,
        questions,
        correctCount,
        selected,
        wrongCount,
        correctElementIds,
        answers,
      ];
}

class QuizCompleted extends QuizState {
  final int score;
  final int total;
  final bool showPremiumInvite;
  final List<String> reinforcedTopics;
  final List<String> pendingTopics;

  QuizCompleted({
    required this.score,
    required this.total,
    this.showPremiumInvite = false,
    this.reinforcedTopics = const [],
    this.pendingTopics = const [],
  });

  @override
  List<Object?> get props => [
        score,
        total,
        showPremiumInvite,
        reinforcedTopics,
        pendingTopics,
      ];
}
