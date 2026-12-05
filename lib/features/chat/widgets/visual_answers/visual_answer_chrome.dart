import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:garbanzo_ai/features/chat/models/chat_message.dart';
import 'package:garbanzo_ai/features/chat/providers/chat_provider.dart';
import 'package:garbanzo_ai/features/chat/providers/read_aloud_controller.dart';
import 'package:garbanzo_ai/features/chat/widgets/message/branch_button.dart';
import 'package:garbanzo_ai/features/chat/widgets/message/copy_button.dart';
import 'package:garbanzo_ai/features/chat/widgets/message/message_action_button.dart';
import 'package:garbanzo_ai/features/chat/widgets/message/message_metadata.dart';
import 'package:garbanzo_ai/features/chat/widgets/message/regenerate_button.dart';
import 'package:garbanzo_ai/features/chat/widgets/message/reveal_on_hover.dart';
import 'package:garbanzo_ai/features/chat/widgets/message/speak_button.dart';
import 'package:garbanzo_ai/features/chat/widgets/message/star_button.dart';
import 'package:garbanzo_ai/features/chat/widgets/message/thinking_content.dart';
import 'package:garbanzo_ai/features/settings/providers/settings_provider.dart';
import 'package:garbanzo_ai/l10n/gen/app_localizations.dart';

/// Shared assistant-turn chrome for [VisualAnswer]: expandable reasoning,
/// knowledge-base citation chips, hover-revealed action bar (Copy, Star, Speak,
/// Visual/Text toggle, Regenerate, Branch, Metadata), and token/timing details.
///
/// Ancestor [ChatProvider] and [SettingsProvider] lookups are nullable so
/// isolated widget tests can mount [VisualAnswer] without mocking the entire
/// chat session stack.
class VisualAnswerChrome extends StatefulWidget {
  const VisualAnswerChrome({
    super.key,
    required this.message,
    required this.summary,
    required this.conversationId,
    required this.isLastAssistant,
    required this.canToggleTextSummary,
    required this.showTextSummary,
    required this.onToggleTextSummary,
    required this.child,
  });

  final ChatMessage message;
  final String summary;
  final String? conversationId;
  final bool isLastAssistant;
  final bool canToggleTextSummary;
  final bool showTextSummary;
  final VoidCallback onToggleTextSummary;
  final Widget child;

  @override
  State<VisualAnswerChrome> createState() => _VisualAnswerChromeState();
}

class _VisualAnswerChromeState extends State<VisualAnswerChrome> {
  bool _hovered = false;
  bool _metadataExpanded = false;

  Map<String, dynamic> get _effectiveMetadata {
    final meta = widget.message.metadata;
    if (meta == null) return const {};
    final nested = meta['tool_result'];
    if (nested is Map) {
      return {...Map<String, dynamic>.from(nested), ...meta};
    }
    return meta;
  }

  String? get _thinkingContent {
    final raw = _effectiveMetadata['thinking'];
    return raw is String && raw.isNotEmpty ? raw : null;
  }

  List<String> get _kbSources {
    final raw = _effectiveMetadata['kb_sources'];
    if (raw is! List) return const [];
    return raw.map((e) => e.toString()).toList();
  }

  bool get _hasMetadata {
    final meta = _effectiveMetadata;
    return meta.containsKey('tokens_prompt') ||
        meta.containsKey('input_tokens') ||
        meta.containsKey('tokens_generated') ||
        meta.containsKey('output_tokens') ||
        meta.containsKey('total_duration_ns') ||
        meta.containsKey('response_time_ms');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final chat = context.watch<ChatProvider?>();
    final settings = context.watch<SettingsProvider?>();
    final readAloudActive = context.select<ReadAloudController?, bool>(
      (c) => c != null && c.active && c.messageId == widget.message.id,
    );

    final message = widget.message;
    final isPersisted = !message.id.startsWith('temp-');
    final thinking = _thinkingContent;
    final kbSources = _kbSources;
    final hasMeta = _hasMetadata;
    final meta = _effectiveMetadata;

    final revealed =
        chat == null ||
        _hovered ||
        message.isStarred ||
        widget.isLastAssistant ||
        widget.showTextSummary ||
        readAloudActive;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (thinking != null)
              ThinkingContent(
                thinkingContent: thinking,
                colorScheme: colorScheme,
                textTheme: theme.textTheme,
              ),
            widget.child,
            if (kbSources.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final source in kbSources)
                      Tooltip(
                        message: l10n.fromYourKnowledgeBase,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHigh.withValues(
                              alpha: 0.6,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: colorScheme.outlineVariant.withValues(
                                alpha: 0.4,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.menu_book_outlined,
                                size: 12,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                source,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            RevealOnHover(
              revealed: revealed,
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    CopyButton(content: widget.summary),
                    if (chat != null &&
                        widget.conversationId != null &&
                        isPersisted)
                      StarButton(
                        message: message,
                        conversationId: widget.conversationId!,
                      ),
                    SpeakButton(
                      content: widget.summary,
                      messageId: message.id,
                      isStreaming: false,
                    ),
                    if (widget.canToggleTextSummary)
                      MessageActionButton(
                        key: const ValueKey('visual_toggle_summary'),
                        icon: widget.showTextSummary
                            ? Icons.dashboard_outlined
                            : Icons.subject_rounded,
                        label: widget.showTextSummary
                            ? l10n.visualViewVisual
                            : l10n.visualViewText,
                        tooltip: widget.showTextSummary
                            ? l10n.visualViewVisual
                            : l10n.visualViewText,
                        highlighted: widget.showTextSummary,
                        onTap: widget.onToggleTextSummary,
                      ),
                    if (chat != null && widget.isLastAssistant && isPersisted)
                      RegenerateButton(
                        enabled: !chat.isSending,
                        onPressed: () => chat.regenerateLastAssistant(),
                      ),
                    if (chat != null && isPersisted)
                      BranchButton(
                        enabled: !chat.isSending,
                        onPressed: () => chat.branchFromMessage(message.id),
                      ),
                    if ((settings?.showMessageMetadata ?? false) && hasMeta)
                      MetadataIconToggle(
                        isExpanded: _metadataExpanded,
                        onToggle: () => setState(
                          () => _metadataExpanded = !_metadataExpanded,
                        ),
                        colorScheme: colorScheme,
                      ),
                    ..._buildQuietIndicators(theme, colorScheme, meta),
                  ],
                ),
              ),
            ),
            if (_metadataExpanded && hasMeta)
              MetadataDetails(
                metadata: meta,
                colorScheme: colorScheme,
                textTheme: theme.textTheme,
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildQuietIndicators(
    ThemeData theme,
    ColorScheme colorScheme,
    Map<String, dynamic> meta,
  ) {
    final indicators = <Widget>[];
    final memoriesUsed = meta['memories_used'];
    if (memoriesUsed is num && memoriesUsed > 0) {
      indicators.addAll([
        const SizedBox(width: 12),
        Tooltip(
          message: '$memoriesUsed saved memories about you informed this reply',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.psychology_outlined,
                size: 13,
                color: colorScheme.primary.withValues(alpha: 0.7),
              ),
              const SizedBox(width: 3),
              Text(
                '$memoriesUsed',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.primary.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ]);
    }
    return indicators;
  }
}
