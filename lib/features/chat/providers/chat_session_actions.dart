import 'package:flutter/foundation.dart';

import 'package:garbanzo_ai/core/log.dart';
import 'package:garbanzo_ai/features/chat/models/chat_attachment.dart';
import 'package:garbanzo_ai/features/chat/models/chat_message.dart';
import 'package:garbanzo_ai/features/chat/models/conversation.dart';
import 'package:garbanzo_ai/features/chat/models/thinking_level.dart';
import 'package:garbanzo_ai/features/chat/providers/chat_message_list_helpers.dart';
import 'package:garbanzo_ai/features/chat/providers/chat_response_recovery.dart';
import 'package:garbanzo_ai/features/chat/providers/chat_stream_controller.dart';
import 'package:garbanzo_ai/features/chat/providers/client_folder_controller.dart';
import 'package:garbanzo_ai/features/chat/providers/conversation_list_controller.dart';
import 'package:garbanzo_ai/features/chat/services/chat_service.dart';
import 'package:garbanzo_ai/features/topics/models/topic_switch.dart';

/// Stateless REST session mutation helpers used by [ChatProvider] for history
/// pagination, model-switch retries, conversation metadata updates, and
/// primary-conversation bootstrap.
Future<void> fetchOlderMessagesWindow({
  required ChatService chatService,
  required Conversation conversation,
  required String oldestId,
  required Conversation? Function() currentConversation,
  required List<ChatMessage> Function() getMessages,
  required void Function(Conversation updated, List<ChatMessage> merged)
  onPrepended,
  required ValueChanged<bool> setLoading,
  required VoidCallback notifySafely,
}) async {
  setLoading(true);
  notifySafely();
  try {
    final (older, hasMore) = await chatService.getOlderMessages(
      conversation.id,
      oldestId,
    );
    if (currentConversation()?.id == conversation.id) {
      onPrepended(conversation.copyWith(hasMoreMessages: hasMore), [
        ...hydrateMessageAttachments(older),
        ...getMessages(),
      ]);
    }
  } catch (e) {
    logDebug('Failed to load older messages: $e');
  } finally {
    setLoading(false);
    notifySafely();
  }
}

Future<void> patchConversationSettings({
  required ChatService chatService,
  required ConversationListController conversationList,
  required String conversationId,
  String? title,
  String? model,
  bool? useMemory,
  bool? useKnowledgeBase,
  String? systemPrompt,
  bool clearSystemPrompt = false,
  List<String>? enabledTools,
  bool clearEnabledTools = false,
  bool? isPinned,
  ThinkingLevel? thinkingLevel,
  bool setThinkingLevel = false,
  required VoidCallback clearError,
  required ValueChanged<Conversation> setCurrentConversation,
  required ValueChanged<String> setError,
  required VoidCallback notifySafely,
}) async {
  clearError();
  notifySafely();
  try {
    final updated = await chatService.updateConversation(
      conversationId,
      title: title,
      model: model,
      useMemory: useMemory,
      useKnowledgeBase: useKnowledgeBase,
      systemPrompt: systemPrompt,
      clearSystemPrompt: clearSystemPrompt,
      enabledTools: enabledTools,
      clearEnabledTools: clearEnabledTools,
      isPinned: isPinned,
      thinkingLevel: thinkingLevel,
      setThinkingLevel: setThinkingLevel,
    );
    setCurrentConversation(updated);
    await conversationList.load();
  } catch (e) {
    setError('Failed to update conversation: $e');
    notifySafely();
  }
}

Future<bool> retryConversationTurnWithModel({
  required ChatService chatService,
  required ChatStreamController streamController,
  required Conversation conversation,
  required String modelId,
  required int messageWindow,
  required VoidCallback clearError,
  required ValueChanged<bool> setIsSending,
  required VoidCallback syncStreamingIntoList,
  required void Function(Conversation refreshed, List<ChatMessage> messages)
  onHydrated,
  required Future<void> Function(String messageId, String content)
  editUserMessage,
  required ValueChanged<String> setError,
  required VoidCallback notifySafely,
}) async {
  clearError();
  setIsSending(true);
  notifySafely();
  try {
    await streamController.cancel();
    syncStreamingIntoList();
    streamController.clear();

    await chatService.updateConversation(conversation.id, model: modelId);
    final refreshed = await chatService.getConversation(
      conversation.id,
      messageLimit: messageWindow,
    );
    final hydrated = hydrateMessageAttachments(refreshed.messages ?? []);
    onHydrated(refreshed, hydrated);

    final userIndex = hydrated.lastIndexWhere((message) => message.isUser);
    if (userIndex < 0) {
      throw StateError('No user message is available to retry');
    }
    final userMessage = hydrated[userIndex];
    setIsSending(false);
    await editUserMessage(
      userMessage.id,
      stripAttachedFileMarker(userMessage.content),
    );
    return true;
  } catch (e) {
    setIsSending(false);
    setError('Failed to switch models and retry: $e');
    notifySafely();
    return false;
  }
}

Future<Conversation?> createConversationSession({
  required ChatService chatService,
  required ConversationListController conversationList,
  required ClientFolderController folderController,
  required Future<void> navigation,
  required int actionEpoch,
  required int Function() currentActionEpoch,
  required bool Function() isDisposed,
  required int messageWindow,
  required String selectedModel,
  String? title,
  String? initialMessage,
  String? systemPrompt,
  ThinkingLevel? thinkingLevel,
  String? activeTopicId,
  List<ChatAttachment> initialAttachments = const [],
  required ValueChanged<bool> setIsOpeningConversation,
  required ValueChanged<bool> setIsSending,
  required VoidCallback clearError,
  required ValueChanged<String> setError,
  required void Function(Conversation detailed, List<ChatMessage> messages)
  onActivated,
  required Future<void> Function(
    String content, {
    List<ChatAttachment> attachments,
  })
  sendInitialMessage,
  required VoidCallback notifySafely,
}) async {
  setIsOpeningConversation(true);
  clearError();
  notifySafely();

  try {
    await navigation;
    final derivedTitle =
        title ??
        (initialMessage != null && initialMessage.isNotEmpty
            ? initialMessage.substring(
                0,
                initialMessage.length > 50 ? 50 : initialMessage.length,
              )
            : null);
    final conversation = await chatService.createConversation(
      title: derivedTitle,
      model: selectedModel,
      systemPrompt: systemPrompt,
      thinkingLevel: thinkingLevel,
      activeTopicId: activeTopicId,
    );

    final detailed = await chatService.getConversation(
      conversation.id,
      messageLimit: messageWindow,
    );
    if (actionEpoch != currentActionEpoch()) return null;

    onActivated(detailed, hydrateMessageAttachments(detailed.messages ?? []));

    await folderController.adoptPending(conversation.id);
    if (actionEpoch != currentActionEpoch() || isDisposed()) return null;
    setIsOpeningConversation(false);

    conversationList.prepend(detailed);
    notifySafely();

    if ((initialMessage?.isNotEmpty ?? false) ||
        initialAttachments.isNotEmpty) {
      await sendInitialMessage(
        initialMessage ?? '',
        attachments: initialAttachments,
      );
    } else {
      notifySafely();
    }

    await conversationList.load();
    return detailed;
  } catch (e) {
    if (actionEpoch != currentActionEpoch()) return null;
    final message = 'Failed to create conversation: $e';
    setError(message);
    setIsSending(false);
    logDebug(message);
    notifySafely();
    return null;
  } finally {
    if (actionEpoch == currentActionEpoch()) setIsOpeningConversation(false);
  }
}

Future<void> ensurePrimaryConversationSession({
  required ChatService chatService,
  required Future<void> navigation,
  required int actionEpoch,
  required int Function() currentActionEpoch,
  required int messageWindow,
  required String selectedModel,
  String? systemPrompt,
  ThinkingLevel? thinkingLevel,
  required ValueChanged<bool> setIsOpeningConversation,
  required VoidCallback clearError,
  required ValueChanged<String> setRawError,
  required void Function(Conversation detailed, List<ChatMessage> messages)
  onActivated,
  required VoidCallback clearEnsureFuture,
  required VoidCallback notifySafely,
}) async {
  setIsOpeningConversation(true);
  clearError();
  notifySafely();
  try {
    await navigation;
    final conversation = await chatService.getOrCreatePrimary(
      model: selectedModel,
      systemPrompt: systemPrompt,
      thinkingLevel: thinkingLevel,
    );
    final detailed = await chatService.getConversation(
      conversation.id,
      messageLimit: messageWindow,
      silent: true,
    );
    if (actionEpoch != currentActionEpoch()) return;
    onActivated(
      detailed,
      hydrateMessageAttachments(detailed.messages ?? const []),
    );
  } catch (error) {
    if (actionEpoch != currentActionEpoch()) return;
    final message = 'Failed to open your primary chat: $error';
    setRawError(message);
    logDebug(message);
  } finally {
    clearEnsureFuture();
    if (actionEpoch == currentActionEpoch()) setIsOpeningConversation(false);
    notifySafely();
  }
}

Future<bool> reloadConversationWindow({
  required ChatService chatService,
  required MessageStarController starController,
  required ChatResponseRecoveryController recoveryController,
  required String conversationId,
  required int epoch,
  required int Function() currentActionEpoch,
  required String? Function() currentConversationId,
  required int currentMessageCount,
  required int messageWindow,
  required int maxMessageLimit,
  required void Function(Conversation conversation, List<ChatMessage> messages)
  onReloaded,
  required VoidCallback notifySafely,
}) async {
  if (starController.hasPendingFor(conversationId)) return false;
  final starEpoch = starController.epoch;
  try {
    final needed = currentMessageCount < messageWindow
        ? messageWindow
        : currentMessageCount;
    final conversation = await chatService.getConversation(
      conversationId,
      messageLimit: needed > maxMessageLimit ? null : needed,
      silent: true,
    );
    if (epoch != currentActionEpoch() ||
        starEpoch != starController.epoch ||
        currentConversationId() != conversationId) {
      return false;
    }
    final hydrated = hydrateMessageAttachments(conversation.messages ?? []);
    onReloaded(conversation, hydrated);
    recoveryController.completeIfArrived(hydrated);
    notifySafely();
    return true;
  } catch (e) {
    logDebug('Failed to reload conversation: $e');
    return false;
  }
}

Future<void> openConversationSession({
  required ChatService chatService,
  required MessageStarController starController,
  required ClientFolderController folderController,
  required Future<void> navigation,
  required String conversationId,
  required bool adoptPendingFolder,
  required int actionEpoch,
  required int Function() currentActionEpoch,
  required bool Function() isDisposed,
  required int messageWindow,
  required ValueChanged<bool> setIsOpeningConversation,
  required VoidCallback clearError,
  required ValueChanged<String> setError,
  required void Function(Conversation opened, List<ChatMessage> messages)
  onOpened,
  required VoidCallback notifySafely,
}) async {
  setIsOpeningConversation(true);
  clearError();
  notifySafely();
  final starEpoch = starController.epoch;
  try {
    await navigation;
    final conversation = await chatService.getConversation(
      conversationId,
      messageLimit: messageWindow,
    );
    if (actionEpoch != currentActionEpoch() || isDisposed()) return;
    final hydrated = [
      for (final msg in hydrateMessageAttachments(conversation.messages ?? []))
        starController.mergeConfirmed(conversationId, msg, starEpoch),
    ];
    onOpened(conversation.copyWith(messages: hydrated), hydrated);
    if (adoptPendingFolder) {
      await folderController.adoptPending(conversationId);
    } else {
      await folderController.clear(null);
    }
  } catch (e) {
    if (actionEpoch != currentActionEpoch()) return;
    setError('Failed to load conversation: $e');
  } finally {
    if (actionEpoch == currentActionEpoch()) setIsOpeningConversation(false);
    notifySafely();
  }
}

Future<void> applyTopicSwitchSession({
  required TopicSwitchResponse response,
  required Conversation? currentConversation,
  required Conversation? Function() latestConversation,
  required String? Function() latestError,
  required bool isStreamActive,
  required Future<void> Function() stopStreaming,
  required Future<void> Function(String id) openWithPendingFolder,
  required ConversationListController conversationList,
  required VoidCallback bumpActionEpoch,
  required void Function(Conversation updated) onResetInPlace,
  required VoidCallback notifySafely,
}) async {
  if (currentConversation?.id != response.conversationId) {
    await openWithPendingFolder(response.conversationId);
    final opened = latestConversation();
    if (opened?.id != response.conversationId || latestError() != null) {
      throw StateError(
        latestError() ?? 'Could not open the topic conversation',
      );
    }
    conversationList.prepend(opened!);
    notifySafely();
    return;
  }
  if (currentConversation == null) return;
  if (isStreamActive) await stopStreaming();
  bumpActionEpoch();
  onResetInPlace(conversationAfterTopicSwitch(currentConversation, response));
  notifySafely();
}

Future<void> stopConversationStream({
  required ChatService chatService,
  required ChatStreamController streamController,
  required ChatResponseRecoveryController recoveryController,
  required String? conversationId,
  required ValueChanged<bool> setIsSending,
  required VoidCallback bumpActionEpoch,
  required ValueChanged<ChatMessage> upsertIntoList,
  required VoidCallback notifySafely,
}) async {
  final _ = streamController.cancel();
  setIsSending(false);
  recoveryController.cancel();
  bumpActionEpoch();
  final pending = streamController.streamingMessage.value;
  if (pending != null && pending.id == streamController.messageId) {
    upsertIntoList(
      pending.copyWith(metadata: {...?pending.metadata, 'stopped': true}),
    );
  }
  streamController.clear();
  notifySafely();

  if (conversationId != null) {
    try {
      await chatService.stopStreaming(conversationId);
    } catch (e) {
      logDebug('Failed to stop streaming on backend: $e');
    }
  }
}

Future<void> branchConversationFromMessage({
  required ChatService chatService,
  required ConversationListController conversationList,
  required String conversationId,
  required String messageId,
  required Future<void> Function(String id) loadConversation,
  required VoidCallback clearError,
  required ValueChanged<String> setError,
  required VoidCallback notifySafely,
}) async {
  clearError();
  notifySafely();
  try {
    final newConv = await chatService.branchConversation(
      conversationId,
      messageId,
    );
    conversationList.prepend(newConv);
    await loadConversation(newConv.id);
  } catch (e) {
    setError('Failed to branch conversation: $e');
    notifySafely();
  }
}
