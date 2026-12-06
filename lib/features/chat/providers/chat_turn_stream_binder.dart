import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:garbanzo_ai/core/error_reporter.dart';
import 'package:garbanzo_ai/core/log.dart';
import 'package:garbanzo_ai/features/chat/models/chat_message.dart';
import 'package:garbanzo_ai/features/chat/models/conversation.dart';
import 'package:garbanzo_ai/features/chat/providers/agent_liveness_controller.dart';
import 'package:garbanzo_ai/features/chat/providers/chat_message_list_helpers.dart';
import 'package:garbanzo_ai/features/chat/providers/chat_response_recovery.dart';
import 'package:garbanzo_ai/features/chat/providers/chat_stream_controller.dart';
import 'package:garbanzo_ai/features/chat/providers/client_folder_controller.dart';
import 'package:garbanzo_ai/features/chat/providers/conversation_list_controller.dart';
import 'package:garbanzo_ai/features/microapps/providers/microapp_panel_controller.dart';

/// Delayed post-turn title refresh helper used by [ChatProvider].
class ChatTitleRefreshController {
  Timer? _timer;

  void schedule({
    required bool Function() shouldSkip,
    required ConversationListController conversationList,
    required Conversation? Function() currentConversation,
    required ValueChanged<Conversation> onTitleChanged,
  }) {
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 4), () async {
      if (shouldSkip()) return;
      await conversationList.load();
      if (shouldSkip()) return;
      final current = currentConversation();
      if (current == null) return;
      final list = conversationList.conversations;
      final idx = list.indexWhere((c) => c.id == current.id);
      if (idx >= 0 && list[idx].title != current.title) {
        onTitleChanged(current.copyWith(title: list[idx].title));
      }
    });
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}

/// Binds an SSE [Stream<ChatResponseChunk>] to [ChatStreamController],
/// inserting mid-turn tool messages before the anchored assistant placeholder
/// and delegating dropped connections to [ChatResponseRecoveryController].
void bindAssistantTurnStream({
  required Stream<ChatResponseChunk> stream,
  required String assistantMessageId,
  required String? streamConversationId,
  required int streamActionEpoch,
  required bool fallbackToRecoveryOnError,
  required int Function() currentActionEpoch,
  required Conversation? Function() currentConversation,
  required bool Function() isDisposed,
  required List<ChatMessage> Function() getMessages,
  required ValueChanged<List<ChatMessage>> setMessages,
  required ValueChanged<bool> setIsSending,
  required ChatStreamController streamController,
  required AgentLivenessController livenessController,
  required ClientFolderController folderController,
  required ChatResponseRecoveryController recoveryController,
  required MicroappPanelController panelController,
  required void Function() syncStreamingIntoList,
  required ValueChanged<ChatMessage> upsertIntoList,
  required ValueChanged<Map<String, dynamic>?> applyToolExecution,
  required void Function(String message, {Map<String, dynamic>? meta}) setError,
  required VoidCallback clearError,
  required VoidCallback notifySafely,
  required VoidCallback updateConversationMessageCount,
  required VoidCallback reloadCurrentConversation,
  required VoidCallback scheduleTitleRefresh,
  required ValueChanged<Map<String, dynamic>>? onTopicUpdate,
  required ValueChanged<Map<String, dynamic>>? onContextPreparing,
  required ValueChanged<Map<String, dynamic>>? onContextUpdate,
  required ValueChanged<Map<String, dynamic>>? onTopicDrift,
}) {
  bool ownsCurrentState() =>
      streamActionEpoch == currentActionEpoch() &&
      streamConversationId == currentConversation()?.id;

  ErrorReporter.instance.setContext(
    conversationId: streamConversationId,
    context: {'surface': 'chat'},
  );
  var accumulatedContent = '';
  var accumulatedThinking = '';

  ChatMessage current([Map<String, dynamic>? doneMetadata]) =>
      buildStreamingAssistantMessage(
        assistantMessageId,
        accumulatedContent,
        accumulatedThinking,
        doneMetadata,
      );

  upsertIntoList(current());
  streamController.push(current(), force: true);
  notifySafely();

  streamController.listen(
    stream,
    messageId: assistantMessageId,
    onChunk: (chunk) {
      if (chunk.isClientToolRequest) {
        final request = chunk.clientToolRequest;
        if (!isDisposed() && streamConversationId != null && request != null) {
          unawaited(
            folderController.serveToolRequest(streamConversationId, request),
          );
        }
        return;
      }
      if (!ownsCurrentState()) return;
      if (chunk.type == 'topic_update') {
        onTopicUpdate?.call(extractDynamicEventPayload(chunk));
      } else if (chunk.type == 'context_preparing') {
        onContextPreparing?.call(extractDynamicEventPayload(chunk));
      } else if (chunk.type == 'context_update') {
        onContextUpdate?.call({
          ...extractDynamicEventPayload(chunk),
          'conversation_id': streamConversationId,
        });
      } else if (chunk.type == 'topic_drift') {
        onTopicDrift?.call(extractDynamicEventPayload(chunk));
      } else if (chunk.isThinking && chunk.content != null) {
        accumulatedThinking += chunk.content!;
        streamController.push(current());
      } else if (chunk.isChunk && chunk.content != null) {
        accumulatedContent += chunk.content!;
        streamController.push(current());
      } else if (chunk.isToolCall) {
        syncStreamingIntoList();
        setMessages(
          insertMessagesBeforeAnchor(
            getMessages(),
            assistantMessageId,
            buildTempToolCallMessages(chunk.toolCalls ?? const []),
          ),
        );
        notifySafely();
      } else if (chunk.isToolResult) {
        syncStreamingIntoList();
        final tr = chunk.toolResult;
        final isVisual = tr?.toolName == 'render_ui';
        final resultMsg = buildTempToolResultMessage(
          tr,
          pendingThinking: isVisual ? accumulatedThinking : null,
        );
        if (isVisual) accumulatedThinking = '';
        if (resultMsg != null) {
          setMessages(
            insertMessagesBeforeAnchor(getMessages(), assistantMessageId, [
              resultMsg,
            ]),
          );
        }
        if (tr != null) {
          panelController.openFromToolResult(tr.toolName, tr.result);
        }
        notifySafely();
      } else if (chunk.isToolExecution) {
        applyToolExecution(chunk.toolExecution);
      } else if (chunk.isHeartbeat) {
        livenessController.applyHeartbeat(chunk.heartbeat);
      } else if (chunk.isDone) {
        // Emitted per LLM iteration (tool-call iteration + final answer).
        // Commit iteration metadata without ending the SSE stream.
        if (accumulatedContent.isNotEmpty || accumulatedThinking.isNotEmpty) {
          final committed = current(chunk.metadata);
          upsertIntoList(committed);
          streamController.push(committed, force: true);
          notifySafely();
        }
      } else if (chunk.isError) {
        syncStreamingIntoList();
        setError(chunk.error ?? 'An error occurred', meta: chunk.metadata);
        setIsSending(false);
        notifySafely();
      }
    },
    onError: (e) {
      if (!ownsCurrentState()) return;
      syncStreamingIntoList();
      setIsSending(false);
      logDebug('Stream error: $e');
      streamController.clear();
      livenessController.reset();
      final connErr = isStreamConnectionError(e);
      if (connErr || fallbackToRecoveryOnError) {
        if (accumulatedContent.isEmpty && accumulatedThinking.isEmpty) {
          setMessages(
            getMessages().where((m) => m.id != assistantMessageId).toList(),
          );
        }
        clearError();
        final id = currentConversation()?.id;
        if (id != null) {
          recoveryController.begin(
            conversationId: id,
            currentMessages: getMessages(),
            initialState: fallbackToRecoveryOnError && !connErr
                ? ChatResponseRecoveryState.syncing
                : ChatResponseRecoveryState.waitingForConnection,
          );
        }
        notifySafely();
      } else {
        setError(friendlyStreamError(e));
        notifySafely();
        reloadCurrentConversation();
      }
    },
    onDone: () {
      if (!ownsCurrentState()) return;
      setIsSending(false);
      syncStreamingIntoList();
      streamController.clear();
      livenessController.reset();
      if (accumulatedContent.isEmpty && accumulatedThinking.isEmpty) {
        setMessages(
          getMessages().where((m) => m.id != assistantMessageId).toList(),
        );
      }
      updateConversationMessageCount();
      notifySafely();
      reloadCurrentConversation();
      scheduleTitleRefresh();
    },
  );
}
