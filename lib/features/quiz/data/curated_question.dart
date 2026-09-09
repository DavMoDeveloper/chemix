import '../domain/question.dart';

class CuratedQuestion {
  final String id;
  final String module;
  final String difficulty;
  final String itemType;
  final List<String> itemIds;
  final String questionType;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final List<String> tags;
  final bool enabled;
  final List<String> learningObjectives;
  final String? imageAsset;

  const CuratedQuestion({
    required this.id,
    required this.module,
    required this.difficulty,
    required this.itemType,
    required this.itemIds,
    required this.questionType,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.tags,
    required this.enabled,
    required this.learningObjectives,
    this.imageAsset,
  });

  factory CuratedQuestion.fromJson(Map<String, dynamic> json) {
    return CuratedQuestion(
      id: (json['id'] ?? '').toString().trim(),
      module: (json['module'] ?? '').toString().trim(),
      difficulty: (json['difficulty'] ?? '').toString().trim(),
      itemType: (json['itemType'] ?? '').toString().trim(),
      itemIds: _stringList(json['itemIds']),
      questionType: (json['questionType'] ?? '').toString().trim(),
      prompt: (json['prompt'] ?? '').toString().trim(),
      options: _stringList(json['options']),
      correctIndex: (json['correctIndex'] as num?)?.toInt() ?? -1,
      explanation: (json['explanation'] ?? '').toString().trim(),
      tags: _stringList(json['tags']),
      enabled: json['enabled'] as bool? ?? true,
      learningObjectives: _stringList(
        json['learningObjectives'],
      ),
      imageAsset: _nullableString(json['imageAsset']),
    );
  }

  String get primaryItemId => itemIds.isEmpty ? id : itemIds.first;

  String get correctAnswer {
    if (correctIndex < 0 || correctIndex >= options.length) {
      return '';
    }

    return options[correctIndex];
  }

  Question toQuestion() {
    if (itemIds.isEmpty) {
      throw StateError(
        'No se puede convertir "$id": itemIds está vacío.',
      );
    }

    if (correctIndex < 0 || correctIndex >= options.length) {
      throw StateError(
        'No se puede convertir "$id": correctIndex es inválido.',
      );
    }

    return Question(
      questionId: id,
      itemId: primaryItemId,
      itemIds: itemIds,
      itemType: itemType,
      questionType: questionType,
      prompt: prompt,
      options: options,
      correctIndex: correctIndex,
      explanation: explanation,
      source: 'curated',
      difficulty: difficulty,
      learningObjectives: learningObjectives,
      imageAsset: imageAsset,
    );
  }

  static List<String> _stringList(Object? value) {
    if (value is! List) {
      return const [];
    }

    return value
        .map((item) => item.toString().trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }

  static String? _nullableString(Object? value) {
    if (value == null) {
      return null;
    }

    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }
}
