import 'dart:math';

import 'package:chemix/features/compounds/data/compounds_repository.dart';
import 'package:chemix/features/elements/data/elements_repository.dart';
import 'package:chemix/features/quiz/data/curated_question.dart';
import 'package:chemix/features/quiz/domain/quick_quiz_content.dart';
import 'package:chemix/features/quiz/domain/quiz_generator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('resuelve exactamente los símbolos e IDs permitidos del catálogo',
      () async {
    const symbols = <String>{
      'H',
      'He',
      'C',
      'N',
      'O',
      'Na',
      'Mg',
      'Al',
      'Si',
      'P',
      'S',
      'Cl',
      'K',
      'Ca',
      'Fe',
      'Cu',
      'Zn',
      'Ag',
      'I',
      'Au',
    };
    const compoundIds = <String>{
      'water',
      'carbon-dioxide',
      'sodium-chloride',
      'glucose',
      'ethanol',
    };
    expect(QuickQuizContent.elementSymbols, symbols);
    expect(QuickQuizContent.compoundIds, compoundIds);

    final allElements = await ElementsRepository().getAll();
    final allCompounds = await CompoundsRepository().getAll();
    final elements = QuickQuizContent.elements(allElements);
    final compounds = QuickQuizContent.compounds(allCompounds);
    expect(elements.map((item) => item.symbol).toSet(), symbols);
    expect(elements, hasLength(20));
    expect(compounds.map((item) => item.id).toSet(), compoundIds);
    for (final symbol in symbols) {
      final catalogId =
          allElements.singleWhere((item) => item.symbol == symbol).id;
      expect(
          elements.singleWhere((item) => item.symbol == symbol).id, catalogId);
    }

    const customCatalog = [
      ElementItem(
        id: 'catalog-hydrogen',
        name: 'Hidrógeno',
        symbol: 'H',
        atomicNumber: 1,
        category: '',
        summary: '',
        uses: [],
        funFact: '',
        x: 1,
        y: 1,
      ),
      ElementItem(
        id: 'low-number-outsider',
        name: 'Litio',
        symbol: 'Li',
        atomicNumber: 3,
        category: '',
        summary: '',
        uses: [],
        funFact: '',
        x: 1,
        y: 2,
      ),
    ];
    expect(
        QuickQuizContent.elements(customCatalog).single.id, 'catalog-hydrogen');
  });

  test('genera preguntas básicas con distractores del conjunto permitido',
      () async {
    final allElements = await ElementsRepository().getAll();
    final allCompounds = await CompoundsRepository().getAll();
    final elements = QuickQuizContent.elements(allElements);
    final compounds = QuickQuizContent.compounds(allCompounds);
    final generated = QuizGenerator.generate(
      elements: allElements,
      compounds: allCompounds,
      mode: QuizMode.mixed,
      introductoryMixed: true,
      total: null,
      random: Random(42),
    );

    expect(generated, isNotEmpty);
    expect(
      generated.every((question) => QuickQuizContent.accepts(
            question,
            elements: elements,
            compounds: compounds,
          )),
      isTrue,
    );
    expect(generated.any((question) => question.itemType == 'element'), isTrue);
    expect(
        generated.any((question) => question.itemType == 'compound'), isTrue);
    expect(generated.any((question) => question.itemId == 'glucose'), isTrue);
    expect(generated.any((question) => question.itemId == 'methane'), isFalse);
    expect(
      generated.where((question) => question.itemType == 'compound').every(
            (question) => !question.explanation.contains('masa molar'),
          ),
      isTrue,
    );
  });

  test('admite editoriales básicas y exige todos los itemIds permitidos',
      () async {
    final elements =
        QuickQuizContent.elements(await ElementsRepository().getAll());
    final compounds =
        QuickQuizContent.compounds(await CompoundsRepository().getAll());

    CuratedQuestion editorial({
      required String itemType,
      required List<String> itemIds,
      required String questionType,
      required List<String> options,
      required int correctIndex,
    }) =>
        CuratedQuestion.fromJson({
          'id': 'intro-$itemType-${itemIds.join('-')}',
          'module': 'mixed',
          'difficulty': 'basic',
          'itemType': itemType,
          'itemIds': itemIds,
          'questionType': questionType,
          'prompt': 'Pregunta introductoria $itemType',
          'options': options,
          'correctIndex': correctIndex,
          'explanation': 'Explicación básica.',
          'enabled': true,
        });

    bool accepts(CuratedQuestion question) => QuickQuizContent.accepts(
          question.toQuestion(),
          elements: elements,
          compounds: compounds,
        );
    expect(
        accepts(editorial(
          itemType: 'element',
          itemIds: ['H', 'C'],
          questionType: 'curated_atomic_number',
          options: ['Helio', 'Hidrógeno', 'Carbono', 'Oxígeno'],
          correctIndex: 1,
        )),
        isTrue);
    expect(
        accepts(editorial(
          itemType: 'compound',
          itemIds: ['glucose', 'water'],
          questionType: 'curated_name_to_formula',
          options: ['C6H12O6', 'H2O', 'CO2', 'NaCl'],
          correctIndex: 0,
        )),
        isTrue);
    expect(
        accepts(editorial(
          itemType: 'element',
          itemIds: ['H', 'Li'],
          questionType: 'curated_atomic_number',
          options: ['Helio', 'Hidrógeno', 'Carbono', 'Oxígeno'],
          correctIndex: 1,
        )),
        isFalse);
    expect(
        accepts(editorial(
          itemType: 'compound',
          itemIds: ['glucose', 'methane'],
          questionType: 'curated_name_to_formula',
          options: ['C6H12O6', 'H2O', 'CO2', 'NaCl'],
          correctIndex: 0,
        )),
        isFalse);
    expect(
        accepts(editorial(
          itemType: 'compound',
          itemIds: ['glucose'],
          questionType: 'curated_name_to_formula',
          options: ['C6H12O6', 'H2O', 'CH4', 'NaCl'],
          correctIndex: 0,
        )),
        isFalse);
  });
}
