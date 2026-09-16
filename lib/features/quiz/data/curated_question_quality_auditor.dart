import 'curated_question.dart';

class EditorialQualityIssue {
  final String code;
  final String message;
  final List<String> questionIds;

  const EditorialQualityIssue({
    required this.code,
    required this.message,
    this.questionIds = const [],
  });

  @override
  String toString() {
    final ids = questionIds.isEmpty ? '' : ' [${questionIds.join(', ')}]';
    return '$code: $message$ids';
  }
}

class CuratedQuestionQualityAuditor {
  const CuratedQuestionQualityAuditor._();

  static const int minimumExplanationLength = 60;
  static const int minimumQuestionsPerModule = 6;
  static const int minimumQuestionTypesPerModule = 3;
  static const double similarPromptThreshold = 0.85;

  static const _contentModules = {
    'elementsBasics',
    'elementCategories',
    'compounds',
  };

  static const _weakOptions = {
    'todas las anteriores',
    'ninguna de las anteriores',
    'no se',
    'no lo se',
  };

  static List<EditorialQualityIssue> audit(
    Iterable<CuratedQuestion> questions,
  ) {
    final enabled = questions.where((question) => question.enabled).toList();
    final issues = <EditorialQualityIssue>[];

    for (final question in enabled) {
      if (question.explanation.trim().length < minimumExplanationLength) {
        issues.add(EditorialQualityIssue(
          code: 'short_explanation',
          message: 'La explicación debe tener al menos '
              '$minimumExplanationLength caracteres.',
          questionIds: [question.id],
        ));
      }

      final weak = question.options.where(
        (option) => _weakOptions.contains(_normalize(option)),
      );
      if (weak.isNotEmpty) {
        issues.add(EditorialQualityIssue(
          code: 'weak_option',
          message: 'Evita opciones genéricas: "${weak.join('”, “')}".',
          questionIds: [question.id],
        ));
      }
    }

    _auditPromptSimilarity(enabled, issues);
    _auditModuleCoverage(enabled, issues);
    return List.unmodifiable(issues);
  }

  static void _auditPromptSimilarity(
    List<CuratedQuestion> questions,
    List<EditorialQualityIssue> issues,
  ) {
    for (var first = 0; first < questions.length; first++) {
      for (var second = first + 1; second < questions.length; second++) {
        final similarity = _jaccardSimilarity(
          questions[first].prompt,
          questions[second].prompt,
        );
        if (similarity < similarPromptThreshold) continue;

        issues.add(EditorialQualityIssue(
          code: 'similar_prompts',
          message: 'Los enunciados son demasiado parecidos '
              '(${(similarity * 100).round()} %).',
          questionIds: [questions[first].id, questions[second].id],
        ));
      }
    }
  }

  static void _auditModuleCoverage(
    List<CuratedQuestion> questions,
    List<EditorialQualityIssue> issues,
  ) {
    for (final module in _contentModules) {
      final moduleQuestions =
          questions.where((question) => question.module == module).toList();

      if (moduleQuestions.length < minimumQuestionsPerModule) {
        issues.add(EditorialQualityIssue(
          code: 'insufficient_module_coverage',
          message: '$module tiene ${moduleQuestions.length} preguntas; '
              'requiere al menos $minimumQuestionsPerModule.',
        ));
      }

      final typeCount = moduleQuestions
          .map((question) => question.questionType)
          .toSet()
          .length;
      if (typeCount < minimumQuestionTypesPerModule) {
        issues.add(EditorialQualityIssue(
          code: 'insufficient_type_coverage',
          message: '$module cubre $typeCount tipos; requiere al menos '
              '$minimumQuestionTypesPerModule.',
        ));
      }

      final counts = [
        for (final difficulty in ['basic', 'intermediate', 'advanced'])
          moduleQuestions
              .where((question) => question.difficulty == difficulty)
              .length,
      ];
      final minimum = counts.reduce((a, b) => a < b ? a : b);
      final maximum = counts.reduce((a, b) => a > b ? a : b);
      if (maximum - minimum > 1) {
        issues.add(EditorialQualityIssue(
          code: 'unbalanced_difficulty',
          message: '$module está desequilibrado: básicas ${counts[0]}, '
              'intermedias ${counts[1]}, avanzadas ${counts[2]}.',
        ));
      }
    }
  }

  static double _jaccardSimilarity(String first, String second) {
    final firstTokens = _normalize(first).split(' ').toSet()..remove('');
    final secondTokens = _normalize(second).split(' ').toSet()..remove('');
    if (firstTokens.isEmpty || secondTokens.isEmpty) return 0;

    final intersection = firstTokens.intersection(secondTokens).length;
    final union = firstTokens.union(secondTokens).length;
    return intersection / union;
  }

  static String _normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp('[áàäâ]'), 'a')
        .replaceAll(RegExp('[éèëê]'), 'e')
        .replaceAll(RegExp('[íìïî]'), 'i')
        .replaceAll(RegExp('[óòöô]'), 'o')
        .replaceAll(RegExp('[úùüû]'), 'u')
        .replaceAll('ñ', 'n')
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .trim();
  }
}
