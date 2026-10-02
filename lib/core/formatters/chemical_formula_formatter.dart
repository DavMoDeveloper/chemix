class ChemicalFormulaFormatter {
  const ChemicalFormulaFormatter._();

  /// Conserva la notación química ASCII para textos que no pueden contener
  /// spans. La representación visual con índices se realiza en
  /// [ChemicalFormulaText], sin depender de glifos Unicode de la tipografía.
  static String format(String formula) {
    return formula;
  }
}
