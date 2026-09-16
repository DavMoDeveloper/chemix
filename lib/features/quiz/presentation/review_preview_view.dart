import 'package:flutter/material.dart';

import '../domain/review_preview.dart';

class ReviewPreviewView extends StatelessWidget {
  final ReviewPreview preview;
  final VoidCallback onStart;
  final VoidCallback onBack;

  const ReviewPreviewView({
    super.key,
    required this.preview,
    required this.onStart,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    if (preview.isEmpty) return _EmptyReviewView(onBack: onBack);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.auto_stories_outlined, size: 64),
          const SizedBox(height: 16),
          Text(
            '${preview.pendingCount} ${preview.pendingCount == 1 ? 'pregunta pendiente' : 'preguntas pendientes'}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Prepararemos una sesión enfocada en los temas que necesitan refuerzo.',
            textAlign: TextAlign.center,
          ),
          if (preview.topics.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              'Temas incluidos',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final topic in preview.topics) Chip(label: Text(topic)),
              ],
            ),
          ],
          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: onStart,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Comenzar repaso'),
          ),
          TextButton(onPressed: onBack, child: const Text('Volver')),
        ],
      ),
    );
  }
}

class ReviewPreviewErrorView extends StatelessWidget {
  final VoidCallback onRetry;
  final VoidCallback onBack;

  const ReviewPreviewErrorView({
    super.key,
    required this.onRetry,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56),
            const SizedBox(height: 16),
            const Text('No se pudo preparar tu repaso.'),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
            TextButton(onPressed: onBack, child: const Text('Volver')),
          ],
        ),
      ),
    );
  }
}

class _EmptyReviewView extends StatelessWidget {
  final VoidCallback onBack;

  const _EmptyReviewView({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.task_alt, size: 64, color: Colors.green),
            const SizedBox(height: 16),
            Text(
              'Todo al día',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            const Text('No tienes preguntas pendientes por repasar.'),
            const SizedBox(height: 20),
            FilledButton.tonal(
              onPressed: onBack,
              child: const Text('Volver a las rutas'),
            ),
          ],
        ),
      ),
    );
  }
}
