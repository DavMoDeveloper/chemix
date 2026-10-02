import 'package:chemix/core/widgets/chemical_formula_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('representa subíndices con dígitos normales desplazados', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ChemicalFormulaText('C6H12O6')),
      ),
    );

    expect(find.byType(ChemicalFormulaText), findsOneWidget);
    expect(find.text('6'), findsNWidgets(2));
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.textContaining('₆'), findsNothing);
  });
}
