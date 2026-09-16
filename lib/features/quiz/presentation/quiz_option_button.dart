import 'package:flutter/material.dart';

class QuizOptionButton extends StatelessWidget {
  final String text;
  final int index;
  final int total;
  final bool hasAnswered;
  final bool isSelected;
  final bool isCorrect;
  final VoidCallback onPressed;

  const QuizOptionButton({
    super.key,
    required this.text,
    required this.index,
    required this.total,
    required this.hasAnswered,
    required this.isSelected,
    required this.isCorrect,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final backgroundColor = _backgroundColor(context);
    final semanticStatus = switch ((hasAnswered, isSelected, isCorrect)) {
      (true, true, true) => ', seleccionada, correcta',
      (true, true, false) => ', seleccionada, incorrecta',
      (true, false, true) => ', respuesta correcta',
      _ => '',
    };

    return Semantics(
      button: true,
      enabled: !hasAnswered,
      selected: isSelected,
      label: 'Opción ${index + 1} de $total: $text$semanticStatus',
      onTap: hasAnswered ? null : onPressed,
      child: ExcludeSemantics(
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(48, 48),
              backgroundColor: backgroundColor,
              foregroundColor: hasAnswered
                  ? Colors.white
                  : Theme.of(context).colorScheme.onPrimary,
              disabledBackgroundColor: backgroundColor,
              disabledForegroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            onPressed: hasAnswered ? null : onPressed,
            child: Text(text, textAlign: TextAlign.center),
          ),
        ),
      ),
    );
  }

  Color _backgroundColor(BuildContext context) {
    if (!hasAnswered) return Theme.of(context).colorScheme.primary;
    if (isSelected && isCorrect) return Colors.green.shade800;
    if (isSelected) return Colors.red.shade800;
    if (isCorrect) return Colors.green.shade800;
    return Colors.grey.shade700;
  }
}
