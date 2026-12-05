import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:garbanzo_ai/features/chat/widgets/visual_answers/visual_table.dart';
import 'package:garbanzo_ai/l10n/gen/app_localizations.dart';

class VisualChart extends StatefulWidget {
  const VisualChart({super.key, required this.data});
  final Map<String, dynamic> data;

  @override
  State<VisualChart> createState() => _VisualChartState();
}

class _VisualChartState extends State<VisualChart> {
  final _hidden = <int>{};
  int _touchedPieIndex = -1;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _build(context, constraints.maxWidth),
  );

  List<Color> _palette(ColorScheme scheme, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return [
      scheme.primary,
      scheme.tertiary,
      scheme.secondary,
      dark ? const Color(0xFFFFB74D) : const Color(0xFFE67E22),
      dark ? const Color(0xFF4DB6AC) : const Color(0xFF00897B),
      dark ? const Color(0xFFF06292) : const Color(0xFFD81B60),
    ];
  }

  String _formatAxisNumber(double value) {
    if (!value.isFinite) return '';
    if (value.abs() >= 1000) {
      return NumberFormat.compact().format(value);
    }
    if (value == value.roundToDouble()) return '${value.round()}';
    return value.toStringAsFixed(1);
  }

  String _formatTooltipNumber(num value) {
    if (value is int || value == value.roundToDouble()) {
      return NumberFormat.decimalPattern().format(value.round());
    }
    return NumberFormat('#,##0.##').format(value);
  }

  Widget _build(BuildContext context, double width) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final labels = (widget.data['labels'] as List).cast<String>();
    final series = (widget.data['series'] as List).cast<Map>();
    final colors = _palette(scheme, theme.brightness);
    final visible = series.indexed
        .where((s) => !_hidden.contains(s.$1))
        .toList();
    final title = widget.data['title'] as String?;
    final pie = widget.data['kind'] == 'pie';
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    final plotWidth = pie
        ? width
        : (labels.length * 56.0 * scale).clamp(width, double.infinity);

    final gridData = FlGridData(
      show: true,
      drawVerticalLine: false,
      getDrawingHorizontalLine: (_) => FlLine(
        color: scheme.outlineVariant.withValues(alpha: 0.45),
        strokeWidth: 1,
      ),
    );
    final borderData = FlBorderData(
      show: true,
      border: Border(
        bottom: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.7)),
      ),
    );
    final titles = FlTitlesData(
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: (44 * scale.clamp(1.0, 1.35)).toDouble(),
          getTitlesWidget: (value, meta) {
            if (value == meta.max && meta.max != meta.min) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Text(
                _formatAxisNumber(value),
                maxLines: 1,
                textAlign: TextAlign.right,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            );
          },
        ),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 42,
          interval: 1,
          getTitlesWidget: (value, meta) {
            final index = value.toInt();
            if (index < 0 ||
                index >= labels.length ||
                value != index.toDouble()) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SizedBox(
                width: 64,
                child: Text(
                  labels[index],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );

    Widget chart;
    if (visible.isEmpty ||
        (pie && (series.first['values'] as List).every((v) => v == 0))) {
      chart = Center(
        child: Text(AppLocalizations.of(context)!.visualNoChartData),
      );
    } else if (widget.data['kind'] == 'line') {
      chart = LineChart(
        LineChartData(
          gridData: gridData,
          borderData: borderData,
          titlesData: titles,
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => scheme.inverseSurface,
              getTooltipItems: (spots) => [
                for (final spot in spots)
                  LineTooltipItem(
                    '${visible[spot.barIndex].$2['label']}\n'
                    '${labels[spot.x.toInt()]}: ${_formatTooltipNumber(spot.y)}',
                    theme.textTheme.labelSmall!.copyWith(
                      color: scheme.onInverseSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          lineBarsData: [
            for (final (index, entry) in visible)
              LineChartBarData(
                color: colors[index % colors.length],
                barWidth: 2.5,
                spots: [
                  for (final (x, value) in (entry['values'] as List).indexed)
                    FlSpot(x.toDouble(), (value as num).toDouble()),
                ],
                isCurved: false,
                dotData: FlDotData(show: labels.length <= 20),
                belowBarData: BarAreaData(
                  show: visible.length == 1,
                  color: colors[index % colors.length].withValues(alpha: 0.10),
                ),
              ),
          ],
        ),
      );
    } else if (widget.data['kind'] == 'bar') {
      chart = BarChart(
        BarChartData(
          gridData: gridData,
          borderData: borderData,
          titlesData: titles,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => scheme.inverseSurface,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final seriesLabel = visible[rodIndex].$2['label'];
                return BarTooltipItem(
                  '$seriesLabel\n'
                  '${labels[groupIndex]}: ${_formatTooltipNumber(rod.toY)}',
                  theme.textTheme.labelSmall!.copyWith(
                    color: scheme.onInverseSurface,
                    fontWeight: FontWeight.w600,
                  ),
                );
              },
            ),
          ),
          barGroups: [
            for (var x = 0; x < labels.length; x++)
              BarChartGroupData(
                x: x,
                barRods: [
                  for (final (index, entry) in visible)
                    BarChartRodData(
                      toY: ((entry['values'] as List)[x] as num).toDouble(),
                      color: colors[index % colors.length],
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(4),
                      ),
                      width: (180 / labels.length / visible.length)
                          .clamp(4, 18)
                          .toDouble(),
                    ),
                ],
              ),
          ],
        ),
      );
    } else {
      final rawValues = (series.first['values'] as List).cast<num>();
      final total = rawValues.fold<double>(0, (sum, v) => sum + v.toDouble());
      final baseRadius = (width * .22).clamp(24.0, 76.0);
      chart = PieChart(
        PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: (width * .1).clamp(12, 32),
          pieTouchData: PieTouchData(
            touchCallback: (event, response) {
              final next =
                  (!event.isInterestedForInteractions ||
                      response?.touchedSection == null)
                  ? -1
                  : response!.touchedSection!.touchedSectionIndex;
              if (next != _touchedPieIndex) {
                setState(() => _touchedPieIndex = next);
              }
            },
          ),
          sections: [
            for (final (index, value) in rawValues.indexed)
              PieChartSectionData(
                value: value.toDouble(),
                title: total > 0 && (value / total) >= 0.08
                    ? '${((value / total) * 100).round()}%'
                    : '',
                color: colors[index % colors.length],
                radius: index == _touchedPieIndex ? baseRadius + 6 : baseRadius,
                titleStyle: TextStyle(
                  color: scheme.onPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      );
    }

    final pieValues = pie
        ? (series.first['values'] as List).cast<num>()
        : const <num>[];
    final pieTotal = pie
        ? pieValues.fold<double>(0, (sum, v) => sum + v.toDouble())
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(
          title ?? series.first['label'] as String,
          style: theme.textTheme.titleMedium,
        ),
        if (series.length > 1)
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final (index, entry) in series.indexed)
                FilterChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(entry['label'] as String),
                  avatar: Icon(
                    Icons.circle,
                    color: colors[index % colors.length],
                    size: 12,
                  ),
                  selected: !_hidden.contains(index),
                  onSelected: (selected) => setState(() {
                    if (selected) {
                      _hidden.remove(index);
                    } else {
                      _hidden.add(index);
                    }
                  }),
                ),
            ],
          ),
        if (pie)
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              for (final (index, label) in labels.indexed)
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: width),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Icon(
                          Icons.circle,
                          size: 12,
                          color: colors[index % colors.length],
                        ),
                      ),
                      Flexible(
                        child: Text(
                          '$label: ${(series.first['values'] as List)[index]}',
                        ),
                      ),
                      if (pieTotal > 0)
                        Text(
                          '(${((pieValues[index] / pieTotal) * 100).round()}%)',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        Semantics(
          label: [
            ?title,
            for (final entry in series) '${entry['label']}: ${entry['values']}',
          ].join('. '),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: plotWidth,
              height: pie
                  ? (width * .7).clamp(200, 300)
                  : 260 + 24 * (scale - 1),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 12, 12, 8),
                child: chart,
              ),
            ),
          ),
        ),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(AppLocalizations.of(context)!.visualShowData),
          children: [
            VisualTable(
              compactChrome: true,
              data: {
                'columns': ['', for (final s in series) s['label']],
                'rows': [
                  for (var i = 0; i < labels.length; i++)
                    [
                      labels[i],
                      for (final s in series) (s['values'] as List)[i],
                    ],
                ],
              },
            ),
          ],
        ),
      ],
    );
  }
}
