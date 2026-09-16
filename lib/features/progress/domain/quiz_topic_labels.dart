class QuizTopicLabels {
  const QuizTopicLabels._();

  static const Map<String, String> _labels = {
    'element:symbol_to_name': 'Símbolo a nombre',
    'element:name_to_symbol': 'Nombre a símbolo',
    'element:atomic_number': 'Número atómico',
    'element:atomic_number_to_element': 'Número atómico a elemento',
    'element:category': 'Categorías de elementos',
    'element:category_to_element': 'Categoría a elemento',
    'element:shared_category': 'Categoría compartida',
    'element:element_use': 'Usos de elementos',
    'element:use_to_element': 'Uso a elemento',
    'compound:formula_to_name': 'Fórmula a compuesto',
    'compound:name_to_formula': 'Compuesto a fórmula',
    'compound:compound_category': 'Tipos de compuestos',
    'compound:safety': 'Seguridad química',
    'compound:compound_use': 'Usos de compuestos',
    'compound:state': 'Estados físicos',
    'compound:molar_mass': 'Masas molares',
    'element:curated_symbol': 'Símbolos de elementos',
    'element:curated_symbol_to_element': 'Símbolo a elemento',
    'element:curated_name_to_symbol': 'Nombre a símbolo',
    'element:curated_atomic_number': 'Número atómico a elemento',
    'element:curated_valence_electrons': 'Electrones de valencia',
    'element:curated_ion_electron_count': 'Electrones en iones',
    'element:curated_isotope_neutrons': 'Neutrones en isótopos',
    'element:curated_proton_count': 'Protones y número atómico',
    'element:curated_shared_category': 'Categoría compartida',
    'element:curated_category_identification': 'Identificación de categorías',
    'element:curated_category_to_element': 'Categoría a elemento',
    'element:curated_periodic_trend': 'Tendencias periódicas',
    'concept:curated_formula': 'Fórmulas de compuestos',
    'concept:safety_pictogram': 'Pictogramas de seguridad',
    'compound:curated_name_to_formula': 'Compuesto a fórmula',
    'compound:curated_compound_category': 'Tipos de compuestos',
    'compound:curated_molar_mass': 'Masas molares',
    'compound:curated_stoichiometry': 'Estequiometría',
    'compound:curated_physical_state': 'Estados físicos',
  };

  static String labelFor(String key) {
    final knownLabel = _labels[key];
    if (knownLabel != null) return knownLabel;

    if (key.startsWith('element:')) return 'Práctica de elementos';
    if (key.startsWith('compound:')) return 'Práctica de compuestos';
    if (key.startsWith('concept:')) return 'Conceptos de química';
    return 'Práctica de química';
  }

  static bool isKnown(String key) => _labels.containsKey(key);
}
