import 'dart:math';

import 'question.dart';

class QuizSelectionService {
  const QuizSelectionService._();

  static List<Question> select({
    required List<Question> generatedQuestions,
    required List<Question> curatedQuestions,
    int total = 10,
    int maxCurated = 3,
    Random? random,
  }) {
    if (total <= 0) {
      return const [];
    }

    final rng = random ?? Random();

    final generated = [...generatedQuestions]..shuffle(rng);
    final curated = [...curatedQuestions]..shuffle(rng);

    final selected = <Question>[];
    final selectedIds = <String>{};
    final selectedPrompts = <String>{};

    bool tryAdd(Question question) {
      final normalizedPrompt = _normalizePrompt(question.prompt);

      if (selectedIds.contains(question.stableId) ||
          selectedPrompts.contains(normalizedPrompt)) {
        return false;
      }

      selected.add(question);
      selectedIds.add(question.stableId);
      selectedPrompts.add(normalizedPrompt);
      return true;
    }

    final curatedTarget = maxCurated.clamp(0, total);

    for (final question in curated) {
      if (selected.length >= curatedTarget) {
        break;
      }

      tryAdd(question);
    }

    for (final question in generated) {
      if (selected.length >= total) {
        break;
      }

      tryAdd(question);
    }

    // Si no hay suficientes preguntas generadas, completa con las
    // editoriales que quedaron fuera del límite inicial.
    if (selected.length < total) {
      for (final question in curated) {
        if (selected.length >= total) {
          break;
        }

        tryAdd(question);
      }
    }

    selected.shuffle(rng);
    return List.unmodifiable(selected);
  }

  static String _normalizePrompt(String prompt) {
    return prompt.trim().toLowerCase();
  }
}
