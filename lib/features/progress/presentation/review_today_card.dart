import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../quiz/domain/review_preview.dart';

class ReviewTodayCard extends StatelessWidget {
  final ReviewPreview preview;
  final VoidCallback? onReview;

  const ReviewTodayCard({
    super.key,
    required this.preview,
    this.onReview,
  });

  @override
  Widget build(BuildContext context) {
    final hasPending = !preview.isEmpty;
    final color = hasPending ? Colors.indigo : Colors.green;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withAlpha(24),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withAlpha(90)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              hasPending ? Icons.today_outlined : Icons.check_circle_outline,
              color: color,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasPending ? 'Repaso de hoy' : 'Vas al día',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    hasPending
                        ? '${preview.pendingCount} ${preview.pendingCount == 1 ? 'pregunta lista' : 'preguntas listas'} para reforzar.'
                        : 'No tienes repasos pendientes por ahora.',
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: hasPending
                  ? onReview ?? () => context.go('/quiz/review')
                  : null,
              icon: const Icon(Icons.play_arrow),
              tooltip: 'Repasar',
            ),
          ],
        ),
      ),
    );
  }
}
