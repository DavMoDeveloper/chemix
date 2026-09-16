import 'curated_question.dart';

class CuratedQuestionValidator {
  const CuratedQuestionValidator._();

  static const Set<String> allowedModules = {
    'mixed',
    'elementsBasics',
    'elementCategories',
    'compounds',
  };

  static const Set<String> allowedDifficulties = {
    'basic',
    'intermediate',
    'advanced',
  };

  static const Set<String> allowedItemTypes = {
    'element',
    'compound',
    'concept',
  };

  static List<String> validate(CuratedQuestion question) {
    final errors = <String>[];

    if (question.id.isEmpty) {
      errors.add('El id es obligatorio.');
    }

    if (!allowedModules.contains(question.module)) {
      errors.add('Módulo desconocido: "${question.module}".');
    }

    if (!allowedDifficulties.contains(question.difficulty)) {
      errors.add(
        'Dificultad desconocida: "${question.difficulty}".',
      );
    }

    if (!allowedItemTypes.contains(question.itemType)) {
      errors.add(
        'Tipo de elemento desconocido: "${question.itemType}".',
      );
    }

    if (question.itemIds.isEmpty) {
      errors.add('itemIds debe contener al menos un identificador.');
    }

    if (question.questionType.isEmpty) {
      errors.add('questionType es obligatorio.');
    }

    if (question.prompt.isEmpty) {
      errors.add('La pregunta no puede estar vacía.');
    }

    if (question.options.length != 4) {
      errors.add(
        'La pregunta debe tener exactamente cuatro opciones.',
      );
    }

    final normalizedOptions =
        question.options.map((option) => option.trim().toLowerCase()).toList();

    if (normalizedOptions.any((option) => option.isEmpty)) {
      errors.add('Las opciones no pueden estar vacías.');
    }

    if (normalizedOptions.toSet().length != normalizedOptions.length) {
      errors.add('Las opciones deben ser únicas.');
    }

    if (question.correctIndex < 0 ||
        question.correctIndex >= question.options.length) {
      errors.add(
        'correctIndex está fuera del rango de opciones.',
      );
    }

    if (question.explanation.isEmpty) {
      errors.add('La explicación no puede estar vacía.');
    }

    if (question.imageAsset != null &&
        !question.imageAsset!.startsWith('assets/')) {
      errors.add(
        'imageAsset debe ser una ruta dentro de assets.',
      );
    }

    return errors;
  }

  static List<String> validateAll(
    Iterable<CuratedQuestion> questions,
  ) {
    final errors = <String>[];
    final seenIds = <String>{};

    for (final question in questions) {
      final displayId = question.id.isEmpty ? '[sin id]' : question.id;

      if (question.id.isNotEmpty && !seenIds.add(question.id)) {
        errors.add('$displayId: el id está duplicado.');
      }

      for (final error in validate(question)) {
        errors.add('$displayId: $error');
      }
    }

    return errors;
  }

  static List<String> validateReferences(
    Iterable<CuratedQuestion> questions, {
    required Set<String> elementIds,
    required Set<String> compoundIds,
  }) {
    final errors = <String>[];

    for (final question in questions) {
      final knownIds = switch (question.itemType) {
        'element' => elementIds,
        'compound' => compoundIds,
        _ => null,
      };

      if (knownIds == null) continue;

      final displayId = question.id.isEmpty ? '[sin id]' : question.id;

      for (final itemId in question.itemIds) {
        if (!knownIds.contains(itemId)) {
          errors.add(
            '$displayId: itemId ${question.itemType} desconocido: "$itemId".',
          );
        }
      }
    }

    return errors;
  }
}
