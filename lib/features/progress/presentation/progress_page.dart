import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../elements/data/elements_repository.dart';
import '../bloc/progress_bloc.dart';
import '../bloc/progress_event.dart';
import '../bloc/progress_state.dart';
import '../data/progress_repository.dart';
import '../domain/element_progress.dart';
import 'review_today_card.dart';

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});
  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  @override
  void initState() {
    super.initState();
    context.read<ProgressBloc>().add(ProgressStarted());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProgressBloc, ProgressState>(
      builder: (context, state) {
        if (state is ProgressError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 56),
                const SizedBox(height: 12),
                Text(state.message, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => context
                      .read<ProgressBloc>()
                      .add(ProgressStarted(retry: true)),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }
        if (state is! ProgressLoaded) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = state.data;
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final weakTopics = data.topics.take(4).toList();
        final weakElements = ElementProgressAggregator.weakest(
          data.masteryItems,
        );

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Tu aprendizaje',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => context.go('/quiz/review'),
                  icon: const Icon(Icons.today_outlined),
                  label: Text(
                      '${state.reviewPreview?.pendingCount ?? data.dueReviewCount}'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (state.reviewPreview != null)
              ReviewTodayCard(preview: state.reviewPreview!),
            const SizedBox(height: 12),
            _StatCard(
              title: 'Dominio de elementos',
              icon: Icons.science_outlined,
              color: colorScheme.primary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${(data.learnedPercent * 100).toStringAsFixed(0)}%',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colorScheme.primary,
                        ),
                      ),
                      Text(
                        '${(data.learnedPercent * 118).round()} / 118',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: data.learnedPercent,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MiniStat(
                    title: 'Quizzes',
                    value: '${data.quizzesCompleted}',
                    icon: Icons.quiz_outlined,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MiniStat(
                    title: 'Racha',
                    value: '${data.streak} dias',
                    icon: Icons.local_fire_department_outlined,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MiniStat(
                    title: 'Dominados',
                    value: '${data.masteredCount}',
                    icon: Icons.verified_outlined,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MiniStat(
                    title: 'Pendientes',
                    value:
                        '${state.reviewPreview?.pendingCount ?? data.dueReviewCount}',
                    icon: Icons.schedule_outlined,
                    color: Colors.indigo,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Necesitas reforzar',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            _ReinforceElementsCard(progress: weakElements),
            const SizedBox(height: 16),
            Text(
              'Temas que conviene reforzar',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            if (weakTopics.isEmpty)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.route_outlined),
                  title: const Text('Empieza una ruta'),
                  subtitle:
                      const Text('Practica para desbloquear diagnosticos.'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/learn'),
                ),
              )
            else
              ...weakTopics.map((topic) => _TopicTile(topic: topic)),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.route_outlined),
                title: const Text('Rutas de aprendizaje'),
                subtitle: const Text('Elige que quieres practicar ahora.'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go('/learn'),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ReinforceElementsCard extends StatelessWidget {
  final List<ElementProgress> progress;

  const _ReinforceElementsCard({required this.progress});

  @override
  Widget build(BuildContext context) {
    if (progress.isEmpty) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.insights_outlined),
          title: Text('Aún estamos conociendo tu progreso'),
          subtitle: Text(
            'Responde al menos 3 preguntas de un elemento para recibir recomendaciones.',
          ),
        ),
      );
    }

    return FutureBuilder<List<ElementItem>>(
      future: context.read<ElementsRepository>().getAll(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        final elements = {
          for (final element in snapshot.data!) element.id: element,
        };
        final visible = progress
            .where((item) => elements.containsKey(item.elementId))
            .toList(growable: false);

        return Card(
          child: Column(
            children: [
              for (var index = 0; index < visible.length; index++) ...[
                _ReinforceElementTile(
                  progress: visible[index],
                  element: elements[visible[index].elementId]!,
                ),
                if (index != visible.length - 1) const Divider(height: 1),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ReinforceElementTile extends StatelessWidget {
  final ElementProgress progress;
  final ElementItem element;

  const _ReinforceElementTile({
    required this.progress,
    required this.element,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (progress.accuracy * 100).round();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              element.symbol,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${element.symbol} — ${element.name}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text('$percent% de aciertos · ${progress.status.label}'),
              ],
            ),
          ),
          TextButton(
            onPressed: () => context.go(
              '/quiz?mode=elementsBasics&elementId=${Uri.encodeQueryComponent(element.id)}',
            ),
            child: const Text('Practicar'),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _MiniStat({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return _StatCard(
      title: title,
      icon: icon,
      color: color,
      child: Text(
        value,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _TopicTile extends StatelessWidget {
  final TopicProgress topic;

  const _TopicTile({required this.topic});

  @override
  Widget build(BuildContext context) {
    final percent = (topic.mastery * 100).round();
    return Card(
      child: ListTile(
        title: Text(topic.label),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: LinearProgressIndicator(
            value: topic.mastery,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('$percent%',
                style: const TextStyle(fontWeight: FontWeight.w800)),
            if (topic.due > 0)
              Text(
                '${topic.due} por repasar',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Widget child;

  const _StatCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}
