import 'package:flutter/material.dart';

import 'package:garbanzo_ai/features/chat/widgets/visual_answers/visual_layout.dart';

class VisualKeyValue extends StatelessWidget {
  const VisualKeyValue({super.key, required this.items});
  final List<Map> items;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, item) in items.indexed) ...[
        if (index > 0)
          Divider(
            height: 20,
            color: Theme.of(
              context,
            ).colorScheme.outlineVariant.withValues(alpha: 0.55),
          ),
        LayoutBuilder(
          builder: (context, constraints) {
            final label = Text(
              item['label'] as String,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            );
            final value = SelectableText(item['value'] as String);
            if (constraints.maxWidth <
                MediaQuery.textScalerOf(context).scale(320)) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [label, value],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                Expanded(child: label),
                Expanded(flex: 2, child: value),
              ],
            );
          },
        ),
      ],
    ],
  );
}

class VisualComparison extends StatelessWidget {
  const VisualComparison({super.key, required this.items});
  final List<Map> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return VisualGrid(
      children: [
        for (final item in items)
          VisualPanel(
            highlighted: item['highlighted'] == true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                if (item['badge'] case final String badge)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: item['highlighted'] == true
                          ? scheme.primaryContainer
                          : scheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badge,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: item['highlighted'] == true
                            ? scheme.onPrimaryContainer
                            : scheme.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                Text(
                  item['title'] as String,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (item['subtitle'] case final String subtitle)
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                VisualKeyValue(items: (item['attributes'] as List).cast<Map>()),
              ],
            ),
          ),
      ],
    );
  }
}

class VisualCallout extends StatelessWidget {
  const VisualCallout({super.key, required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final (icon, accent) = switch (data['tone']) {
      'success' => (
        Icons.check_circle_outline,
        dark ? const Color(0xFF66BB6A) : const Color(0xFF2E7D32),
      ),
      'warning' => (
        Icons.warning_amber_rounded,
        dark ? const Color(0xFFFFB74D) : const Color(0xFFEF6C00),
      ),
      'error' => (Icons.error_outline, scheme.error),
      _ => (Icons.info_outline, scheme.primary),
    };
    final fill = Color.alphaBlend(
      accent.withValues(alpha: dark ? 0.12 : 0.08),
      scheme.surfaceContainerLow,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.32)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 4,
              child: ColoredBox(color: accent),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 16, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(icon, size: 20, color: accent),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        if (data['title'] case final String title)
                          Text(
                            title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        SelectableText(data['text'] as String),
                      ],
                    ),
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

class VisualProgress extends StatelessWidget {
  const VisualProgress({super.key, required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final value = (data['value'] as num).toDouble();
    return VisualPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  data['label'] as String,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              Text(
                '${value.round()}%',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          LinearProgressIndicator(
            value: value / 100,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
            semanticsLabel: data['label'] as String,
            semanticsValue: '${value.round()}%',
          ),
          if (data['detail'] case final String detail)
            Text(
              detail,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

class VisualAccordion extends StatelessWidget {
  const VisualAccordion({super.key, required this.items});
  final List<Map> items;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final item in items)
        ExpansionTile(
          title: Text(item['title'] as String),
          tilePadding: const EdgeInsets.symmetric(horizontal: 8),
          childrenPadding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [SelectableText(item['text'] as String)],
        ),
    ],
  );
}
