class LearningSummaryContent {
  const LearningSummaryContent._();

  static List<String> forCompound({
    required String questionType,
    required String summary,
    required String category,
    required List<String> uses,
    required String safety,
  }) {
    final availableUses = uses.where((use) => use.trim().isNotEmpty).toList();

    return [
      if (summary.trim().isNotEmpty) summary,
      if (!_compoundCategoryTypes.contains(questionType) &&
          category.trim().isNotEmpty)
        'Tipo: $category',
      if (!_compoundUseTypes.contains(questionType) && availableUses.isNotEmpty)
        'Usos: ${availableUses.join(', ')}',
      if (!_compoundSafetyTypes.contains(questionType) &&
          safety.trim().isNotEmpty)
        'Seguridad: $safety',
    ];
  }

  static List<String> forElement({
    required String questionType,
    required String summary,
    required String category,
    required List<String> uses,
    required String funFact,
  }) {
    final availableUses = uses.where((use) => use.trim().isNotEmpty).toList();

    return [
      if (summary.trim().isNotEmpty) summary,
      if (!_elementCategoryTypes.contains(questionType) &&
          category.trim().isNotEmpty)
        'Categoría: $category',
      if (!_elementUseTypes.contains(questionType) && availableUses.isNotEmpty)
        'Usos: ${availableUses.join(', ')}',
      if (funFact.trim().isNotEmpty) 'Dato curioso: $funFact',
    ];
  }

  static const _compoundCategoryTypes = {
    'compound_category',
    'curated_compound_category',
  };

  static const _compoundUseTypes = {
    'compound_use',
    'curated_compound_use',
  };

  static const _compoundSafetyTypes = {
    'safety',
    'curated_safety',
    'safety_pictogram',
  };

  static const _elementCategoryTypes = {
    'category',
    'category_to_element',
    'shared_category',
    'curated_category_identification',
    'curated_category_to_element',
    'curated_shared_category',
  };

  static const _elementUseTypes = {
    'element_use',
    'use_to_element',
    'curated_element_use',
    'curated_use_to_element',
  };
}
