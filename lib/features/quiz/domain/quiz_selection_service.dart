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
    final difficultyCounts = <String, int>{
      'basic': 0,
      'intermediate': 0,
      'advanced': 0,
    };

    final targets = _difficultyTargets(total);
    final curatedLimit = maxCurated.clamp(0, total).toInt();
    var curatedCount = 0;

    bool tryAdd(
      Question question, {
      bool enforceDifficultyTarget = false,
      bool enforceCuratedLimit = false,
    }) {
      if (selected.length >= total) {
        return false;
      }

      final normalizedPrompt = _normalizePrompt(question.prompt);
      final difficulty = question.resolvedDifficulty;

      if (selectedIds.contains(question.stableId) ||
          selectedPrompts.contains(normalizedPrompt)) {
        return false;
      }

      if (enforceDifficultyTarget &&
          difficultyCounts[difficulty]! >= targets[difficulty]!) {
        return false;
      }

      if (enforceCuratedLimit &&
          question.source == 'curated' &&
          curatedCount >= curatedLimit) {
        return false;
      }

      selected.add(question);
      selectedIds.add(question.stableId);
      selectedPrompts.add(normalizedPrompt);
      difficultyCounts[difficulty] = difficultyCounts[difficulty]! + 1;

      if (question.source == 'curated') {
        curatedCount++;
      }

      return true;
    }

    // Primero reserva contenido editorial sin exceder los objetivos
    // de dificultad ni el límite editorial.
    for (final question in curated) {
      if (curatedCount >= curatedLimit) {
        break;
      }

      tryAdd(
        question,
        enforceDifficultyTarget: true,
        enforceCuratedLimit: true,
      );
    }

    // Después completa cada nivel con preguntas generadas.
    for (final difficulty in [
      'basic',
      'intermediate',
      'advanced',
    ]) {
      for (final question in generated) {
        if (difficultyCounts[difficulty]! >= targets[difficulty]!) {
          break;
        }

        if (question.resolvedDifficulty != difficulty) {
          continue;
        }

        tryAdd(
          question,
          enforceDifficultyTarget: true,
        );
      }
    }

    // Si faltan preguntas porque un nivel no tenía suficientes,
    // completa con cualquier pregunta generada disponible.
    if (selected.length < total) {
      for (final question in generated) {
        if (selected.length >= total) {
          break;
        }

        tryAdd(question);
      }
    }

    // Respeta todavía el límite editorial durante el primer respaldo.
    if (selected.length < total) {
      for (final question in curated) {
        if (selected.length >= total) {
          break;
        }

        tryAdd(
          question,
          enforceCuratedLimit: true,
        );
      }
    }

    // Como último recurso, supera el límite editorial para no entregar
    // un quiz incompleto.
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

  static Map<String, int> _difficultyTargets(int total) {
    const pattern = [
      'basic',
      'intermediate',
      'basic',
      'intermediate',
      'advanced',
    ];

    final targets = {
      'basic': 0,
      'intermediate': 0,
      'advanced': 0,
    };

    for (var index = 0; index < total; index++) {
      final difficulty = pattern[index % pattern.length];
      targets[difficulty] = targets[difficulty]! + 1;
    }

    return targets;
  }

  static String _normalizePrompt(String prompt) {
    return prompt.trim().toLowerCase();
  }
}
