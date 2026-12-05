import 'package:flutter/material.dart';
import 'package:genui/genui.dart';

import 'package:garbanzo_ai/features/chat/widgets/markdown_widget.dart';
import 'package:garbanzo_ai/features/chat/widgets/visual_answers/visual_chart.dart';
import 'package:garbanzo_ai/features/chat/widgets/visual_answers/visual_details.dart';
import 'package:garbanzo_ai/features/chat/widgets/visual_answers/visual_form.dart';
import 'package:garbanzo_ai/features/chat/widgets/visual_answers/visual_layout.dart';
import 'package:garbanzo_ai/features/chat/widgets/visual_answers/visual_table.dart';
import 'package:garbanzo_ai/l10n/gen/app_localizations.dart';

export 'package:garbanzo_ai/features/chat/widgets/visual_answers/visual_chart.dart';
export 'package:garbanzo_ai/features/chat/widgets/visual_answers/visual_form.dart';
export 'package:garbanzo_ai/features/chat/widgets/visual_answers/visual_table.dart';

typedef VisualSubmit =
    Future<void> Function(String action, Map<String, dynamic> values);

/// Catalog builders are intentionally small native widgets, with no model code
/// execution, dynamic routes, or second chat state-management system.
Widget buildVisualComponent(
  CatalogItemContext item, {
  required VisualSubmit onSubmit,
  required bool canSubmit,
  required Map<String, Map<String, dynamic>> statuses,
  required Set<String> inFlight,
  Set<String> retiredActions = const {},
}) {
  final data = Map<String, dynamic>.from(item.data as Map);
  final context = item.buildContext;
  final theme = Theme.of(context);
  final children = (data['children'] as List? ?? [])
      .cast<String>()
      .map((id) => item.buildChild(id))
      .toList();
  switch (item.type) {
    case 'Column':
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: children,
      );
    case 'Row':
      return VisualGrid(children: children);
    case 'Card':
      return VisualPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            if (data['title'] case final String title)
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ...children,
          ],
        ),
      );
    case 'Text':
      return MarkdownWidget(
        content: data['text'] as String,
        colorScheme: theme.colorScheme,
        textTheme: theme.textTheme.copyWith(
          bodyMedium: switch (data['style']) {
            'heading' => theme.textTheme.titleLarge,
            'caption' => theme.textTheme.bodySmall,
            _ => theme.textTheme.bodyMedium,
          },
        ),
      );
    case 'Callout':
      return VisualCallout(data: data);
    case 'KeyValue':
      return VisualKeyValue(items: (data['items'] as List).cast<Map>());
    case 'Comparison':
      return VisualComparison(items: (data['items'] as List).cast<Map>());
    case 'Progress':
      return VisualProgress(data: data);
    case 'Accordion':
      return VisualAccordion(items: (data['items'] as List).cast<Map>());
    case 'Metric':
      return VisualMetric(data: data);
    case 'Table':
      return VisualTable(data: data);
    case 'Chart':
      return VisualChart(data: data);
    case 'Timeline':
      return VisualTimeline(items: (data['items'] as List).cast<Map>());
    case 'Checklist':
      return VisualChecklist(
        storageId: '${data['id'] ?? 'checklist'}',
        items: (data['items'] as List).cast<Map>(),
      );
    case 'Form':
    case 'Choices':
      final action = data['action'] as String;
      if (item.type == 'Choices' && retiredActions.contains(action)) {
        return const SizedBox.shrink();
      }
      return VisualForm(
        data: data,
        status: statuses[action],
        enabled: canSubmit && !inFlight.contains(action),
        busy: inFlight.contains(action),
        onSubmit: (values) => onSubmit(action, values),
      );
    default:
      throw FormatException('Unsupported visual component: ${item.type}');
  }
}

class VisualMetric extends StatelessWidget {
  const VisualMetric({super.key, required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final trend = data['trend'] as String?;
    final direction = data['trendDirection'] as String?;
    final (trendIcon, trendColor) = switch (direction) {
      'up' => (
        Icons.trending_up_rounded,
        dark ? const Color(0xFF66BB6A) : const Color(0xFF2E7D32),
      ),
      'down' => (Icons.trending_down_rounded, scheme.error),
      _ => (Icons.trending_flat_rounded, scheme.onSurfaceVariant),
    };
    return Semantics(
      label: '${data['label']}: ${data['value']}',
      child: VisualPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Text(
                    data['label'] as String,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (trend != null && trend.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: trendColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 3,
                      children: [
                        if (direction != null)
                          Icon(trendIcon, size: 13, color: trendColor),
                        Text(
                          trend,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: trendColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            Text(
              data['value'] as String,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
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
      ),
    );
  }
}

class VisualTimeline extends StatelessWidget {
  const VisualTimeline({super.key, required this.items});
  final List<Map> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, entry) in items.indexed)
          Stack(
            children: [
              if (index < items.length - 1)
                Positioned(
                  left: 12,
                  top: 30,
                  bottom: 4,
                  width: 2,
                  child: ColoredBox(
                    color: scheme.outlineVariant.withValues(alpha: 0.7),
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${index + 1}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: 2,
                        bottom: index < items.length - 1 ? 16 : 2,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          if (entry['when'] case final String whenLabel)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                whenLabel,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          Text(
                            entry['title'] as String,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (entry['detail'] case final String detail)
                            Text(
                              detail,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
      ],
    );
  }
}

class VisualChecklist extends StatefulWidget {
  const VisualChecklist({
    super.key,
    required this.storageId,
    required this.items,
  });

  final String storageId;
  final List<Map> items;

  @override
  State<VisualChecklist> createState() => _VisualChecklistState();
}

class _VisualChecklistState extends State<VisualChecklist> {
  late List<bool> _checked;

  String get _bucketKey => 'visual_checklist_${widget.storageId}';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final saved = PageStorage.maybeOf(
      context,
    )?.readState(context, identifier: _bucketKey);
    if (saved is List<bool> && saved.length == widget.items.length) {
      _checked = List<bool>.from(saved);
    } else {
      _checked = [for (final i in widget.items) i['checked'] == true];
    }
  }

  void _toggle(int index, bool value) {
    setState(() => _checked[index] = value);
    PageStorage.maybeOf(
      context,
    )?.writeState(context, List<bool>.from(_checked), identifier: _bucketKey);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final doneCount = _checked.where((v) => v).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.items.length >= 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              spacing: 10,
              children: [
                Text(
                  l10n.visualChecklistProgress(doneCount, widget.items.length),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Expanded(
                  child: LinearProgressIndicator(
                    value: doneCount / widget.items.length,
                    minHeight: 5,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ),
          ),
        for (final (index, item) in widget.items.indexed)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              item['label'] as String,
              style: _checked[index]
                  ? theme.textTheme.bodyMedium?.copyWith(
                      decoration: TextDecoration.lineThrough,
                      color: scheme.onSurfaceVariant,
                    )
                  : theme.textTheme.bodyMedium,
            ),
            value: _checked[index],
            onChanged: (value) => _toggle(index, value!),
          ),
      ],
    );
  }
}
