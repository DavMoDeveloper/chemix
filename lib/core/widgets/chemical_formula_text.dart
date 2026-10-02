import 'package:flutter/material.dart';

class ChemicalFormulaText extends StatelessWidget {
  final String formula;
  final TextStyle? style;
  final TextAlign textAlign;
  final int? maxLines;
  final TextOverflow overflow;

  const ChemicalFormulaText(
    this.formula, {
    super.key,
    this.style,
    this.textAlign = TextAlign.start,
    this.maxLines,
    this.overflow = TextOverflow.clip,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = DefaultTextStyle.of(context).style.merge(style);
    return RichText(
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      text: TextSpan(
        style: effectiveStyle,
        children: _spans(effectiveStyle),
      ),
    );
  }

  List<InlineSpan> _spans(TextStyle baseStyle) {
    final result = <InlineSpan>[];
    final chargeMarker = formula.indexOf('^');
    final formulaPart =
        chargeMarker < 0 ? formula : formula.substring(0, chargeMarker);
    final explicitCharge =
        chargeMarker < 0 ? '' : formula.substring(chargeMarker + 1);

    var normal = StringBuffer();
    void flushNormal() {
      if (normal.isEmpty) return;
      result.add(TextSpan(text: normal.toString()));
      normal = StringBuffer();
    }

    for (var index = 0; index < formulaPart.length; index++) {
      final character = formulaPart[index];
      final trailingCharge = index == formulaPart.length - 1 &&
          (character == '+' || character == '-');
      if (_isDigit(character) || trailingCharge) {
        flushNormal();
        result.add(_indexSpan(
          character,
          baseStyle,
          superscript: trailingCharge,
        ));
      } else {
        normal.write(character);
      }
    }
    flushNormal();
    for (final character in explicitCharge.characters) {
      result.add(_indexSpan(character, baseStyle, superscript: true));
    }
    return result;
  }

  InlineSpan _indexSpan(
    String value,
    TextStyle baseStyle, {
    required bool superscript,
  }) {
    final baseSize = baseStyle.fontSize ?? 14;
    return WidgetSpan(
      alignment: PlaceholderAlignment.baseline,
      baseline: TextBaseline.alphabetic,
      child: Transform.translate(
        offset: Offset(0, superscript ? -baseSize * 0.28 : baseSize * 0.20),
        child: Text(
          value,
          style: baseStyle.copyWith(fontSize: baseSize * 0.68),
        ),
      ),
    );
  }

  bool _isDigit(String value) {
    final code = value.codeUnitAt(0);
    return code >= 48 && code <= 57;
  }
}
