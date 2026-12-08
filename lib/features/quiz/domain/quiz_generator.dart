import 'dart:math';

import '../../../core/formatters/chemical_formula_formatter.dart';
import '../../compounds/data/compounds_repository.dart';
import '../../elements/data/elements_repository.dart';
import '../domain/question.dart';
import 'distractor_generator.dart';
import 'quick_quiz_content.dart';

enum QuizMode {
  mixed,
  elementsBasics,
  elementCategories,
  compounds,
  reviewDue,
}

extension QuizModeLabel on QuizMode {
  String get title {
    switch (this) {
      case QuizMode.mixed:
        return 'Quiz rápido';
      case QuizMode.elementsBasics:
        return 'Elementos básicos';
      case QuizMode.elementCategories:
        return 'Categorías';
      case QuizMode.compounds:
        return 'Compuestos';
      case QuizMode.reviewDue:
        return 'Repaso de hoy';
    }
  }

  String get description {
    switch (this) {
      case QuizMode.mixed:
        return 'Empieza con elementos conocidos y fórmulas de compuestos cotidianos.';
      case QuizMode.elementsBasics:
        return 'Practica nombres, símbolos y números atómicos.';
      case QuizMode.elementCategories:
        return 'Refuerza familias y categorías de la tabla periódica.';
      case QuizMode.compounds:
        return 'Relaciona nombres, fórmulas, tipos y seguridad.';
      case QuizMode.reviewDue:
        return 'Vuelve sobre lo que toca repasar hoy.';
    }
  }
}

QuizMode quizModeFromName(String? value) {
  return QuizMode.values.firstWhere(
    (mode) => mode.name == value,
    orElse: () => QuizMode.mixed,
  );
}

class QuizGenerator {
  static List<Question> generate({
    required List<ElementItem> elements,
    required List<CompoundItem> compounds,
    QuizMode mode = QuizMode.mixed,
    Set<String> allowedMasteryKeys = const {},
    String? targetElementId,
    bool introductoryMixed = false,
    int? total = 10,
    Random? random,
  }) {
    final rnd = random ?? Random();
    final questions = <Question>[];

    switch (mode) {
      case QuizMode.elementsBasics:
        questions.addAll(_elementQuestions(elements, rnd, basicOnly: true));
        break;
      case QuizMode.elementCategories:
        questions
            .addAll(_elementQuestions(elements, rnd, categoriesOnly: true));
        break;
      case QuizMode.compounds:
        questions.addAll(_compoundQuestions(compounds, rnd));
        break;
      case QuizMode.reviewDue:
        questions.addAll(_elementQuestions(elements, rnd));
        questions.addAll(_compoundQuestions(compounds, rnd));
        if (allowedMasteryKeys.isNotEmpty) {
          questions.removeWhere(
            (question) => !question.masteryKeys.any(
              allowedMasteryKeys.contains,
            ),
          );
        }
        break;
      case QuizMode.mixed:
        if (introductoryMixed) {
          final introductoryElements = QuickQuizContent.elements(elements);
          final introductoryCompounds = QuickQuizContent.compounds(compounds);
          questions.addAll(_elementQuestions(
            introductoryElements,
            rnd,
            basicOnly: true,
          ));
          questions.addAll(
            _compoundQuestions(introductoryCompounds, rnd, formulasOnly: true),
          );
        } else {
          questions.addAll(_elementQuestions(elements, rnd));
          questions.addAll(_compoundQuestions(compounds, rnd));
        }
        break;
    }

    final normalizedTarget = targetElementId?.trim();
    if (normalizedTarget != null && normalizedTarget.isNotEmpty) {
      questions.removeWhere(
        (question) =>
            question.itemType != 'element' ||
            !question.allItemIds.contains(normalizedTarget),
      );
    }

    questions.shuffle(rnd);

    if (total == null) {
      return List.unmodifiable(questions);
    }

    if (total <= 0) {
      return const [];
    }

    return questions.take(total).toList();
  }

  static List<Question> _elementQuestions(
    List<ElementItem> elements,
    Random rnd, {
    bool basicOnly = false,
    bool categoriesOnly = false,
  }) {
    final picked = [...elements]..shuffle(rnd);
    final questions = <Question>[];

    for (final el in picked) {
      if (!categoriesOnly) {
        questions.add(_symbolToName(el, elements, rnd));
        questions.add(_nameToSymbol(el, elements, rnd));
        questions.add(_atomicNumber(el, rnd));
        questions.add(_atomicNumberToElement(el, elements, rnd));
      }
      if (!basicOnly && el.category.trim().isNotEmpty) {
        questions.add(_category(el, elements, rnd));
        questions.add(_categoryToElement(el, elements, rnd));

        final hasCategoryPartner = elements.any(
          (candidate) =>
              candidate.id != el.id &&
              candidate.category.trim() == el.category.trim(),
        );

        if (hasCategoryPartner) {
          questions.add(_sharedCategory(el, elements, rnd));
        }
      }
      if (!basicOnly && !categoriesOnly && el.uses.isNotEmpty) {
        questions.add(_elementUse(el, elements, rnd));

        final uniqueUses = _uniqueUsesForElement(el, elements);

        if (uniqueUses.isNotEmpty) {
          questions.add(
            _useToElement(el, elements, uniqueUses, rnd),
          );
        }
      }
    }

    return questions;
  }

  static List<Question> _compoundQuestions(
    List<CompoundItem> compounds,
    Random rnd, {
    bool formulasOnly = false,
  }) {
    final picked = [...compounds]..shuffle(rnd);
    final questions = <Question>[];

    for (final compound in picked) {
      questions.add(_formulaToCompound(
        compound,
        compounds,
        rnd,
        introductory: formulasOnly,
      ));
      questions.add(_compoundToFormula(
        compound,
        compounds,
        rnd,
        introductory: formulasOnly,
      ));
      if (formulasOnly) continue;
      questions.add(_compoundCategory(compound, compounds, rnd));
      if (compound.safety.description.trim().isNotEmpty) {
        questions.add(_compoundSafety(compound, compounds, rnd));
      }
      if (compound.uses.isNotEmpty) {
        questions.add(_compoundUse(compound, compounds, rnd));
      }
      questions.add(_compoundState(compound, compounds, rnd));
      questions.add(_compoundMolarMass(compound, compounds, rnd));
    }

    return questions;
  }

  static Question _symbolToName(
    ElementItem el,
    List<ElementItem> all,
    Random rnd,
  ) {
    final correct = el.name;
    final wrongs = DistractorGenerator.pickSimilarNameElements(
      el,
      all,
      rnd,
      count: 3,
    ).map((element) => element.name).toList();
    final options = [...wrongs, correct]..shuffle(rnd);

    return Question(
      itemId: el.id,
      itemType: 'element',
      questionType: 'symbol_to_name',
      prompt: '¿Cuál es el nombre del elemento ${el.symbol}?',
      options: options,
      correctIndex: options.indexOf(correct),
      explanation:
          '${el.symbol} es el símbolo químico de ${el.name}. Número atómico: ${el.atomicNumber}.',
    );
  }

  static Question _nameToSymbol(
    ElementItem el,
    List<ElementItem> all,
    Random rnd,
  ) {
    final correct = el.symbol;
    final wrongs = DistractorGenerator.pickSimilarSymbolElements(
      el,
      all,
      rnd,
      count: 3,
    ).map((element) => element.symbol).toList();
    final options = [...wrongs, correct]..shuffle(rnd);

    return Question(
      itemId: el.id,
      itemType: 'element',
      questionType: 'name_to_symbol',
      prompt: '¿Cuál es el símbolo de ${el.name}?',
      options: options,
      correctIndex: options.indexOf(correct),
      explanation:
          'El símbolo de ${el.name} es ${el.symbol}. Los símbolos suelen venir del nombre latino o internacional.',
    );
  }

  static Question _atomicNumber(ElementItem el, Random rnd) {
    final correct = el.atomicNumber.toString();

    final wrongs = DistractorGenerator.pickNearbyAtomicNumbers(
      el.atomicNumber,
      rnd,
      count: 3,
    ).map((number) => number.toString()).toList();

    final options = [...wrongs, correct]..shuffle(rnd);
    return Question(
      itemId: el.id,
      itemType: 'element',
      questionType: 'atomic_number',
      prompt: '¿Cuál es el número atómico de ${el.symbol}?',
      options: options,
      correctIndex: options.indexOf(correct),
      explanation:
          'El número atómico de ${el.name} es ${el.atomicNumber}; indica cuántos protones tiene su núcleo.',
    );
  }

  static Question _atomicNumberToElement(
    ElementItem element,
    List<ElementItem> all,
    Random random,
  ) {
    final correct = element.name;

    final wrongs = DistractorGenerator.pickNearbyAtomicNumberElements(
      element,
      all,
      random,
      count: 3,
    ).map((candidate) => candidate.name).toList();

    final options = [...wrongs, correct]..shuffle(random);

    return Question(
      itemId: element.id,
      itemType: 'element',
      questionType: 'atomic_number_to_element',
      prompt: '¿Qué elemento tiene el número atómico ${element.atomicNumber}?',
      options: options,
      correctIndex: options.indexOf(correct),
      explanation:
          'El número atómico ${element.atomicNumber} corresponde a ${element.name}. Este número indica que su núcleo contiene ${element.atomicNumber} protones.',
    );
  }

  static Question _category(
    ElementItem el,
    List<ElementItem> all,
    Random rnd,
  ) {
    final correct = el.category;
    final categories = all
        .map((element) => element.category)
        .where((category) => category.trim().isNotEmpty)
        .toSet();

    const fallback = {
      'No metal',
      'Halógeno',
      'Gas noble',
      'Metaloide',
      'Metal alcalino',
      'Metal alcalinotérreo',
      'Metal de transición',
      'Metal postransición',
      'Lantánido',
      'Actínido',
    };

    final wrongs = DistractorGenerator.pickRelatedCategories(
      correct,
      {...categories, ...fallback},
      rnd,
      count: 3,
    );

    final options = [...wrongs, correct]..shuffle(rnd);

    return Question(
      itemId: el.id,
      itemType: 'element',
      questionType: 'category',
      prompt: '¿A qué categoría pertenece ${el.name}?',
      options: options,
      correctIndex: options.indexOf(correct),
      explanation:
          '${el.name} pertenece a "$correct". Ubicar la categoría ayuda a predecir comportamiento y reactividad.',
    );
  }

  static Question _categoryToElement(
    ElementItem element,
    List<ElementItem> all,
    Random random,
  ) {
    final correct = element.name;

    final wrongs = DistractorGenerator.pickElementsOutsideCategory(
      element,
      all,
      random,
      count: 3,
    ).map((candidate) => candidate.name).toList();

    final options = [...wrongs, correct]..shuffle(random);

    return Question(
      itemId: element.id,
      itemType: 'element',
      questionType: 'category_to_element',
      prompt:
          '¿Cuál de los siguientes elementos pertenece a la categoría «${element.category}»?',
      options: options,
      correctIndex: options.indexOf(correct),
      explanation:
          '${element.name} pertenece a la categoría «${element.category}». Los elementos de una misma categoría suelen compartir propiedades químicas.',
    );
  }

  static Question _sharedCategory(
    ElementItem element,
    List<ElementItem> all,
    Random random,
  ) {
    final partners = all
        .where(
          (candidate) =>
              candidate.id != element.id &&
              candidate.category.trim() == element.category.trim(),
        )
        .toList()
      ..shuffle(random);

    final partner = partners.first;
    final correct = element.category.trim();

    const fallbackCategories = {
      'No metal',
      'Halógeno',
      'Gas noble',
      'Metaloide',
      'Metal alcalino',
      'Metal alcalinotérreo',
      'Metal de transición',
      'Metal postransición',
      'Lantánido',
      'Actínido',
    };

    final wrongs = DistractorGenerator.pickRelatedCategories(
      correct,
      {
        ...all.map((candidate) => candidate.category),
        ...fallbackCategories,
      },
      random,
      count: 3,
    );

    final options = [...wrongs, correct]..shuffle(random);

    return Question(
      itemId: element.id,
      itemIds: [element.id, partner.id],
      itemType: 'element',
      questionType: 'shared_category',
      prompt: '¿Qué categoría comparten ${element.name} y ${partner.name}?',
      options: options,
      correctIndex: options.indexOf(correct),
      explanation:
          '${element.name} y ${partner.name} pertenecen a la categoría «$correct», por lo que comparten propiedades químicas características.',
    );
  }

  static Question _formulaToCompound(
    CompoundItem compound,
    List<CompoundItem> all,
    Random rnd, {
    bool introductory = false,
  }) {
    final correct = compound.name;
    final displayFormula = ChemicalFormulaFormatter.format(compound.formula);
    final wrongs = DistractorGenerator.pickRelatedCompounds(
      compound,
      all,
      rnd,
      count: 3,
    ).map((item) => item.name).toList();
    final options = [...wrongs, correct]..shuffle(rnd);

    return Question(
      itemId: compound.id,
      itemType: 'compound',
      questionType: 'formula_to_name',
      prompt: '¿Qué compuesto tiene la fórmula $displayFormula?',
      options: options,
      correctIndex: options.indexOf(correct),
      explanation: introductory
          ? '$displayFormula corresponde a ${compound.name}.'
          : '$displayFormula corresponde a ${compound.name}. ${compound.summary}',
    );
  }

  static Question _compoundToFormula(
    CompoundItem compound,
    List<CompoundItem> all,
    Random rnd, {
    bool introductory = false,
  }) {
    final correct = ChemicalFormulaFormatter.format(compound.formula);
    final wrongs = DistractorGenerator.pickRelatedCompounds(
      compound,
      all,
      rnd,
      count: 3,
    ).map((item) => ChemicalFormulaFormatter.format(item.formula)).toList();
    final options = [...wrongs, correct]..shuffle(rnd);

    return Question(
      itemId: compound.id,
      itemType: 'compound',
      questionType: 'name_to_formula',
      prompt: '¿Cuál es la fórmula de ${compound.name}?',
      options: options,
      correctIndex: options.indexOf(correct),
      explanation: introductory
          ? 'La fórmula de ${compound.name} es $correct.'
          : 'La fórmula de ${compound.name} es $correct. Su masa molar es ${compound.formattedMolarMass}.',
    );
  }

  static Question _compoundCategory(
    CompoundItem compound,
    List<CompoundItem> all,
    Random rnd,
  ) {
    final correct = compound.family;
    final categories = {
      ...all
          .map((e) => e.family)
          .where((c) => c.trim().isNotEmpty && c != correct),
      'Ácido',
      'Base',
      'Sal',
      'Óxido',
      'Alcohol',
      'Hidrocarburo',
    }.where((category) => category != correct).toList()
      ..shuffle(rnd);
    final options = ([...categories.take(3), correct]..shuffle(rnd));

    return Question(
      itemId: compound.id,
      itemType: 'compound',
      questionType: 'compound_category',
      prompt: '¿Qué tipo de compuesto es ${compound.name}?',
      options: options,
      correctIndex: options.indexOf(correct),
      explanation:
          '${compound.name} se clasifica como "$correct". Reconocer el tipo ayuda a anticipar sus propiedades.',
    );
  }

  static Question _compoundSafety(
    CompoundItem compound,
    List<CompoundItem> all,
    Random rnd,
  ) {
    final correct = compound.safety.description.trim();

    final wrongs = DistractorGenerator.pickDistinctTextValues(
      correct: correct,
      values: all.map((item) => item.safety.description),
      random: rnd,
      count: 3,
    );
    final options = [...wrongs, correct]..shuffle(rnd);

    return Question(
      itemId: compound.id,
      itemType: 'compound',
      questionType: 'safety',
      prompt: '¿Qué precaución se asocia mejor con ${compound.name}?',
      options: options,
      correctIndex: options.indexOf(correct),
      explanation:
          'Antes de manipular ${compound.name}, consulta su ficha de datos de seguridad y aplica las medidas indicadas de ventilación, protección y almacenamiento.',
    );
  }

  static List<String> _uniqueUsesForElement(
    ElementItem element,
    List<ElementItem> all,
  ) {
    final uniqueUses = <String>[];
    final addedUses = <String>{};

    for (final rawUse in element.uses) {
      final use = rawUse.trim();
      final normalizedUse = use.toLowerCase();

      if (normalizedUse.isEmpty || addedUses.contains(normalizedUse)) {
        continue;
      }

      final usedByAnotherElement = all.any(
        (candidate) =>
            candidate.id != element.id &&
            candidate.uses.any(
              (candidateUse) =>
                  candidateUse.trim().toLowerCase() == normalizedUse,
            ),
      );

      if (!usedByAnotherElement) {
        uniqueUses.add(use);
        addedUses.add(normalizedUse);
      }
    }

    return uniqueUses;
  }

  static Question _elementUse(
    ElementItem element,
    List<ElementItem> all,
    Random rnd,
  ) {
    final correct = element.uses[rnd.nextInt(element.uses.length)].trim();

    final wrongs = DistractorGenerator.pickDistinctTextValues(
      correct: correct,
      values: all
          .where((item) => item.id != element.id)
          .expand((item) => item.uses),
      random: rnd,
      count: 3,
    );

    final options = [...wrongs, correct]..shuffle(rnd);
    return Question(
      itemId: element.id,
      itemType: 'element',
      questionType: 'element_use',
      prompt: '¿Cuál es un uso de ${element.name}?',
      options: options,
      correctIndex: options.indexOf(correct),
      explanation: '${element.name} se utiliza en: ${element.uses.join(', ')}.',
    );
  }

  static Question _useToElement(
    ElementItem element,
    List<ElementItem> all,
    List<String> uniqueUses,
    Random random,
  ) {
    final selectedUse = uniqueUses[random.nextInt(uniqueUses.length)];
    final correct = element.name;

    final wrongs = DistractorGenerator.pickSimilarNameElements(
      element,
      all,
      random,
      count: 3,
    ).map((candidate) => candidate.name).toList();

    final options = [...wrongs, correct]..shuffle(random);

    return Question(
      itemId: element.id,
      itemType: 'element',
      questionType: 'use_to_element',
      prompt: '¿Qué elemento tiene entre sus usos «$selectedUse»?',
      options: options,
      correctIndex: options.indexOf(correct),
      explanation:
          'El uso «$selectedUse» está asociado a ${element.name}. Otros usos de este elemento incluyen: ${element.uses.join(', ')}.',
    );
  }

  static Question _compoundUse(
    CompoundItem compound,
    List<CompoundItem> all,
    Random rnd,
  ) {
    final correct = compound.uses[rnd.nextInt(compound.uses.length)].trim();

    final wrongs = DistractorGenerator.pickDistinctTextValues(
      correct: correct,
      values: all
          .where((item) => item.id != compound.id)
          .expand((item) => item.uses),
      random: rnd,
      count: 3,
    );

    final options = [...wrongs, correct]..shuffle(rnd);
    return Question(
      itemId: compound.id,
      itemType: 'compound',
      questionType: 'compound_use',
      prompt: '¿Cuál es un uso de ${compound.name}?',
      options: options,
      correctIndex: options.indexOf(correct),
      explanation:
          '${compound.name} se utiliza en: ${compound.uses.join(', ')}.',
    );
  }

  static Question _compoundState(
    CompoundItem compound,
    List<CompoundItem> all,
    Random rnd,
  ) {
    final correct = compound.state.trim();

    final wrongs = DistractorGenerator.pickDistinctTextValues(
      correct: correct,
      values: [
        ...all.map((item) => item.state),
        'Sólido',
        'Líquido',
        'Gas',
        'Plasma',
      ],
      random: rnd,
      count: 3,
    );

    final options = [...wrongs, correct]..shuffle(rnd);
    return Question(
      itemId: compound.id,
      itemType: 'compound',
      questionType: 'state',
      prompt: '¿Cuál es el estado físico habitual de ${compound.name}?',
      options: options,
      correctIndex: options.indexOf(correct),
      explanation:
          '${compound.name} se encuentra habitualmente en estado ${compound.state.toLowerCase()}.',
    );
  }

  static Question _compoundMolarMass(
    CompoundItem compound,
    List<CompoundItem> all,
    Random rnd,
  ) {
    final correct = compound.formattedMolarMass;

    final wrongs = DistractorGenerator.pickDistinctTextValues(
      correct: correct,
      values: all.map((item) => item.formattedMolarMass),
      random: rnd,
      count: 3,
    );

    final options = [...wrongs, correct]..shuffle(rnd);
    return Question(
      itemId: compound.id,
      itemType: 'compound',
      questionType: 'molar_mass',
      prompt: '¿Cuál es la masa molar de ${compound.name}?',
      options: options,
      correctIndex: options.indexOf(correct),
      explanation: 'La masa molar de ${compound.name} es $correct.',
    );
  }
}
