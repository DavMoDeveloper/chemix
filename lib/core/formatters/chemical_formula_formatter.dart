class ChemicalFormulaFormatter {
  const ChemicalFormulaFormatter._();

  static const Map<String, String> _subscripts = {
    '0': '₀',
    '1': '₁',
    '2': '₂',
    '3': '₃',
    '4': '₄',
    '5': '₅',
    '6': '₆',
    '7': '₇',
    '8': '₈',
    '9': '₉',
  };

  static const Map<String, String> _superscripts = {
    '0': '⁰',
    '1': '¹',
    '2': '²',
    '3': '³',
    '4': '⁴',
    '5': '⁵',
    '6': '⁶',
    '7': '⁷',
    '8': '⁸',
    '9': '⁹',
    '+': '⁺',
    '-': '⁻',
  };

  static String format(String formula) {
    if (formula.isEmpty) return formula;

    final chargeMarker = formula.indexOf('^');
    final formulaPart =
        chargeMarker == -1 ? formula : formula.substring(0, chargeMarker);
    final explicitCharge =
        chargeMarker == -1 ? '' : formula.substring(chargeMarker + 1);

    final buffer = StringBuffer();

    for (var index = 0; index < formulaPart.length; index++) {
      final character = formulaPart[index];
      final isTrailingCharge = index == formulaPart.length - 1 &&
          (character == '+' || character == '-');

      if (isTrailingCharge) {
        buffer.write(_superscripts[character]);
      } else {
        buffer.write(_subscripts[character] ?? character);
      }
    }

    for (final character in explicitCharge.split('')) {
      buffer.write(_superscripts[character] ?? character);
    }

    return buffer.toString();
  }
}
