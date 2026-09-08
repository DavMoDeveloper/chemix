import 'dart:math';

import '../../compounds/data/compounds_repository.dart';
import '../../elements/data/elements_repository.dart';

class DistractorGenerator {
  const DistractorGenerator._();

  static const List<Set<String>> _relatedElementCategories = [
    {
      'Metal alcalino',
      'Metal alcalinotérreo',
      'Metal de transición',
      'Metal postransición',
    },
    {
      'No metal',
      'Halógeno',
      'Gas noble',
      'Metaloide',
    },
    {
      'Lantánido',
      'Actínido',
      'Metal de transición',
    },
  ];

  static List<ElementItem> pickElementsOutsideCategory(
    ElementItem correct,
    List<ElementItem> elements,
    Random random, {
    required int count,
  }) {
    final candidates = elements
        .where(
          (element) =>
              element.id != correct.id &&
              element.name.trim().isNotEmpty &&
              element.name != correct.name &&
              element.category.trim().isNotEmpty &&
              element.category != correct.category,
        )
        .toList()
      ..shuffle(random);

    final relatedCategories = pickRelatedCategories(
      correct.category,
      candidates.map((element) => element.category),
      random,
      count: count,
    );

    final selected = <ElementItem>[];
    final selectedIds = <String>{};

    for (final category in relatedCategories) {
      final categoryCandidates = candidates
          .where(
            (element) =>
                element.category == category &&
                !selectedIds.contains(element.id),
          )
          .toList()
        ..shuffle(random);

      if (categoryCandidates.isNotEmpty) {
        final element = categoryCandidates.first;
        selected.add(element);
        selectedIds.add(element.id);
      }
    }

    if (selected.length < count) {
      final remaining = candidates
          .where((element) => !selectedIds.contains(element.id))
          .toList()
        ..shuffle(random);

      for (final element in remaining) {
        selected.add(element);
        selectedIds.add(element.id);

        if (selected.length == count) {
          break;
        }
      }
    }

    return selected.take(count).toList();
  }

  static List<ElementItem> pickNearbyAtomicNumberElements(
    ElementItem correct,
    List<ElementItem> elements,
    Random random, {
    required int count,
  }) {
    final candidates = elements
        .where(
          (element) =>
              element.id != correct.id &&
              element.name.trim().isNotEmpty &&
              element.name != correct.name,
        )
        .toList()
      ..shuffle(random);

    candidates.sort(
      (first, second) =>
          (first.atomicNumber - correct.atomicNumber).abs().compareTo(
                (second.atomicNumber - correct.atomicNumber).abs(),
              ),
    );

    return candidates.take(count).toList();
  }

  static List<String> pickDistinctTextValues({
    required String correct,
    required Iterable<String> values,
    required Random random,
    required int count,
  }) {
    if (count <= 0) {
      return const [];
    }

    final normalizedCorrect = _normalizeText(correct);
    final normalizedValues = <String>{};
    final candidates = <String>[];

    for (final value in values) {
      final trimmedValue = value.trim();
      final normalizedValue = _normalizeText(trimmedValue);

      if (normalizedValue.isEmpty ||
          normalizedValue == normalizedCorrect ||
          normalizedValues.contains(normalizedValue)) {
        continue;
      }

      normalizedValues.add(normalizedValue);
      candidates.add(trimmedValue);
    }

    candidates.shuffle(random);
    return candidates.take(count).toList();
  }

  static List<CompoundItem> pickRelatedCompounds(
    CompoundItem correct,
    List<CompoundItem> compounds,
    Random random, {
    required int count,
  }) {
    final candidates = compounds
        .where(
          (compound) =>
              compound.id != correct.id &&
              compound.name.trim().isNotEmpty &&
              compound.formula.trim().isNotEmpty &&
              compound.name != correct.name &&
              compound.formula != correct.formula,
        )
        .toList()
      ..shuffle(random);

    candidates.sort(
      (first, second) => _compoundSimilarityScore(
        second,
        correct,
      ).compareTo(
        _compoundSimilarityScore(first, correct),
      ),
    );

    return candidates.take(count).toList();
  }

  static int _compoundSimilarityScore(
    CompoundItem candidate,
    CompoundItem correct,
  ) {
    final candidateFormula = candidate.formula.trim().toLowerCase();
    final correctFormula = correct.formula.trim().toLowerCase();
    final candidateName = candidate.name.trim().toLowerCase();
    final correctName = correct.name.trim().toLowerCase();

    var score = 0;

    if (candidate.category == correct.category) {
      score += 4;
    }

    if (candidate.state == correct.state) {
      score += 1;
    }

    if (candidateFormula.isNotEmpty &&
        correctFormula.isNotEmpty &&
        candidateFormula[0] == correctFormula[0]) {
      score += 2;
    }

    final formulaLengthDifference =
        (candidateFormula.length - correctFormula.length).abs();

    if (formulaLengthDifference == 0) {
      score += 2;
    } else if (formulaLengthDifference <= 2) {
      score += 1;
    }

    if (candidateName.isNotEmpty &&
        correctName.isNotEmpty &&
        candidateName[0] == correctName[0]) {
      score += 1;
    }

    return score;
  }

  static List<String> pickRelatedCategories(
    String correct,
    Iterable<String> categories,
    Random random, {
    required int count,
  }) {
    final candidates = categories
        .map((category) => category.trim())
        .where(
          (category) => category.isNotEmpty && category != correct,
        )
        .toSet();

    final relatedGroup = _relatedElementCategories.firstWhere(
      (group) => group.contains(correct),
      orElse: () => const {},
    );

    final related = candidates
        .where((category) => relatedGroup.contains(category))
        .toList()
      ..shuffle(random);

    final remaining = candidates
        .where((category) => !relatedGroup.contains(category))
        .toList()
      ..shuffle(random);

    return [...related, ...remaining].take(count).toList();
  }

  static List<ElementItem> pickSimilarNameElements(
    ElementItem correct,
    List<ElementItem> elements,
    Random random, {
    required int count,
  }) {
    final candidates = elements
        .where(
          (element) =>
              element.id != correct.id &&
              element.name.trim().isNotEmpty &&
              element.name != correct.name,
        )
        .toList()
      ..shuffle(random);

    candidates.sort(
      (first, second) => _nameSimilarityScore(
        second,
        correct,
      ).compareTo(
        _nameSimilarityScore(first, correct),
      ),
    );

    return candidates.take(count).toList();
  }

  static int _nameSimilarityScore(
    ElementItem candidate,
    ElementItem correct,
  ) {
    final candidateName = candidate.name.toLowerCase();
    final correctName = correct.name.toLowerCase();

    var score = 0;

    if (candidate.category == correct.category) {
      score += 4;
    }

    if (candidateName[0] == correctName[0]) {
      score += 3;
    }

    final lengthDifference = (candidateName.length - correctName.length).abs();

    if (lengthDifference == 0) {
      score += 2;
    } else if (lengthDifference <= 2) {
      score += 1;
    }

    return score;
  }

  static List<int> pickNearbyAtomicNumbers(
    int correct,
    Random random, {
    required int count,
    int minimum = 1,
    int maximum = 118,
  }) {
    if (minimum > maximum) {
      throw ArgumentError('minimum no puede ser mayor que maximum');
    }

    if (correct < minimum || correct > maximum) {
      throw RangeError.range(correct, minimum, maximum, 'correct');
    }

    final candidates = List.generate(
      maximum - minimum + 1,
      (index) => minimum + index,
    ).where((number) => number != correct).toList()
      ..shuffle(random);

    candidates.sort(
      (first, second) =>
          (first - correct).abs().compareTo((second - correct).abs()),
    );

    return candidates.take(count).toList();
  }

  static List<ElementItem> pickDistinctElements(
    List<ElementItem> elements,
    Random random, {
    required int count,
    required Set<String> excludeIds,
  }) {
    final candidates = elements
        .where((element) => !excludeIds.contains(element.id))
        .toList()
      ..shuffle(random);

    return candidates.take(count).toList();
  }

  static List<ElementItem> pickSimilarSymbolElements(
    ElementItem correct,
    List<ElementItem> elements,
    Random random, {
    required int count,
  }) {
    final candidates = elements
        .where(
          (element) =>
              element.id != correct.id &&
              element.symbol.trim().isNotEmpty &&
              element.symbol != correct.symbol,
        )
        .toList()
      ..shuffle(random);

    candidates.sort(
      (first, second) => _symbolSimilarityScore(
        second,
        correct,
      ).compareTo(
        _symbolSimilarityScore(first, correct),
      ),
    );

    return candidates.take(count).toList();
  }

  static List<CompoundItem> pickDistinctCompounds(
    List<CompoundItem> compounds,
    Random random, {
    required int count,
    required Set<String> excludeIds,
  }) {
    final candidates = compounds
        .where((compound) => !excludeIds.contains(compound.id))
        .toList()
      ..shuffle(random);

    return candidates.take(count).toList();
  }

  static int _symbolSimilarityScore(
    ElementItem candidate,
    ElementItem correct,
  ) {
    final candidateSymbol = candidate.symbol.toLowerCase();
    final correctSymbol = correct.symbol.toLowerCase();

    var score = 0;

    if (candidateSymbol[0] == correctSymbol[0]) {
      score += 4;
    }

    if (candidateSymbol.length == correctSymbol.length) {
      score += 3;
    }

    if (candidate.category == correct.category) {
      score += 1;
    }

    return score;
  }

  static String _normalizeText(String value) {
    return value.trim().toLowerCase();
  }
}
