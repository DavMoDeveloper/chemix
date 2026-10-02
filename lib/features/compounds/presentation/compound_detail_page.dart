import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/chemical_formula_text.dart';
import '../../elements/data/elements_repository.dart';
import '../data/compounds_repository.dart';

class CompoundDetailPage extends StatelessWidget {
  final String compoundId;

  const CompoundDetailPage({super.key, required this.compoundId});

  @override
  Widget build(BuildContext context) {
    final repository = context.read<CompoundsRepository>();

    return FutureBuilder<CompoundItem?>(
      future: repository.getById(compoundId),
      builder: (context, snapshot) {
        final compound = snapshot.data;
        final title = compound?.name ??
            (snapshot.connectionState == ConnectionState.done
                ? 'Compuesto no encontrado'
                : 'Cargando…');

        return Scaffold(
          appBar: AppBar(title: Text(title)),
          body: snapshot.connectionState != ConnectionState.done
              ? const Center(child: CircularProgressIndicator())
              : compound == null
                  ? const Center(child: Text('Compuesto no encontrado'))
                  : _CompoundEducationalSheet(compound: compound),
        );
      },
    );
  }
}

class _CompoundEducationalSheet extends StatelessWidget {
  final CompoundItem compound;

  const _CompoundEducationalSheet({required this.compound});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _CompoundHeader(compound: compound),
        const SizedBox(height: 12),
        _CompositionCard(entries: compound.composition),
        const SizedBox(height: 12),
        _MolarMassCard(molarMass: compound.molarMass),
        const SizedBox(height: 12),
        _ContentCard(
          title: 'Descripción',
          icon: Icons.menu_book_outlined,
          child: Text(_available(compound.summary)),
        ),
        _PropertiesCard(properties: compound.properties),
        _ListCard(
          title: 'Usos',
          icon: Icons.handyman_outlined,
          items: compound.uses,
        ),
        _ListCard(
          title: 'En la vida cotidiana',
          icon: Icons.home_outlined,
          items: compound.everydayExamples,
        ),
        _FunFactCard(funFact: compound.funFact),
        _SafetyCard(safety: compound.safety),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _CompoundHeader extends StatelessWidget {
  final CompoundItem compound;

  const _CompoundHeader({required this.compound});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final commonName = compound.commonName?.trim();
    final showCommonName = commonName != null &&
        commonName.isNotEmpty &&
        commonName.toLowerCase() != compound.name.trim().toLowerCase();

    return Card(
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChemicalFormulaText(
              compound.formula,
              style: theme.textTheme.displaySmall?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              compound.name,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            if (showCommonName) ...[
              const SizedBox(height: 2),
              Text(
                'También conocido como $commonName',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onPrimaryContainer.withAlpha(190),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _InfoChip(
                    icon: Icons.category_outlined, label: compound.family),
                _InfoChip(
                    icon: Icons.thermostat_outlined, label: compound.state),
                _InfoChip(
                  icon: Icons.school_outlined,
                  label: _difficultyLabel(compound.difficulty),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(_available(label)),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _CompositionCard extends StatelessWidget {
  final List<CompositionEntry> entries;

  const _CompositionCard({required this.entries});

  @override
  Widget build(BuildContext context) {
    return _ContentCard(
      title: 'Composición',
      icon: Icons.hub_outlined,
      child: entries.isEmpty
          ? const Text('No disponible')
          : FutureBuilder<List<ElementItem>>(
              future: context.read<ElementsRepository>().getAll(),
              builder: (context, snapshot) {
                final elementIds = {
                  for (final element in snapshot.data ?? const <ElementItem>[])
                    element.symbol: element.id,
                };
                return Column(
                  children: [
                    for (var index = 0; index < entries.length; index++) ...[
                      _CompositionTile(
                        entry: entries[index],
                        elementId: elementIds[entries[index].symbol],
                      ),
                      if (index != entries.length - 1) const Divider(height: 1),
                    ],
                  ],
                );
              },
            ),
    );
  }
}

class _CompositionTile extends StatelessWidget {
  final CompositionEntry entry;
  final String? elementId;

  const _CompositionTile({required this.entry, required this.elementId});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: 48,
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
        child: Text(
          entry.symbol,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      title: Text(entry.element),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '× ${entry.count}',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          if (elementId != null) const Icon(Icons.chevron_right),
        ],
      ),
      onTap:
          elementId == null ? null : () => context.push('/element/$elementId'),
    );
  }
}

class _MolarMassCard extends StatelessWidget {
  final MolarMass molarMass;

  const _MolarMassCard({required this.molarMass});

  @override
  Widget build(BuildContext context) {
    return _ContentCard(
      title: 'Masa molar',
      icon: Icons.scale_outlined,
      child: Text(
        molarMass.formatted,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _PropertiesCard extends StatelessWidget {
  final CompoundProperties properties;

  const _PropertiesCard({required this.properties});

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('Color', properties.color),
      ('Olor', properties.odor),
      ('Solubilidad', properties.solubility),
    ];
    return _ContentCard(
      title: 'Propiedades',
      icon: Icons.fact_check_outlined,
      child: Column(
        children: [
          for (var index = 0; index < rows.length; index++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    rows[index].$1,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _available(rows[index].$2),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
            if (index != rows.length - 1) const Divider(height: 20),
          ],
        ],
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<String> items;

  const _ListCard({
    required this.title,
    required this.icon,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return _ContentCard(
      title: title,
      icon: icon,
      child: items.isEmpty
          ? const Text('No disponible')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final item in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 7),
                          child: Icon(Icons.circle, size: 6),
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(item)),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

class _FunFactCard extends StatelessWidget {
  final String funFact;

  const _FunFactCard({required this.funFact});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.lightbulb_outline, color: colors.onTertiaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dato curioso',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(_available(funFact)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SafetyCard extends StatelessWidget {
  final SafetyInfo safety;

  const _SafetyCard({required this.safety});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final presentation = switch (safety.level.toLowerCase()) {
      'high' => (
          Icons.warning_amber_rounded,
          'Peligro',
          colors.errorContainer,
          colors.onErrorContainer
        ),
      'medium' => (
          Icons.info_outline,
          'Precaución',
          colors.tertiaryContainer,
          colors.onTertiaryContainer
        ),
      _ => (
          Icons.verified_user_outlined,
          'Riesgo bajo',
          colors.secondaryContainer,
          colors.onSecondaryContainer
        ),
    };

    return Card(
      color: presentation.$3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(presentation.$1, color: presentation.$4),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Seguridad · ${presentation.$2}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: presentation.$4,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _available(safety.description),
                    style: TextStyle(color: presentation.$4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContentCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _ContentCard({
    required this.title,
    required this.icon,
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
                Icon(icon, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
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

String _available(String value) =>
    value.trim().isEmpty ? 'No disponible' : value.trim();

String _difficultyLabel(String difficulty) {
  return switch (difficulty.trim().toLowerCase()) {
    'basic' => 'Básico',
    'intermediate' => 'Intermedio',
    'advanced' => 'Avanzado',
    _ => _available(difficulty),
  };
}
