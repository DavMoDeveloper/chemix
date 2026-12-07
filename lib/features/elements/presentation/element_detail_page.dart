import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../data/elements_repository.dart';

class ElementDetailPage extends StatelessWidget {
  final String elementId;

  const ElementDetailPage({super.key, required this.elementId});

  @override
  Widget build(BuildContext context) {
    final repository = context.read<ElementsRepository>();

    return FutureBuilder<ElementItem?>(
      future: repository.getById(elementId),
      builder: (context, snapshot) {
        final element = snapshot.data;
        final title = element?.name ??
            (snapshot.connectionState == ConnectionState.done
                ? 'Elemento no encontrado'
                : 'Cargando…');

        return Scaffold(
          appBar: AppBar(title: Text(title)),
          body: snapshot.connectionState != ConnectionState.done
              ? const Center(child: CircularProgressIndicator())
              : element == null
                  ? const Center(child: Text('Elemento no encontrado'))
                  : _ElementEducationalSheet(element: element),
        );
      },
    );
  }
}

class _ElementEducationalSheet extends StatelessWidget {
  final ElementItem element;

  const _ElementEducationalSheet({required this.element});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _ElementHeader(element: element),
        const SizedBox(height: 12),
        _FactsCard(element: element),
        const SizedBox(height: 12),
        _ContentCard(
          title: 'Descripción',
          icon: Icons.menu_book_outlined,
          body: element.summary,
        ),
        _ContentCard(
          title: '¿Dónde se encuentra?',
          icon: Icons.public_outlined,
          body: element.occurrence,
          emptyText: _missingValue(element, 'occurrence'),
        ),
        _ContentCard(
          title: 'Usos',
          icon: Icons.handyman_outlined,
          body: element.uses.map((use) => '• $use').join('\n'),
        ),
        _ContentCard(
          title: 'Dato curioso',
          icon: Icons.lightbulb_outline,
          body: element.funFact,
        ),
        const SizedBox(height: 4),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: () => context.go(
            '/quiz?mode=elementsBasics&elementId='
            '${Uri.encodeQueryComponent(element.id)}',
          ),
          icon: const Icon(Icons.quiz_outlined),
          label: const Text('Practicar este elemento'),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _ElementHeader extends StatelessWidget {
  final ElementItem element;

  const _ElementHeader({required this.element});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      color: colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colorScheme.primary),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${element.atomicNumber}',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  Text(
                    element.symbol,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colorScheme.primary,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    element.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(element.category),
                  if (element.atomicMass.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text('Masa atómica relativa: ${element.atomicMass}'),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FactsCard extends StatelessWidget {
  final ElementItem element;

  const _FactsCard({required this.element});

  @override
  Widget build(BuildContext context) {
    final facts = [
      ('Número atómico', '${element.atomicNumber}'),
      (
        'Masa atómica relativa',
        _value(element, 'atomicMass', element.atomicMass)
      ),
      ('Categoría', _value(element, 'category', element.category)),
      (
        'Estado (20 °C, 1 atm)',
        _value(element, 'state', element.physicalState)
      ),
      (
        'Configuración electrónica',
        _value(element, 'electronConfiguration', element.electronConfiguration)
      ),
      (
        'Grupo',
        element.group?.toString() ??
            (element.category == 'Lantánido' || element.category == 'Actínido'
                ? 'No aplica'
                : _missingValue(element, 'group'))
      ),
      (
        'Período',
        element.period?.toString() ?? _missingValue(element, 'period')
      ),
      (
        'Electronegatividad (Pauling)',
        element.electronegativity?.toString() ??
            _missingValue(element, 'electronegativity'),
      ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Propiedades',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            for (final fact in facts) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      fact.$1,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: fact.$1 == 'Configuración electrónica' &&
                            element.electronConfiguration.trim().isNotEmpty
                        ? _ElectronConfigurationText(
                            element.electronConfiguration,
                          )
                        : Text(fact.$2, textAlign: TextAlign.end),
                  ),
                ],
              ),
              if (fact != facts.last) const Divider(height: 20),
            ],
          ],
        ),
      ),
    );
  }

  static String _value(ElementItem element, String key, String value) {
    return value.trim().isEmpty ? _missingValue(element, key) : value;
  }
}

class _ElectronConfigurationText extends StatelessWidget {
  final String configuration;

  const _ElectronConfigurationText(this.configuration);

  @override
  Widget build(BuildContext context) {
    const superscriptDigits = '⁰¹²³⁴⁵⁶⁷⁸⁹';
    final style = DefaultTextStyle.of(context).style;
    final baseSize = style.fontSize ?? 14;
    final spans = <InlineSpan>[];
    var start = 0;

    for (final match in RegExp(r'[⁰¹²³⁴⁵⁶⁷⁸⁹]+').allMatches(configuration)) {
      if (match.start > start) {
        spans.add(TextSpan(text: configuration.substring(start, match.start)));
      }
      final digits = match.group(0)!.split('').map((digit) {
        return superscriptDigits.indexOf(digit).toString();
      }).join();
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: Transform.translate(
          offset: Offset(0, -baseSize * 0.28),
          child: Text(digits, style: style.copyWith(fontSize: baseSize * 0.7)),
        ),
      ));
      start = match.end;
    }
    if (start < configuration.length) {
      spans.add(TextSpan(text: configuration.substring(start)));
    }

    return Text.rich(
      TextSpan(children: spans),
      key: const Key('electron-configuration'),
      textAlign: TextAlign.end,
      semanticsLabel: configuration,
    );
  }
}

String _missingValue(ElementItem element, String key) {
  switch (element.propertyStatus[key]) {
    case 'notApplicable':
      return key == 'atomicMass' ? 'Sin peso atómico estándar' : 'No aplica';
    case 'unknown':
      return 'Desconocido';
    default:
      return 'Pendiente de verificar';
  }
}

class _ContentCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String body;
  final String emptyText;

  const _ContentCard({
    required this.title,
    required this.icon,
    required this.body,
    this.emptyText = 'Pendiente de verificar',
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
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
                )),
              ],
            ),
            const SizedBox(height: 8),
            Text(body.trim().isEmpty ? emptyText : body),
          ],
        ),
      ),
    );
  }
}
