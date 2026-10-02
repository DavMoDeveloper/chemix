import 'package:chemix/core/formatters/chemical_formula_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChemicalFormulaFormatter', () {
    test('conserva la notación ASCII cuando no se pueden usar spans', () {
      expect(ChemicalFormulaFormatter.format('H2O'), 'H2O');
      expect(ChemicalFormulaFormatter.format('C2H5OH'), 'C2H5OH');
      expect(ChemicalFormulaFormatter.format('C6H12O6'), 'C6H12O6');
    });

    test('convierte cargas simples a superíndices', () {
      expect(ChemicalFormulaFormatter.format('Na+'), 'Na+');
      expect(ChemicalFormulaFormatter.format('Cl-'), 'Cl-');
      expect(ChemicalFormulaFormatter.format('NH4+'), 'NH4+');
    });

    test('admite magnitudes de carga después de un circunflejo', () {
      expect(ChemicalFormulaFormatter.format('Ca^2+'), 'Ca^2+');
      expect(ChemicalFormulaFormatter.format('SO4^2-'), 'SO4^2-');
    });

    test('mantiene caracteres que ya están formateados', () {
      expect(ChemicalFormulaFormatter.format('H₂SO₄'), 'H₂SO₄');
      expect(ChemicalFormulaFormatter.format('Na⁺'), 'Na⁺');
      expect(ChemicalFormulaFormatter.format(''), isEmpty);
    });
  });
}
