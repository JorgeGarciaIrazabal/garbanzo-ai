import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:garbanzo_ai/features/chat/widgets/visual_answers/visual_layout.dart';
import 'package:garbanzo_ai/l10n/gen/app_localizations.dart';

class VisualForm extends StatefulWidget {
  const VisualForm({
    super.key,
    required this.data,
    required this.status,
    required this.enabled,
    required this.busy,
    required this.onSubmit,
  });

  final Map<String, dynamic> data;
  final Map<String, dynamic>? status;
  final bool enabled;
  final bool busy;
  final Future<void> Function(Map<String, dynamic>) onSubmit;

  @override
  State<VisualForm> createState() => _VisualFormState();
}

class _VisualFormState extends State<VisualForm> {
  final _key = GlobalKey<FormState>();
  final _controllers = <String, TextEditingController>{};
  late final Map<String, dynamic> _values = {
    for (final f in widget.data['fields'] as List? ?? [])
      f['name'] as String: f['value'] ?? (f['type'] == 'checkbox' ? false : ''),
    ...?widget.status?['values'] as Map<String, dynamic>?,
  };

  @override
  void didUpdateWidget(VisualForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status != widget.status && widget.status?['values'] is Map) {
      final next = Map<String, dynamic>.from(widget.status!['values'] as Map);
      _values.addAll(next);
      for (final entry in next.entries) {
        final ctrl = _controllers[entry.key];
        final text = '${entry.value ?? ''}';
        if (ctrl != null && ctrl.text != text) {
          ctrl.text = text;
        }
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(String name) => _controllers.putIfAbsent(
    name,
    () => TextEditingController(text: '${_values[name] ?? ''}'),
  );

  bool get _editable => widget.enabled && widget.status == null;

  String? _resultText() {
    final result = widget.status?['result'];
    if (result is! Map) return null;
    final detail =
        result['error'] ??
        result['content'] ??
        (result['memory'] is Map ? result['memory']['content'] : null) ??
        (result['action_data'] is Map
            ? result['action_data']['title']
            : null) ??
        result['name'];
    if (detail is String) return detail;
    if (detail is List) {
      final text = detail.whereType<String>().join('\n');
      return text.isEmpty ? null : text;
    }
    return null;
  }

  String? _resultRoute() {
    final result = widget.status?['result'];
    if (result is! Map) return null;
    final route = result['route'];
    return route is String && route.startsWith('/') ? route : null;
  }

  Future<void> _pickDate(String name) async {
    if (!_editable) return;
    final current = DateTime.tryParse('${_values[name] ?? ''}');
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(1970),
      lastDate: DateTime(now.year + 25, 12, 31),
    );
    if (picked == null || !mounted) return;
    final formatted =
        '${picked.year.toString().padLeft(4, '0')}-'
        '${picked.month.toString().padLeft(2, '0')}-'
        '${picked.day.toString().padLeft(2, '0')}';
    setState(() {
      _values[name] = formatted;
      _controllerFor(name).text = formatted;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final status = widget.status?['status'];
    final submittedChoice = (widget.status?['values'] is Map)
        ? (widget.status!['values'] as Map)['choice']
        : null;
    final route = _resultRoute();

    return Form(
      key: _key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          if ((widget.data['fields'] as List? ?? []).isNotEmpty)
            VisualGrid(
              minWidth: 280,
              maxColumns: 2,
              children: [
                for (final raw in widget.data['fields'] as List)
                  _field(Map<String, dynamic>.from(raw as Map)),
              ],
            ),
          if (widget.data['options'] case final List options)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in options)
                  _buildChoiceButton(
                    option: option as Map,
                    selected:
                        status != null &&
                        submittedChoice == option['value'] &&
                        submittedChoice.runtimeType ==
                            option['value'].runtimeType,
                  ),
              ],
            )
          else
            FilledButton(
              onPressed: _editable
                  ? () {
                      if (_key.currentState!.validate()) {
                        widget.onSubmit(Map.of(_values));
                      }
                    }
                  : null,
              child: Text(widget.data['submitLabel'] as String),
            ),
          if (widget.busy) const LinearProgressIndicator(),
          if (status != null)
            Semantics(
              liveRegion: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Icon(
                    switch (status) {
                      'completed' => Icons.check_circle_outline,
                      'failed' => Icons.error_outline,
                      _ => Icons.schedule_outlined,
                    },
                    size: 16,
                    color: switch (status) {
                      'completed' => scheme.primary,
                      'failed' => scheme.error,
                      _ => scheme.onSurfaceVariant,
                    },
                  ),
                  Flexible(
                    child: Text(
                      switch (status) {
                        'completed' => l10n.visualActionCompleted,
                        'failed' =>
                          '${l10n.visualActionFailed}: ${_resultText() ?? ''}',
                        _ => l10n.visualActionPending,
                      },
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: switch (status) {
                          'completed' => scheme.primary,
                          'failed' => scheme.error,
                          _ => scheme.onSurfaceVariant,
                        },
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (status == 'completed' && route != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: OutlinedButton.icon(
                        key: const ValueKey('visual_form_open_route'),
                        onPressed: () => GoRouter.maybeOf(context)?.go(route),
                        style: OutlinedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        icon: const Icon(Icons.arrow_forward, size: 15),
                        label: Text(l10n.visualOpenResult),
                      ),
                    ),
                ],
              ),
            ),
          if (status == 'completed' && _resultText() != null)
            SelectableText(_resultText()!),
        ],
      ),
    );
  }

  Widget _buildChoiceButton({required Map option, required bool selected}) {
    final label = Text(option['label'] as String);
    if (selected) {
      return FilledButton.tonalIcon(
        onPressed: null,
        style: FilledButton.styleFrom(
          disabledBackgroundColor: Theme.of(
            context,
          ).colorScheme.secondaryContainer,
          disabledForegroundColor: Theme.of(
            context,
          ).colorScheme.onSecondaryContainer,
        ),
        icon: const Icon(Icons.check_rounded, size: 16),
        label: label,
      );
    }
    return OutlinedButton(
      onPressed: _editable
          ? () => widget.onSubmit({'choice': option['value']})
          : null,
      child: label,
    );
  }

  Widget _field(Map<String, dynamic> field) {
    final name = field['name'] as String;
    final label = field['label'] as String;
    final type = field['type'];
    final l10n = AppLocalizations.of(context)!;
    if (type == 'checkbox') {
      return FormField<bool>(
        validator: (_) => field['required'] == true && _values[name] != true
            ? l10n.visualRequired
            : null,
        builder: (state) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(label),
              value: _values[name] == true,
              onChanged: _editable
                  ? (value) => setState(() => _values[name] = value)
                  : null,
            ),
            if (state.errorText != null)
              Text(
                state.errorText!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      );
    }
    if (type == 'select') {
      final value = _values[name];
      final options = (field['options'] as List).cast<String>();
      if (options.isEmpty ||
          options.toSet().length != options.length ||
          (value != null &&
              value != '' &&
              (value is! String || !options.contains(value)))) {
        return Text(l10n.visualAnswerError);
      }
      return DropdownButtonFormField<String>(
        key: ValueKey('$name-${widget.status?['submission_id']}'),
        initialValue: value == '' || value == null ? null : value as String,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final option in options)
            DropdownMenuItem(value: option, child: Text(option)),
        ],
        onChanged: _editable
            ? (value) => setState(() => _values[name] = value)
            : null,
        validator: (value) => field['required'] == true && value == null
            ? l10n.visualRequired
            : null,
      );
    }
    final isDate = type == 'date';
    final isTextarea = type == 'textarea';
    return TextFormField(
      key: ValueKey('$name-${widget.status?['submission_id']}'),
      controller: _controllerFor(name),
      enabled: _editable,
      maxLength: 2000,
      minLines: isTextarea ? 3 : 1,
      maxLines: isTextarea ? 6 : 1,
      decoration: InputDecoration(
        labelText: label,
        hintText: isDate ? 'YYYY-MM-DD' : null,
        counterText: '',
        suffixIcon: isDate
            ? IconButton(
                key: ValueKey('visual_date_picker_$name'),
                tooltip: l10n.visualPickDate,
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                onPressed: _editable ? () => _pickDate(name) : null,
              )
            : null,
      ),
      keyboardType: type == 'number'
          ? const TextInputType.numberWithOptions(decimal: true, signed: true)
          : isDate
          ? TextInputType.datetime
          : isTextarea
          ? TextInputType.multiline
          : TextInputType.text,
      onChanged: (value) => _values[name] = type == 'number' && value.isNotEmpty
          ? num.tryParse(value) ?? value
          : value,
      validator: (value) {
        if (field['required'] == true &&
            (value == null || value.trim().isEmpty)) {
          return l10n.visualRequired;
        }
        if (value != null && value.isNotEmpty) {
          if (type == 'number' && (num.tryParse(value)?.isFinite != true)) {
            return l10n.visualInvalidNumber;
          }
          if (isDate && !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
            return l10n.visualInvalidDate;
          }
        }
        return null;
      },
    );
  }
}
