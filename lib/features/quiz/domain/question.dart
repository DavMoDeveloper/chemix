import 'package:equatable/equatable.dart';

class Question extends Equatable {
  final String itemId;
  final String itemType; // element | compound
  final String questionType;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String? questionId;
  final List<String> itemIds;
  final String source;
  final String difficulty;
  final String? imageAsset;

  const Question({
    required this.itemId,
    required this.itemType,
    required this.questionType,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.questionId,
    this.itemIds = const [],
    this.source = 'generated',
    this.difficulty = 'unspecified',
    this.imageAsset,
  });

  String get elementId => itemId;
  String get masteryKey => '$itemType:$itemId:$questionType';
  String get topicKey => '$itemType:$questionType';
  String get correctAnswer => options[correctIndex];
  String get stableId => questionId ?? masteryKey;

  List<String> get allItemIds {
    if (itemIds.isEmpty) {
      return [itemId];
    }

    return itemIds;
  }

  @override
  List<Object?> get props => [
        itemId,
        itemType,
        questionType,
        prompt,
        options,
        correctIndex,
        explanation,
        questionId,
        itemIds,
        source,
        difficulty,
        imageAsset,
      ];
}
