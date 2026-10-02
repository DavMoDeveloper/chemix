import 'dart:math';

import 'package:chemix/features/compounds/data/compounds_repository.dart';
import 'package:chemix/features/elements/data/elements_repository.dart';
import 'package:chemix/features/quiz/domain/distractor_generator.dart';
import 'package:chemix/features/quiz/domain/quiz_generator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ElementsRepository', () {
    test('carga los 118 elementos con posiciones unicas', () async {
      final elements = await ElementsRepository().getAll();
      final atomicNumbers = elements.map((element) => element.atomicNumber);
      final positions = elements.map((element) => '${element.x},${element.y}');

      expect(elements.length, 118);
      expect(
        atomicNumbers.toSet(),
        equals(List.generate(118, (index) => index + 1).toSet()),
      );
      expect(positions.toSet().length, 118);
      expect(
        elements.every((element) => element.x > 0 && element.y > 0),
        isTrue,
      );
      expect(elements.every((element) => element.uses.isNotEmpty), isTrue);
      expect(elements.every((element) => element.name.isNotEmpty), isTrue);
    });
  });

  group('CompoundsRepository', () {
    test('carga compuestos con datos estructurados válidos', () async {
      final compounds = await CompoundsRepository().getAll();

      expect(compounds, isNotEmpty);
      expect(compounds.map((item) => item.id).toSet().length, compounds.length);
      expect(compounds.every((item) => item.molarMass.value > 0), isTrue);
      expect(compounds.every((item) => item.molarMass.unit == 'g/mol'), isTrue);
      expect(compounds.every((item) => item.uses.isNotEmpty), isTrue);
    });
  });

  group('QuizGenerator', () {
    final elements = List.generate(
      20,
      (i) => ElementItem(
        id: '$i',
        name: 'Elemento$i',
        symbol: 'E$i',
        atomicNumber: i + 1,
        category: i % 2 == 0 ? 'Nonmetal' : 'Alkali metal',
        summary: 'Resumen $i',
        uses: ['Uso $i'],
        funFact: 'Dato $i',
        x: (i % 18) + 1,
        y: (i ~/ 18) + 1,
      ),
    );

    final compounds = List.generate(
      6,
      (i) => CompoundItem(
        id: 'compound-$i',
        name: 'Compuesto$i',
        formula: 'C$i',
        family: i % 2 == 0 ? 'Sal' : 'Acido',
        molarMass: MolarMass(value: (10 + i).toDouble(), unit: 'g/mol'),
        state: i % 2 == 0 ? 'Solido' : 'Liquido',
        summary: 'Resumen compuesto $i',
        uses: ['Uso compuesto $i'],
        safety: SafetyInfo(
          level: 'low',
          description: 'Seguridad compuesto $i',
        ),
      ),
    );

    test('genera preguntas de uso a elemento', () {
      final questions = QuizGenerator.generate(
        elements: elements,
        compounds: compounds,
        mode: QuizMode.mixed,
        total: 500,
        random: Random(42),
      );

      final useQuestions = questions
          .where(
            (question) => question.questionType == 'use_to_element',
          )
          .toList();

      expect(useQuestions, isNotEmpty);

      for (final question in useQuestions) {
        final correctElement = elements.firstWhere(
          (element) => element.id == question.itemId,
        );

        expect(question.correctAnswer, correctElement.name);
        expect(question.options, hasLength(4));
        expect(question.options.toSet(), hasLength(4));
        expect(
          correctElement.uses.any(
            (use) => question.prompt.contains(use.trim()),
          ),
          isTrue,
        );
        expect(question.explanation, contains(correctElement.name));
      }
    });

    test('no genera use_to_element para un uso compartido', () {
      final sharedUseElements = [
        ElementItem(
          id: 'a',
          name: 'Elemento A',
          symbol: 'Aa',
          atomicNumber: 1,
          category: 'Categoría A',
          summary: 'Elemento de prueba',
          uses: const ['Baterías'],
          funFact: 'Dato de prueba',
          x: 1,
          y: 1,
        ),
        ElementItem(
          id: 'b',
          name: 'Elemento B',
          symbol: 'Bb',
          atomicNumber: 2,
          category: 'Categoría B',
          summary: 'Elemento de prueba',
          uses: const [' baterías '],
          funFact: 'Dato de prueba',
          x: 2,
          y: 1,
        ),
      ];

      final questions = QuizGenerator.generate(
        elements: sharedUseElements,
        compounds: const [],
        mode: QuizMode.mixed,
        total: 100,
        random: Random(42),
      );

      expect(
        questions.any(
          (question) => question.questionType == 'use_to_element',
        ),
        isFalse,
      );
    });
    test('genera preguntas de categoría a elemento', () {
      final questions = QuizGenerator.generate(
        elements: elements,
        compounds: compounds,
        mode: QuizMode.elementCategories,
        total: 100,
        random: Random(42),
      );

      final categoryQuestions = questions
          .where(
            (question) => question.questionType == 'category_to_element',
          )
          .toList();

      expect(categoryQuestions, hasLength(elements.length));

      for (final question in categoryQuestions) {
        final correctElement = elements.firstWhere(
          (element) => element.id == question.itemId,
        );

        expect(question.correctAnswer, correctElement.name);
        expect(question.options, hasLength(4));
        expect(question.options.toSet(), hasLength(4));

        final optionElements = elements.where(
          (element) => question.options.contains(element.name),
        );

        final elementsInCorrectCategory = optionElements.where(
          (element) => element.category == correctElement.category,
        );

        expect(elementsInCorrectCategory, hasLength(1));
      }
    });

    test('genera preguntas de categoría compartida', () {
      final questions = QuizGenerator.generate(
        elements: elements,
        compounds: compounds,
        mode: QuizMode.elementCategories,
        total: 100,
        random: Random(42),
      );

      final sharedQuestions = questions
          .where(
            (question) => question.questionType == 'shared_category',
          )
          .toList();

      expect(sharedQuestions, isNotEmpty);

      for (final question in sharedQuestions) {
        final sourceElement = elements.firstWhere(
          (element) => element.id == question.itemId,
        );

        expect(question.prompt, contains(sourceElement.name));
        expect(question.correctAnswer, sourceElement.category);
        expect(question.options, hasLength(4));
        expect(question.options.toSet(), hasLength(4));
        expect(question.explanation, contains(sourceElement.category));
      }
    });

    test('no genera categoría compartida para categorías sin pareja', () {
      final uniqueCategoryElement = ElementItem(
        id: 'unique',
        name: 'Elemento único',
        symbol: 'Ue',
        atomicNumber: 1,
        category: 'Categoría única',
        summary: 'Elemento de prueba',
        uses: const ['Prueba'],
        funFact: 'Dato de prueba',
        x: 1,
        y: 1,
      );

      final questions = QuizGenerator.generate(
        elements: [uniqueCategoryElement],
        compounds: compounds,
        mode: QuizMode.elementCategories,
        total: 20,
        random: Random(42),
      );

      expect(
        questions.any(
          (question) => question.questionType == 'shared_category',
        ),
        isFalse,
      );
    });

    test('los distractores no pertenecen a la categoría correcta', () {
      final correct = elements.first;

      final distractors = DistractorGenerator.pickElementsOutsideCategory(
        correct,
        elements,
        Random(42),
        count: 3,
      );

      expect(distractors, hasLength(3));
      expect(
        distractors.every(
          (element) => element.category != correct.category,
        ),
        isTrue,
      );
      expect(
        distractors.any((element) => element.id == correct.id),
        isFalse,
      );
      expect(
        distractors.map((element) => element.id).toSet(),
        hasLength(3),
      );
    });
    test('elimina distractores de texto vacíos o duplicados', () {
      final distractors = DistractorGenerator.pickDistinctTextValues(
        correct: 'Inflamable',
        values: const [
          'Inflamable',
          ' inflamable ',
          'Corrosivo',
          'Tóxico',
          'Oxidante',
          '',
          '   ',
          'CORROSIVO',
        ],
        random: Random(42),
        count: 3,
      );

      expect(distractors, hasLength(3));
      expect(
        distractors.map((value) => value.toLowerCase()).toSet(),
        hasLength(3),
      );
      expect(
        distractors.map((value) => value.toLowerCase()),
        isNot(contains('inflamable')),
      );
      expect(
        distractors.toSet(),
        containsAll({'Corrosivo', 'Tóxico', 'Oxidante'}),
      );
    });

    test('no genera textos cuando la cantidad solicitada no es positiva', () {
      final distractors = DistractorGenerator.pickDistinctTextValues(
        correct: 'Inflamable',
        values: const ['Corrosivo', 'Tóxico'],
        random: Random(42),
        count: 0,
      );

      expect(distractors, isEmpty);
    });
    test('prioriza compuestos relacionados como distractores', () {
      final correct = compounds.first;

      final distractors = DistractorGenerator.pickRelatedCompounds(
        correct,
        compounds,
        Random(42),
        count: 3,
      );

      expect(distractors, hasLength(3));
      expect(
        distractors.any((compound) => compound.id == correct.id),
        isFalse,
      );
      expect(
        distractors.map((compound) => compound.id).toSet(),
        hasLength(3),
      );

      final sameCategory = distractors
          .where((compound) => compound.family == correct.family)
          .length;

      expect(sameCategory, greaterThanOrEqualTo(2));
    });

    test('prioriza categorías químicas relacionadas', () {
      final distractors = DistractorGenerator.pickRelatedCategories(
        'Halógeno',
        const {
          'Halógeno',
          'Gas noble',
          'No metal',
          'Metaloide',
          'Metal alcalino',
          'Actínido',
        },
        Random(42),
        count: 3,
      );

      expect(distractors, hasLength(3));
      expect(distractors.toSet(), hasLength(3));
      expect(distractors, isNot(contains('Halógeno')));
      expect(
        distractors.toSet(),
        equals({'Gas noble', 'No metal', 'Metaloide'}),
      );
    });

    test('prioriza nombres relacionados al crear distractores', () {
      final correct = ElementItem(
        id: 'Na',
        name: 'Sodio',
        symbol: 'Na',
        atomicNumber: 11,
        category: 'Metal alcalino',
        summary: 'Elemento de prueba',
        uses: const ['Prueba'],
        funFact: 'Dato de prueba',
        x: 1,
        y: 1,
      );

      final candidates = [
        correct,
        ElementItem(
          id: 'Li',
          name: 'Litio',
          symbol: 'Li',
          atomicNumber: 3,
          category: 'Metal alcalino',
          summary: 'Elemento de prueba',
          uses: const ['Prueba'],
          funFact: 'Dato de prueba',
          x: 2,
          y: 1,
        ),
        ElementItem(
          id: 'K',
          name: 'Potasio',
          symbol: 'K',
          atomicNumber: 19,
          category: 'Metal alcalino',
          summary: 'Elemento de prueba',
          uses: const ['Prueba'],
          funFact: 'Dato de prueba',
          x: 3,
          y: 1,
        ),
        ElementItem(
          id: 'Si',
          name: 'Silicio',
          symbol: 'Si',
          atomicNumber: 14,
          category: 'Metaloide',
          summary: 'Elemento de prueba',
          uses: const ['Prueba'],
          funFact: 'Dato de prueba',
          x: 4,
          y: 1,
        ),
        ElementItem(
          id: 'O',
          name: 'Oxígeno',
          symbol: 'O',
          atomicNumber: 8,
          category: 'No metal',
          summary: 'Elemento de prueba',
          uses: const ['Prueba'],
          funFact: 'Dato de prueba',
          x: 5,
          y: 1,
        ),
      ];

      final distractors = DistractorGenerator.pickSimilarNameElements(
        correct,
        candidates,
        Random(42),
        count: 3,
      );

      final names = distractors.map((element) => element.name).toList();

      expect(names, contains('Litio'));
      expect(names, contains('Potasio'));
      expect(names, contains('Silicio'));
      expect(names, isNot(contains('Sodio')));
      expect(names, isNot(contains('Oxígeno')));
    });
    test('genera números atómicos cercanos y únicos', () {
      final distractors = DistractorGenerator.pickNearbyAtomicNumbers(
        11,
        Random(42),
        count: 3,
      );

      expect(distractors, hasLength(3));
      expect(distractors.toSet(), hasLength(3));
      expect(distractors, isNot(contains(11)));

      expect(
        distractors.every((number) => (number - 11).abs() <= 2),
        isTrue,
      );
    });

    test('genera distractores válidos para el número atómico 1', () {
      final distractors = DistractorGenerator.pickNearbyAtomicNumbers(
        1,
        Random(42),
        count: 3,
      );

      expect(distractors, equals([2, 3, 4]));
    });
    test('genera distractores válidos para el número atómico 118', () {
      final distractors = DistractorGenerator.pickNearbyAtomicNumbers(
        118,
        Random(42),
        count: 3,
      );

      expect(distractors, equals([117, 116, 115]));
    });
    test('prioriza símbolos similares al crear distractores', () {
      final correct = ElementItem(
        id: 'Na',
        name: 'Sodio',
        symbol: 'Na',
        atomicNumber: 11,
        category: 'Metal alcalino',
        summary: 'Elemento de prueba',
        uses: const ['Prueba'],
        funFact: 'Dato de prueba',
        x: 1,
        y: 1,
      );

      final candidates = [
        correct,
        ElementItem(
          id: 'Ne',
          name: 'Neón',
          symbol: 'Ne',
          atomicNumber: 10,
          category: 'Gas noble',
          summary: 'Elemento de prueba',
          uses: const ['Prueba'],
          funFact: 'Dato de prueba',
          x: 2,
          y: 1,
        ),
        ElementItem(
          id: 'Ni',
          name: 'Níquel',
          symbol: 'Ni',
          atomicNumber: 28,
          category: 'Metal de transición',
          summary: 'Elemento de prueba',
          uses: const ['Prueba'],
          funFact: 'Dato de prueba',
          x: 3,
          y: 1,
        ),
        ElementItem(
          id: 'Li',
          name: 'Litio',
          symbol: 'Li',
          atomicNumber: 3,
          category: 'Metal alcalino',
          summary: 'Elemento de prueba',
          uses: const ['Prueba'],
          funFact: 'Dato de prueba',
          x: 4,
          y: 1,
        ),
        ElementItem(
          id: 'O',
          name: 'Oxígeno',
          symbol: 'O',
          atomicNumber: 8,
          category: 'No metal',
          summary: 'Elemento de prueba',
          uses: const ['Prueba'],
          funFact: 'Dato de prueba',
          x: 5,
          y: 1,
        ),
      ];

      final distractors = DistractorGenerator.pickSimilarSymbolElements(
        correct,
        candidates,
        Random(42),
        count: 3,
      );

      final symbols = distractors.map((element) => element.symbol).toList();

      expect(symbols, containsAll(['Ne', 'Ni', 'Li']));
      expect(symbols, isNot(contains('Na')));
      expect(symbols, isNot(contains('O')));
    });
    test('los distractores de elementos son únicos y excluyen el correcto', () {
      final correct = elements.first;

      final distractors = DistractorGenerator.pickDistinctElements(
        elements,
        Random(42),
        count: 3,
        excludeIds: {correct.id},
      );

      expect(distractors, hasLength(3));
      expect(
        distractors.any((element) => element.id == correct.id),
        isFalse,
      );
      expect(
        distractors.map((element) => element.id).toSet(),
        hasLength(3),
      );
    });

    test('los distractores de compuestos son únicos y excluyen el correcto',
        () {
      final correct = compounds.first;

      final distractors = DistractorGenerator.pickDistinctCompounds(
        compounds,
        Random(42),
        count: 3,
        excludeIds: {correct.id},
      );

      expect(distractors, hasLength(3));
      expect(
        distractors.any((compound) => compound.id == correct.id),
        isFalse,
      );
      expect(
        distractors.map((compound) => compound.id).toSet(),
        hasLength(3),
      );
    });

    test('devuelve solo los distractores disponibles si no son suficientes',
        () {
      final available = elements.take(2).toList();
      final correct = available.first;

      final distractors = DistractorGenerator.pickDistinctElements(
        available,
        Random(42),
        count: 3,
        excludeIds: {correct.id},
      );

      expect(distractors, hasLength(1));
      expect(distractors.single.id, available.last.id);
    });

    test('genera el mismo quiz cuando recibe la misma semilla', () {
      final first = QuizGenerator.generate(
        elements: elements,
        compounds: compounds,
        total: 10,
        random: Random(42),
      );

      final second = QuizGenerator.generate(
        elements: elements,
        compounds: compounds,
        total: 10,
        random: Random(42),
      );

      expect(
        first.map((question) => question.prompt).toList(),
        second.map((question) => question.prompt).toList(),
      );

      expect(
        first.map((question) => question.options).toList(),
        second.map((question) => question.options).toList(),
      );

      expect(
        first.map((question) => question.correctIndex).toList(),
        second.map((question) => question.correctIndex).toList(),
      );
    });
    test('genera el número correcto de preguntas', () {
      final questions = QuizGenerator.generate(
        elements: elements,
        compounds: compounds,
        total: 10,
        random: Random(42),
      );
      expect(questions.length, 10);
    });

    test('el indice correcto siempre esta dentro del rango de opciones', () {
      final questions = QuizGenerator.generate(
        elements: elements,
        compounds: compounds,
        total: 10,
      );
      for (final q in questions) {
        expect(q.correctIndex, greaterThanOrEqualTo(0));
        expect(q.correctIndex, lessThan(q.options.length));
        expect(q.options[q.correctIndex], isNotEmpty);
        expect(q.explanation, isNotEmpty);
      }
    });

    test('las preguntas basicas tienen 4 opciones cada una', () {
      final questions = QuizGenerator.generate(
        elements: elements,
        compounds: compounds,
        mode: QuizMode.elementsBasics,
        total: 5,
      );
      for (final q in questions) {
        expect(q.options.length, 4);
      }
    });

    test('genera preguntas nuevas de compuestos con opciones únicas', () {
      final questions = QuizGenerator.generate(
        elements: elements,
        compounds: compounds,
        mode: QuizMode.compounds,
        total: 100,
      );
      final types = questions.map((question) => question.questionType).toSet();

      expect(types, containsAll(['compound_use', 'state', 'molar_mass']));
      for (final question in questions) {
        expect(question.options.length, 4);
        expect(question.options.toSet().length, question.options.length);
        expect(
          question.options.every((option) => option.trim().isNotEmpty),
          isTrue,
        );
      }
    });

    test('las preguntas de elementos tienen opciones únicas y no vacías', () {
      final questions = QuizGenerator.generate(
        elements: elements,
        compounds: compounds,
        mode: QuizMode.mixed,
        total: 100,
        random: Random(42),
      ).where((question) => question.itemType == 'element');

      expect(questions, isNotEmpty);

      for (final question in questions) {
        expect(question.options, hasLength(4));
        expect(question.options.toSet(), hasLength(4));
        expect(
          question.options.every((option) => option.trim().isNotEmpty),
          isTrue,
        );
      }
    });

    test('puede devolver todo el conjunto de preguntas candidatas', () {
      final allQuestions = QuizGenerator.generate(
        elements: elements,
        compounds: compounds,
        mode: QuizMode.mixed,
        total: null,
        random: Random(42),
      );

      final limitedQuestions = QuizGenerator.generate(
        elements: elements,
        compounds: compounds,
        mode: QuizMode.mixed,
        total: 10,
        random: Random(42),
      );

      expect(allQuestions.length, greaterThan(10));
      expect(limitedQuestions, hasLength(10));
    });

    test('devuelve una lista vacía cuando total es cero', () {
      final questions = QuizGenerator.generate(
        elements: elements,
        compounds: compounds,
        total: 0,
        random: Random(42),
      );

      expect(questions, isEmpty);
    });
    test('el repaso encuentra preguntas mediante una masteryKey secundaria',
        () {
      final allReviewQuestions = QuizGenerator.generate(
        elements: elements,
        compounds: compounds,
        mode: QuizMode.reviewDue,
        total: null,
        random: Random(42),
      );

      final sharedQuestion = allReviewQuestions.firstWhere(
        (question) => question.questionType == 'shared_category',
      );

      expect(sharedQuestion.allItemIds, hasLength(2));
      expect(sharedQuestion.masteryKeys, hasLength(2));

      final secondaryMasteryKey = sharedQuestion.masteryKeys.last;

      final filteredQuestions = QuizGenerator.generate(
        elements: elements,
        compounds: compounds,
        mode: QuizMode.reviewDue,
        allowedMasteryKeys: {secondaryMasteryKey},
        total: null,
        random: Random(42),
      );

      expect(filteredQuestions, isNotEmpty);

      expect(
        filteredQuestions.every(
          (question) => question.masteryKeys.contains(secondaryMasteryKey),
        ),
        isTrue,
      );

      expect(
        filteredQuestions.any(
          (question) => question.questionType == 'shared_category',
        ),
        isTrue,
      );
    });
    test('shared_category conserva los ids de ambos elementos', () {
      final questions = QuizGenerator.generate(
        elements: elements,
        compounds: compounds,
        mode: QuizMode.elementCategories,
        total: null,
        random: Random(42),
      );

      final sharedQuestions = questions.where(
        (question) => question.questionType == 'shared_category',
      );

      expect(sharedQuestions, isNotEmpty);

      for (final question in sharedQuestions) {
        expect(question.itemIds, hasLength(2));
        expect(question.itemIds.toSet(), hasLength(2));
        expect(question.itemId, question.itemIds.first);
        expect(question.masteryKeys, hasLength(2));
      }
    });
  });
}
