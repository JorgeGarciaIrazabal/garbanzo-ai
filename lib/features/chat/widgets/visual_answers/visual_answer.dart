import 'dart:async';
import 'dart:convert';

import 'package:a2ui_core/a2ui_core.dart' as a2ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:genui/genui.dart' as genui;
import 'package:json_schema_builder/json_schema_builder.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import 'package:garbanzo_ai/features/chat/models/chat_message.dart';
import 'package:garbanzo_ai/features/chat/providers/chat_provider.dart';
import 'package:garbanzo_ai/features/chat/services/visual_ui_service.dart';
import 'package:garbanzo_ai/features/chat/widgets/message/message_content.dart';
import 'package:garbanzo_ai/features/chat/widgets/visual_answers/visual_answer_chrome.dart';
import 'package:garbanzo_ai/features/chat/widgets/visual_answers/visual_components.dart';
import 'package:garbanzo_ai/features/chat/widgets/visual_answers/visual_layout.dart';
import 'package:garbanzo_ai/l10n/gen/app_localizations.dart';

/// The SDK is confined here; chat history and model calls remain app-owned.
class VisualAnswer extends StatefulWidget {
  const VisualAnswer({
    super.key,
    required this.message,
    required this.conversationId,
    required this.canSubmit,
    this.isLastAssistant = false,
    this.service,
  });

  final ChatMessage message;
  final String? conversationId;
  final bool canSubmit;
  final bool isLastAssistant;
  final VisualUIService? service;

  @override
  State<VisualAnswer> createState() => _VisualAnswerState();
}

class _VisualAnswerState extends State<VisualAnswer> {
  genui.SurfaceController? _controller;
  StreamSubscription<genui.ChatMessage>? _sdkErrors;
  final ValueNotifier<int> _surfaceRevision = ValueNotifier<int>(0);
  Object? _error;
  bool _available = false;
  bool _hydrating = false;
  bool _hydrated = false;
  bool _showTextSummary = false;
  final _statuses = <String, Map<String, dynamic>>{};
  final _inFlight = <String>{};
  final _requestIds = <String, String>{};

  Map<String, dynamic> get _presentation => widget.message.visualPresentation!;
  VisualUIService get _service => widget.service ?? VisualUIService();

  void _bumpSurface() => _surfaceRevision.value++;

  /// Unclicked follow-up `Choices` on older turns collapse quietly once the
  /// conversation moves past them, while submitted choices and forms stay
  /// visible as part of the permanent transcript.
  Set<String> get _retiredActions {
    if (!_hydrated ||
        _hydrating ||
        !widget.canSubmit ||
        _available ||
        _error != null) {
      return const {};
    }
    final actionKinds = <String, String>{
      for (final raw in (_presentation['actions'] as List).cast<Map>())
        if (raw['id'] is String && raw['kind'] is String)
          raw['id'] as String: raw['kind'] as String,
    };
    final retired = <String>{};
    for (final comp in (_presentation['components'] as List).cast<Map>()) {
      if (comp['component'] == 'Choices' && comp['action'] is String) {
        final actionId = comp['action'] as String;
        if (actionKinds[actionId] == 'follow_up' &&
            !_statuses.containsKey(actionId)) {
          retired.add(actionId);
        }
      }
    }
    return retired;
  }

  bool get _hasRemainingReadOnlyActions {
    if (!_hydrated ||
        _hydrating ||
        !widget.canSubmit ||
        _available ||
        _error != null) {
      return false;
    }
    final retired = _retiredActions;
    for (final raw in (_presentation['actions'] as List).cast<Map>()) {
      final id = raw['id'];
      if (id is String && !_statuses.containsKey(id) && !retired.contains(id)) {
        return true;
      }
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    _initialize();
    _hydrate();
  }

  @override
  void didUpdateWidget(VisualAnswer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.canSubmit != widget.canSubmit) {
      _bumpSurface();
    }
    if (!oldWidget.canSubmit && widget.canSubmit) _hydrate();
  }

  Future<void> _initialize() async {
    genui.SurfaceController? controller;
    try {
      final schema =
          jsonDecode(
                await rootBundle.loadString(
                  'backend/app/schemas/visual_ui_catalog.json',
                ),
              )
              as Map<String, dynamic>;
      if (!mounted) return;
      final components = Map<String, dynamic>.from(schema['components'] as Map);
      final definitions = (_presentation['components'] as List).cast<Map>();
      if (!definitions.any((c) => c['id'] == 'root') ||
          definitions.any((c) => !components.containsKey(c['component']))) {
        throw const FormatException(
          'Unsupported visual component or missing root',
        );
      }
      final catalog = genui.Catalog(
        components.entries.map(
          (entry) => genui.CatalogItem(
            name: entry.key,
            dataSchema: Schema.fromMap(Map<String, Object?>.from(entry.value)),
            widgetBuilder: (item) => ValueListenableBuilder<int>(
              valueListenable: _surfaceRevision,
              builder: (_, _, _) {
                try {
                  return buildVisualComponent(
                    item,
                    onSubmit: _submit,
                    canSubmit: widget.canSubmit && _available,
                    statuses: _statuses,
                    inFlight: _inFlight,
                    retiredActions: _retiredActions,
                  );
                } catch (error) {
                  return Text(
                    '${AppLocalizations.of(item.buildContext)!.visualAnswerError}: $error',
                  );
                }
              },
            ),
          ),
        ),
        catalogId: schema['catalog_id'] as String,
      );
      controller = genui.SurfaceController(catalogs: [catalog]);
      _sdkErrors = controller.onSubmit.listen((message) {
        for (final part in message.parts.uiInteractionParts) {
          final payload = jsonDecode(part.interaction) as Map;
          if (payload['error'] is Map && mounted) {
            setState(() => _error = payload['error']['message']);
          }
        }
      });
      final id = _presentation['surface_id'] as String;
      controller.handleMessage(
        a2ui.A2uiMessage.fromJson({
          'version': schema['protocol_version'],
          'createSurface': {'surfaceId': id, 'catalogId': schema['catalog_id']},
        }),
      );
      controller.handleMessage(
        a2ui.A2uiMessage.fromJson({
          'version': schema['protocol_version'],
          'updateComponents': {
            'surfaceId': id,
            'components': _presentation['components'],
          },
        }),
      );
      if (controller.contextFor(id).definition.value == null) {
        throw StateError('The visual surface could not be constructed');
      }
      setState(() => _controller = controller);
    } catch (error) {
      controller?.dispose();
      if (mounted) setState(() => _error = error);
    }
  }

  Future<void> _hydrate() async {
    if (!widget.canSubmit ||
        widget.conversationId == null ||
        (_presentation['actions'] as List).isEmpty) {
      _hydrated = true;
      return;
    }
    _hydrating = true;
    try {
      final state = await _service.state(
        widget.conversationId!,
        widget.message.toolCallId!,
      );
      if (!mounted) return;
      setState(() {
        _hydrating = false;
        _hydrated = true;
        _available = state['available'] == true;
        for (final raw in state['submissions'] as List) {
          final status = Map<String, dynamic>.from(raw as Map);
          _statuses[status['action_id'] as String] = status;
        }
        _bumpSurface();
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _hydrating = false;
          _hydrated = true;
          _error = error;
          _bumpSurface();
        });
      }
    }
  }

  Future<void> _submit(String actionId, Map<String, dynamic> values) async {
    if (!widget.canSubmit || !_available || _inFlight.contains(actionId)) {
      return;
    }
    setState(() {
      _inFlight.add(actionId);
      _bumpSurface();
    });
    try {
      final result = await _service.submit(widget.conversationId!, {
        'tool_call_id': widget.message.toolCallId,
        'surface_id': _presentation['surface_id'],
        'action_id': actionId,
        'submission_id': _requestIds.putIfAbsent(
          actionId,
          () => const Uuid().v4(),
        ),
        'values': values,
      });
      if (!mounted) return;
      setState(() {
        _statuses[actionId] = result;
        _bumpSurface();
      });
      final payload = result['result'];
      if (result['status'] == 'completed' &&
          payload is Map &&
          widget.service == null) {
        final chat = context.read<ChatProvider?>();
        if (chat != null &&
            chat.currentConversation?.id == widget.conversationId) {
          if (payload['message_id'] is String) {
            chat.streamVisualFollowUp(
              widget.conversationId!,
              payload['message_id'] as String,
              displayText: payload['display_text'] as String?,
            );
          } else {
            await chat.loadConversation(widget.conversationId!);
          }
        }
      }
    } catch (error) {
      // A request may have reached the server. Inspect its saved state before
      // allowing any further click; do not retry execution automatically.
      if (mounted) {
        setState(() {
          _available = false;
          _error = error;
          _bumpSurface();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _inFlight.remove(actionId);
          _bumpSurface();
        });
      }
    }
  }

  @override
  void dispose() {
    _sdkErrors?.cancel();
    _controller?.dispose();
    _surfaceRevision.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final summary = _presentation['summary'] as String;
    final controller = _controller;

    return VisualAnswerChrome(
      message: widget.message,
      summary: summary,
      conversationId: widget.conversationId,
      isLastAssistant: widget.isLastAssistant,
      canToggleTextSummary:
          (controller != null || _showTextSummary) && summary.trim().isNotEmpty,
      showTextSummary: _showTextSummary,
      onToggleTextSummary: () =>
          setState(() => _showTextSummary = !_showTextSummary),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          if (_showTextSummary)
            MessageContent(
              content: summary,
              isUser: false,
              colorScheme: scheme,
              textTheme: theme.textTheme,
            )
          else if (controller != null)
            genui.Surface(
              surfaceContext: controller.contextFor(
                _presentation['surface_id'] as String,
              ),
            )
          else if (_error == null)
            const VisualSkeletonCard(),
          if (_error != null) ...[
            Text(
              '${l10n.visualAnswerError}: $_error',
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
            ),
            if (controller == null && !_showTextSummary)
              SelectableText(summary),
          ],
          if ((_presentation['actions'] as List).isNotEmpty &&
              (_error != null ||
                  _statuses.values.any((s) => s['status'] == 'pending')))
            TextButton(
              onPressed: () {
                setState(() => _error = null);
                _hydrate();
              },
              child: Text(l10n.visualCheckStatus),
            ),
          if (controller != null &&
              !_showTextSummary &&
              _hasRemainingReadOnlyActions)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 13,
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
                ),
                Flexible(
                  child: Text(
                    l10n.visualAnswerReadOnly,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
