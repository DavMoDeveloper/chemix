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
  final List<String> learningObjectives;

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
    this.learningObjectives = const [],
  });

  String get elementId => itemId;
  String get masteryKey => masteryKeys.first;

  List<String> get masteryKeys {
    final configured = learningObjectives
        .map((objective) => objective.trim())
        .where((objective) => objective.isNotEmpty)
        .toSet()
        .toList();

    if (configured.isNotEmpty) {
      return configured;
    }

    return allItemIds
        .map((id) => '$itemType:$id:$questionType')
        .toSet()
        .toList();
  }

  String get topicKey => '$itemType:$questionType';
  String get correctAnswer => options[correctIndex];
  String get stableId => questionId ?? masteryKey;

  List<String> get allItemIds {
    if (itemIds.isEmpty) {
      return [itemId];
    }

    return itemIds;
  }

  String get resolvedDifficulty {
    final configured = difficulty.trim().toLowerCase();

    if (configured == 'basic' ||
        configured == 'intermediate' ||
        configured == 'advanced') {
      return configured;
    }

    return switch (questionType) {
      'symbol_to_name' ||
      'name_to_symbol' ||
      'atomic_number' ||
      'atomic_number_to_element' ||
      'formula_to_name' ||
      'name_to_formula' =>
        'basic',
      'category' ||
      'category_to_element' ||
      'shared_category' ||
      'element_use' ||
      'use_to_element' ||
      'compound_category' ||
      'compound_use' ||
      'state' =>
        'intermediate',
      'safety' || 'molar_mass' => 'advanced',
      _ => 'intermediate',
    };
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
        learningObjectives,
      ];
}
