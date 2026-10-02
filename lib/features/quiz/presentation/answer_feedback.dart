import 'package:flutter/material.dart';

class AnswerFeedback extends StatelessWidget {
  final bool isCorrect;
  final String selectedAnswer;
  final String correctAnswer;
  final String explanation;

  const AnswerFeedback({
    super.key,
    required this.isCorrect,
    required this.selectedAnswer,
    required this.correctAnswer,
    required this.explanation,
  });

  @override
  Widget build(BuildContext context) {
    final color = isCorrect ? Colors.green.shade800 : Colors.red.shade800;
    final hasExplanation = explanation.trim().isNotEmpty;

    final semanticLabel = [
      isCorrect ? 'Respuesta correcta.' : 'Respuesta incorrecta.',
      if (!isCorrect) 'Tu respuesta: $selectedAnswer.',
      if (!isCorrect) 'Respuesta correcta: $correctAnswer.',
      if (hasExplanation) 'Explicación: ${explanation.trim()}',
    ].join(' ');

    return Semantics(
      container: true,
      liveRegion: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color.withAlpha(24),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withAlpha(110)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isCorrect
                          ? Icons.check_circle_outline
                          : Icons.cancel_outlined,
                      color: color,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isCorrect ? '¡Correcto!' : 'Incorrecto',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                  ],
                ),
                if (!isCorrect) ...[
                  const SizedBox(height: 8),
                  Text('Tu respuesta: $selectedAnswer'),
                  Text('Respuesta correcta: $correctAnswer'),
                ],
                if (hasExplanation) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Explicación:',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(explanation),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
