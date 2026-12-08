import '../../compounds/data/compounds_repository.dart';
import '../../elements/data/elements_repository.dart';
import 'question.dart';

/// Contenido reconocible para la sesión general de Quiz rápido.
/// Los símbolos se resuelven a los IDs del catálogo local al cargarlo.
class QuickQuizContent {
  const QuickQuizContent._();

  static const elementSymbols = <String>{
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

  static const compoundIds = <String>{
    'water',
    'carbon-dioxide',
    'sodium-chloride',
    'glucose',
    'ethanol',
  };

  static List<ElementItem> elements(Iterable<ElementItem> catalog) =>
      catalog.where((item) => elementSymbols.contains(item.symbol)).toList();

  static List<CompoundItem> compounds(Iterable<CompoundItem> catalog) =>
      catalog.where((item) => compoundIds.contains(item.id)).toList();

  static bool accepts(
    Question question, {
    required List<ElementItem> elements,
    required List<CompoundItem> compounds,
  }) {
    if (question.resolvedDifficulty != 'basic' ||
        question.options.length < 2 ||
        question.correctIndex < 0 ||
        question.correctIndex >= question.options.length) {
      return false;
    }

    if (question.itemType == 'element') {
      final byId = {for (final item in elements) item.id: item};
      if (!question.allItemIds.every(byId.containsKey)) return false;
      final item = byId[question.itemId];
      if (item == null) return false;

      final expected = switch (question.questionType) {
        'symbol_to_name' ||
        'atomic_number_to_element' ||
        'curated_atomic_number' ||
        'curated_symbol_to_element' =>
          item.name,
        'name_to_symbol' ||
        'curated_symbol' ||
        'curated_name_to_symbol' =>
          item.symbol,
        'atomic_number' => item.atomicNumber.toString(),
        _ => null,
      };
      if (expected == null || question.correctAnswer != expected) return false;

      final allowedOptions = switch (question.questionType) {
        'symbol_to_name' ||
        'atomic_number_to_element' ||
        'curated_atomic_number' ||
        'curated_symbol_to_element' =>
          elements.map((item) => item.name).toSet(),
        'name_to_symbol' ||
        'curated_symbol' ||
        'curated_name_to_symbol' =>
          elements.map((item) => item.symbol).toSet(),
        'atomic_number' => <String>{
            for (final item in elements) item.atomicNumber.toString(),
          },
        _ => <String>{},
      };
      // Los números próximos son distractores válidos aunque no pertenezcan
      // al conjunto de elementos estudiados.
      return question.questionType == 'atomic_number'
          ? question.options.every((option) => int.tryParse(option) != null)
          : question.options.every(allowedOptions.contains);
    }

    if (question.itemType == 'compound') {
      final byId = {for (final item in compounds) item.id: item};
      if (!question.allItemIds.every(byId.containsKey)) return false;
      final item = byId[question.itemId];
      if (item == null) return false;

      if (question.questionType == 'formula_to_name' ||
          question.questionType == 'curated_formula_to_name') {
        final names = compounds.map((compound) => compound.name).toSet();
        return question.correctAnswer == item.name &&
            question.options.every(names.contains);
      }
      if (question.questionType == 'name_to_formula' ||
          question.questionType == 'curated_name_to_formula') {
        final formulas = compounds
            .map((compound) => _plainFormula(compound.formula))
            .toSet();
        return _plainFormula(question.correctAnswer) ==
                _plainFormula(item.formula) &&
            question.options
                .every((option) => formulas.contains(_plainFormula(option)));
      }
    }
    return false;
  }

  static String _plainFormula(String formula) => formula
      .replaceAll('₀', '0')
      .replaceAll('₁', '1')
      .replaceAll('₂', '2')
      .replaceAll('₃', '3')
      .replaceAll('₄', '4')
      .replaceAll('₅', '5')
      .replaceAll('₆', '6')
      .replaceAll('₇', '7')
      .replaceAll('₈', '8')
      .replaceAll('₉', '9')
      .trim();
}
