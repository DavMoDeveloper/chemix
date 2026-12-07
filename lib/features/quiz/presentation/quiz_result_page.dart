import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../domain/quiz_generator.dart';

String repeatLocationForQuizMode(QuizMode mode, {String? targetElementId}) {
  if (mode == QuizMode.reviewDue) return '/quiz/review';
  final location = '/quiz?mode=${mode.name}';
  if (targetElementId == null || targetElementId.trim().isEmpty) {
    return location;
  }
  return '$location&elementId=${Uri.encodeQueryComponent(targetElementId)}';
}

class QuizResultPage extends StatefulWidget {
  final int score;
  final int total;
  final bool showPremiumInvite;
  final QuizMode mode;
  final List<String> reinforcedTopics;
  final List<String> pendingTopics;
  final String? targetElementId;

  const QuizResultPage({
    super.key,
    required this.score,
    required this.total,
    this.showPremiumInvite = false,
    this.mode = QuizMode.mixed,
    this.reinforcedTopics = const [],
    this.pendingTopics = const [],
    this.targetElementId,
  });

  @override
  State<QuizResultPage> createState() => _QuizResultPageState();
}

class _QuizResultPageState extends State<QuizResultPage>
    with TickerProviderStateMixin {
  late final AnimationController _scaleCtrl;
  late final AnimationController _progressCtrl;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _progressAnim;
  bool _premiumInviteDismissed = false;

  bool get hasResults => widget.total > 0;
  bool get perfect => hasResults && widget.score == widget.total;
  bool get great => hasResults && widget.score >= (widget.total * 0.8).ceil();

  double get percent {
    if (!hasResults) return 0;
    return (widget.score / widget.total).clamp(0.0, 1.0).toDouble();
  }

  @override
  void initState() {
    super.initState();
    _scaleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 650));
    _progressCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));

    _scaleAnim = CurvedAnimation(parent: _scaleCtrl, curve: Curves.elasticOut);
    _progressAnim =
        CurvedAnimation(parent: _progressCtrl, curve: Curves.easeOut);

    _progressCtrl.forward();
    if (perfect || great) _scaleCtrl.forward();
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    _progressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final (emoji, message, messageColor) = switch (true) {
      _ when !hasResults => (
          '📚',
          'No hay resultados disponibles',
          Colors.grey,
        ),
      _ when perfect => ('🎉', '¡Perfecto! ¡Eres increíble!', Colors.amber),
      _ when great => ('🔥', '¡Muy bien! Sigue así', Colors.orange),
      _ when widget.score >= widget.total ~/ 2 => (
          '💪',
          'Buen intento, puedes hacerlo mejor',
          colorScheme.primary
        ),
      _ => ('📚', 'Sigue practicando, ¡tú puedes!', Colors.grey),
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Resultado'), centerTitle: true),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final minimumHeight = (constraints.maxHeight - 48)
                .clamp(0.0, double.infinity)
                .toDouble();

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: minimumHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Emoji animado
                    ScaleTransition(
                      scale: _scaleAnim.value == 0 && !(perfect || great)
                          ? const AlwaysStoppedAnimation(1.0)
                          : _scaleAnim,
                      child: Text(emoji, style: const TextStyle(fontSize: 72)),
                    ),
                    const SizedBox(height: 24),

                    // Indicador circular de progreso
                    SizedBox(
                      width: 140,
                      height: 140,
                      child: AnimatedBuilder(
                        animation: _progressAnim,
                        builder: (context, _) {
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              CircularProgressIndicator(
                                value: percent * _progressAnim.value,
                                strokeWidth: 10,
                                backgroundColor:
                                    colorScheme.surfaceContainerHighest,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  perfect
                                      ? Colors.amber
                                      : great
                                          ? Colors.orange
                                          : colorScheme.primary,
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${widget.score}/${widget.total}',
                                    style:
                                        theme.textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    '${(percent * 100).toStringAsFixed(0)}%',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Mensaje
                    Text(
                      message,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: messageColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),

                    if (widget.reinforcedTopics.isNotEmpty ||
                        widget.pendingTopics.isNotEmpty) ...[
                      _SessionSummaryCard(
                        reinforcedTopics: widget.reinforcedTopics,
                        pendingTopics: widget.pendingTopics,
                      ),
                      const SizedBox(height: 24),
                    ],

                    if (hasResults &&
                        widget.showPremiumInvite &&
                        !_premiumInviteDismissed) ...[
                      _PremiumInviteCard(
                        onViewPremium: () => context.go('/premium'),
                        onDismiss: () => setState(() {
                          _premiumInviteDismissed = true;
                        }),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Botones
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => context.go(
                          repeatLocationForQuizMode(
                            widget.mode,
                            targetElementId: widget.targetElementId,
                          ),
                        ),
                        icon: const Icon(Icons.replay),
                        label: const Text('Repetir quiz'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => context.go('/quiz/review'),
                        icon: const Icon(Icons.menu_book_outlined),
                        label: const Text('Repasar temas pendientes'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => context.go('/'),
                      child: const Text('Volver al inicio'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PremiumInviteCard extends StatelessWidget {
  final VoidCallback onViewPremium;
  final VoidCallback onDismiss;

  const _PremiumInviteCard({
    required this.onViewPremium,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      color: colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.workspace_premium_outlined),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '¿Quieres mejorar más rápido?',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Con Premium tienes quizzes ilimitados, progreso completo y sin anuncios.',
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              children: [
                TextButton(
                  onPressed: onDismiss,
                  child: const Text('Ahora no'),
                ),
                FilledButton(
                  onPressed: onViewPremium,
                  child: const Text('Ver Premium'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionSummaryCard extends StatelessWidget {
  final List<String> reinforcedTopics;
  final List<String> pendingTopics;

  const _SessionSummaryCard({
    required this.reinforcedTopics,
    required this.pendingTopics,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Resumen de aprendizaje',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            if (reinforcedTopics.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('Temas reforzados'),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final topic in reinforcedTopics)
                    Chip(
                      avatar: const Icon(Icons.check_circle_outline, size: 18),
                      label: Text(topic),
                    ),
                ],
              ),
            ],
            if (pendingTopics.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('Temas pendientes'),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final topic in pendingTopics)
                    Chip(
                      avatar: Icon(
                        Icons.history_edu_outlined,
                        size: 18,
                        color: colorScheme.error,
                      ),
                      label: Text(topic),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
