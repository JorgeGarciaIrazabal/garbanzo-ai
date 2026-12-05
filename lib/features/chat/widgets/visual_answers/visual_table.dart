import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:garbanzo_ai/core/widgets/animated_dialog.dart';
import 'package:garbanzo_ai/features/chat/widgets/visual_answers/visual_details.dart';
import 'package:garbanzo_ai/features/chat/widgets/visual_answers/visual_layout.dart';
import 'package:garbanzo_ai/l10n/gen/app_localizations.dart';

class VisualTable extends StatefulWidget {
  const VisualTable({
    super.key,
    required this.data,
    this.compactChrome = false,
    this.inDialog = false,
  });

  final Map<String, dynamic> data;
  final bool compactChrome;
  final bool inDialog;

  @override
  State<VisualTable> createState() => _VisualTableState();
}

class _VisualTableState extends State<VisualTable> {
  final _filterController = TextEditingController();
  String _filter = '';
  int? _sortColumn;
  bool _ascending = true;
  int _limit = 10;

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  bool _isNumericColumn(List<List<Object?>> rows, int col) {
    var seenNumber = false;
    for (final row in rows) {
      if (col >= row.length) continue;
      final cell = row[col];
      if (cell == null || cell == '') continue;
      if (cell is num) {
        seenNumber = true;
      } else {
        return false;
      }
    }
    return seenNumber;
  }

  String _toCsv(List<String> columns, List<List<Object?>> rows) {
    String escape(Object? v) {
      final raw = '${v ?? ''}';
      if (raw.contains(',') || raw.contains('"') || raw.contains('\n')) {
        return '"${raw.replaceAll('"', '""')}"';
      }
      return raw;
    }

    final lines = <String>[
      columns.map(escape).join(','),
      for (final row in rows) row.map(escape).join(','),
    ];
    return lines.join('\n');
  }

  Future<void> _copyCsv(
    List<String> columns,
    List<List<Object?>> rows,
    AppLocalizations l10n,
  ) async {
    await Clipboard.setData(ClipboardData(text: _toCsv(columns, rows)));
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(l10n.visualCsvCopied),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _openExpanded(AppLocalizations l10n) async {
    await showAnimatedDialog<void>(
      context: context,
      builder: (ctx) {
        final size = MediaQuery.sizeOf(ctx);
        return Dialog(
          insetPadding: const EdgeInsets.all(24),
          child: SizedBox(
            width: (size.width - 48).clamp(320.0, 1100.0),
            height: (size.height - 80).clamp(280.0, 760.0),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.visualExpandTable,
                          style: Theme.of(ctx).textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.close,
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: SingleChildScrollView(
                      child: VisualTable(data: widget.data, inDialog: true),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final columns = (widget.data['columns'] as List).cast<String>();
    final allRows = (widget.data['rows'] as List)
        .map((r) => List<Object?>.from(r as List))
        .toList();
    final rows = allRows
        .where(
          (r) => r.any((v) => '${v ?? ''}'.toLowerCase().contains(_filter)),
        )
        .toList();
    if (_sortColumn case final int index) {
      rows.sort((a, b) {
        final left = a[index], right = b[index];
        final comparison = left is num && right is num
            ? left.compareTo(right)
            : '${left ?? ''}'.compareTo('${right ?? ''}');
        return _ascending ? comparison : -comparison;
      });
    }
    final effectiveLimit = widget.inDialog ? 50 : _limit;
    final visible = rows.take(effectiveLimit).toList();
    final showSearchInput = !widget.compactChrome || allRows.length > 6;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < MediaQuery.textScalerOf(context).scale(600);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            if (showSearchInput || allRows.isNotEmpty)
              Row(
                spacing: 8,
                children: [
                  if (showSearchInput)
                    Expanded(
                      child: TextField(
                        controller: _filterController,
                        style: theme.textTheme.bodyMedium,
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: l10n.visualFilter,
                          prefixIcon: const Icon(Icons.search, size: 18),
                          prefixIconConstraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 34,
                          ),
                          suffixIcon: _filter.isEmpty
                              ? null
                              : IconButton(
                                  visualDensity: VisualDensity.compact,
                                  iconSize: 16,
                                  icon: const Icon(Icons.close),
                                  onPressed: () {
                                    _filterController.clear();
                                    setState(() {
                                      _filter = '';
                                      _limit = 10;
                                    });
                                  },
                                ),
                          filled: true,
                          fillColor: scheme.surfaceContainerHighest.withValues(
                            alpha: 0.45,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: scheme.outlineVariant.withValues(
                                alpha: 0.6,
                              ),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: scheme.outlineVariant.withValues(
                                alpha: 0.6,
                              ),
                            ),
                          ),
                        ),
                        onChanged: (value) => setState(() {
                          _filter = value.toLowerCase();
                          _limit = 10;
                        }),
                      ),
                    )
                  else
                    const Spacer(),
                  if (rows.length > visible.length)
                    Text(
                      l10n.visualShowingRows(visible.length, rows.length),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  if (rows.isNotEmpty)
                    IconButton(
                      key: const ValueKey('visual_table_copy_csv'),
                      visualDensity: VisualDensity.compact,
                      tooltip: l10n.visualCopyCsv,
                      icon: const Icon(Icons.copy_all_outlined, size: 18),
                      onPressed: () => _copyCsv(columns, rows, l10n),
                    ),
                  if (!compact && !widget.inDialog && !widget.compactChrome)
                    IconButton(
                      key: const ValueKey('visual_table_expand'),
                      visualDensity: VisualDensity.compact,
                      tooltip: l10n.visualExpandTable,
                      icon: const Icon(Icons.open_in_full_rounded, size: 17),
                      onPressed: () => _openExpanded(l10n),
                    ),
                ],
              ),
            if (compact && rows.isNotEmpty)
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: _sortColumn,
                      isExpanded: true,
                      decoration: InputDecoration(
                        isDense: true,
                        labelText: l10n.visualSortBy,
                      ),
                      items: [
                        for (final (index, label) in columns.indexed)
                          DropdownMenuItem(value: index, child: Text(label)),
                      ],
                      onChanged: (index) => setState(() => _sortColumn = index),
                    ),
                  ),
                  IconButton(
                    tooltip: _ascending
                        ? l10n.visualDescending
                        : l10n.visualAscending,
                    onPressed: _sortColumn == null
                        ? null
                        : () => setState(() => _ascending = !_ascending),
                    icon: Icon(
                      _ascending ? Icons.arrow_upward : Icons.arrow_downward,
                    ),
                  ),
                ],
              ),
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.visualNoRows),
              )
            else if (compact)
              for (final row in visible)
                VisualPanel(
                  child: VisualKeyValue(
                    items: [
                      for (var i = 0; i < columns.length; i++)
                        {'label': columns[i], 'value': '${row[i] ?? ''}'},
                    ],
                  ),
                )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  sortColumnIndex: _sortColumn,
                  sortAscending: _ascending,
                  headingRowColor: WidgetStatePropertyAll(
                    scheme.surfaceContainerHighest.withValues(alpha: 0.35),
                  ),
                  dataRowMaxHeight: double.infinity,
                  columns: [
                    for (final (index, label) in columns.indexed)
                      DataColumn(
                        numeric: _isNumericColumn(allRows, index),
                        label: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: widget.inDialog ? 340 : 240,
                          ),
                          child: Text(
                            label,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        onSort: (_, ascending) => setState(() {
                          _sortColumn = index;
                          _ascending = ascending;
                        }),
                      ),
                  ],
                  rows: [
                    for (final row in visible)
                      DataRow(
                        cells: [
                          for (final (colIdx, value) in row.indexed)
                            DataCell(
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: widget.inDialog ? 340 : 240,
                                ),
                                child: SelectableText(
                                  '${value ?? ''}',
                                  textAlign: _isNumericColumn(allRows, colIdx)
                                      ? TextAlign.right
                                      : TextAlign.left,
                                ),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            if (rows.length > effectiveLimit)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() => _limit += 10),
                  icon: const Icon(Icons.expand_more),
                  label: Text(l10n.visualMoreRows),
                ),
              ),
          ],
        );
      },
    );
  }
}
