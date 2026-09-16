import 'package:chemix/core/formatters/chemical_formula_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChemicalFormulaFormatter', () {
    test('convierte cantidades de átomos a subíndices', () {
      expect(ChemicalFormulaFormatter.format('H2O'), 'H₂O');
      expect(ChemicalFormulaFormatter.format('C2H5OH'), 'C₂H₅OH');
      expect(ChemicalFormulaFormatter.format('C6H12O6'), 'C₆H₁₂O₆');
    });

    test('convierte cargas simples a superíndices', () {
      expect(ChemicalFormulaFormatter.format('Na+'), 'Na⁺');
      expect(ChemicalFormulaFormatter.format('Cl-'), 'Cl⁻');
      expect(ChemicalFormulaFormatter.format('NH4+'), 'NH₄⁺');
    });

    test('admite magnitudes de carga después de un circunflejo', () {
      expect(ChemicalFormulaFormatter.format('Ca^2+'), 'Ca²⁺');
      expect(ChemicalFormulaFormatter.format('SO4^2-'), 'SO₄²⁻');
    });

    test('mantiene caracteres que ya están formateados', () {
      expect(ChemicalFormulaFormatter.format('H₂SO₄'), 'H₂SO₄');
      expect(ChemicalFormulaFormatter.format('Na⁺'), 'Na⁺');
      expect(ChemicalFormulaFormatter.format(''), isEmpty);
    });
  });
}
