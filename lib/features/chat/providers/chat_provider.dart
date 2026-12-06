import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'package:garbanzo_ai/core/error_reporter.dart';
import 'package:garbanzo_ai/core/log.dart';
import 'package:garbanzo_ai/features/chat/models/agent_liveness.dart';
import 'package:garbanzo_ai/features/chat/models/chat_attachment.dart';
import 'package:garbanzo_ai/features/chat/models/chat_message.dart';
import 'package:garbanzo_ai/features/chat/models/conversation.dart';
import 'package:garbanzo_ai/features/chat/models/thinking_level.dart';
import 'package:garbanzo_ai/features/chat/providers/agent_liveness_controller.dart';
import 'package:garbanzo_ai/features/chat/providers/chat_message_list_helpers.dart';
import 'package:garbanzo_ai/features/chat/providers/chat_response_recovery.dart';
import 'package:garbanzo_ai/features/chat/providers/chat_session_actions.dart';
import 'package:garbanzo_ai/features/chat/providers/chat_stream_controller.dart';
import 'package:garbanzo_ai/features/chat/providers/chat_turn_stream_binder.dart';
import 'package:garbanzo_ai/features/chat/providers/client_folder_controller.dart';
import 'package:garbanzo_ai/features/chat/providers/conversation_list_controller.dart';
import 'package:garbanzo_ai/features/chat/services/chat_service.dart';
import 'package:garbanzo_ai/features/chat/services/folder_reader.dart';
import 'package:garbanzo_ai/features/microapps/providers/microapp_panel_controller.dart';
import 'package:garbanzo_ai/features/topics/models/topic_switch.dart';

export 'package:garbanzo_ai/features/chat/providers/chat_response_recovery.dart'
    show ChatResponseRecoveryState;

const _uuid = Uuid();

/// Provider for managing chat conversation and message state.
///
/// Model selection is handled by [ModelProvider]. The currently-selected
/// model id is pushed in via [selectedModelId] (wired through a
/// `ChangeNotifierProxyProvider`) so the two stay decoupled.
class ChatProvider extends ChangeNotifier {
  ChatProvider({
    String? selectedModelId,
    ChatService? chatService,
    FolderReader folderReader = const FolderReader(),
    Duration recoveryPollInterval = const Duration(seconds: 2),
  }) : _selectedModelIdValue = selectedModelId,
       _chatService = chatService ?? ChatService.instance {
    conversationList = ConversationListController(chatService: _chatService);
    panel.addListener(_notifySafely);
    conversationList.addListener(_notifySafely);
    conversationList.load();
    _folders = ClientFolderController(
      chatService: _chatService,
      onChanged: _notifySafely,
      folderReader: folderReader,
    );
    _folders.load();
    _recovery = ChatResponseRecoveryController(
      pollInterval: recoveryPollInterval,
      currentConversationId: () => _currentConversation?.id,
      reloadCurrentConversation: _reloadCurrentConversation,
      onStateChanged: _notifySafely,
    );
  }

  final ChatService _chatService;
  late final ClientFolderController _folders;
  late final ChatResponseRecoveryController _recovery;
  late final ConversationListController conversationList;

  final MessageStarController _stars = MessageStarController();
  final ChatStreamController _stream = ChatStreamController();
  final AgentLivenessController _liveness = AgentLivenessController();
  final ChatTitleRefreshController _titleRefresh = ChatTitleRefreshController();
  final MicroappPanelController panel = MicroappPanelController();

  String? _selectedModelIdValue;
  set selectedModelId(String? id) => _selectedModelIdValue = id;
  String? _selectedModelId() => _selectedModelIdValue;

  ThinkingLevel? _pendingThinkingLevelValue;
  set pendingThinkingLevel(ThinkingLevel? level) =>
      _pendingThinkingLevelValue = level;

  String? _pendingSystemPromptValue;
  set pendingSystemPrompt(String? prompt) => _pendingSystemPromptValue = prompt;

  ValueChanged<Map<String, dynamic>>? onTopicUpdate;
  ValueChanged<Map<String, dynamic>>? onContextPreparing;
  ValueChanged<Map<String, dynamic>>? onContextUpdate;
  ValueChanged<Map<String, dynamic>>? onTopicDrift;
  VoidCallback? onConversationStarted;

  Conversation? _currentConversation;
  Conversation? get currentConversation => _currentConversation;

  List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => List.unmodifiable(_messages);

  bool _disposed = false;
  void _notifySafely() {
    if (!_disposed) notifyListeners();
  }

  bool isUpdatingMessageStar(String messageId) =>
      _stars.isUpdating(_currentConversation?.id, messageId);

  Future<bool> setMessageStar(String messageId, {required bool isStarred}) =>
      _stars.setStar(
        chatService: _chatService,
        conversation: _currentConversation,
        messages: _messages,
        messageId: messageId,
        isStarred: isStarred,
        isSending: isSending,
        isDisposed: () => _disposed,
        currentConversation: () => _currentConversation,
        onBeforeRequest: () {
          _clearError();
          _notifySafely();
        },
        onConfirmedVisible: (saved) {
          _messages = [
            for (final current in _messages)
              if (current.id == messageId)
                current.copyWith(isStarred: saved)
              else
                current,
          ];
          _currentConversation = _currentConversation!.copyWith(
            messages: _messages,
          );
        },
        onErrorVisible: (e) => _setError('Failed to update message star: $e'),
        onFinallyNotify: _notifySafely,
      );

  static const int _messageWindow = 60;
  static const int _maxMessageLimit = 500;

  bool get hasMoreMessages => _currentConversation?.hasMoreMessages ?? false;

  bool _loadingOlderMessages = false;
  bool get loadingOlderMessages => _loadingOlderMessages;

  bool _isSending = false;
  bool _isOpeningConversation = false;
  bool get isSending =>
      _isSending || isRecoveringResponse || _isOpeningConversation;
  bool get canStopGeneration =>
      !_isOpeningConversation && (_isSending || isRecoveringResponse);

  ChatResponseRecoveryState? get responseRecoveryState => _recovery.state;
  bool get isRecoveringResponse => _recovery.isRecovering;

  List<Conversation> get conversations => conversationList.conversations;
  bool get isLoadingConversations => conversationList.isLoading;

  String? _error;
  String? get error => _error ?? conversationList.error;

  Map<String, dynamic>? _errorMetadata;
  String? get errorType =>
      _error == null ? null : _errorMetadata?['error_type'] as String?;

  void _clearError() {
    _error = null;
    _errorMetadata = null;
  }

  void _setError(String msg, {Map<String, dynamic>? meta}) {
    _error = msg;
    _errorMetadata = meta;
    logDebug(msg);
  }

  ValueNotifier<ChatMessage?> get streamingMessage => _stream.streamingMessage;
  String? get streamingMessageId => _stream.messageId;
  ValueNotifier<AgentLiveness?> get agentLiveness => _liveness.notifier;

  void _syncStreamingIntoList() => _stream.sync(_upsertIntoList);

  Future<void> refreshConversations() async => conversationList.load();

  /// Observe a follow-up already accepted by a visual submission.
  void followServerResponse(String conversationId) {
    if (_currentConversation?.id != conversationId || isSending) return;
    _recovery.begin(
      conversationId: conversationId,
      currentMessages: _messages,
      initialState: ChatResponseRecoveryState.syncing,
    );
    _notifySafely();
  }

  /// Stream a newly submitted visual follow-up live over SSE, falling back to
  /// durable server polling if the stream already finished.
  void streamVisualFollowUp(
    String conversationId,
    String messageId, {
    String? displayText,
  }) {
    if (_currentConversation?.id != conversationId || isSending) return;
    _clearError();
    _actionEpoch++;
    _isSending = true;
    if (displayText != null &&
        displayText.isNotEmpty &&
        !_messages.any((m) => m.id == messageId)) {
      _messages = [
        ..._messages,
        buildOptimisticUiFollowUpMessage(messageId, displayText),
      ];
    }
    _notifySafely();
    try {
      _consumeAssistantStream(
        _chatService.streamVisualFollowUp(conversationId, messageId),
        fallbackToRecoveryOnError: true,
      );
    } catch (_) {
      _isSending = false;
      followServerResponse(conversationId);
    }
  }

  bool _syncingFromServer = false;

  Future<void> syncFromServer() async {
    if (_syncingFromServer) return;
    _syncingFromServer = true;
    try {
      await Future.wait([
        conversationList.load(showLoading: false),
        if (!_isSending && !_stream.isActive) _reloadCurrentConversation(),
      ]);
    } finally {
      _syncingFromServer = false;
    }
  }

  Future<void> loadConversation(String conversationId) =>
      _openConversation(conversationId);

  Future<void> _openConversation(
    String conversationId, {
    bool adoptPendingFolder = false,
  }) {
    final navigation = _detachStreamForNavigation();
    return openConversationSession(
      chatService: _chatService,
      starController: _stars,
      folderController: _folders,
      navigation: navigation,
      conversationId: conversationId,
      adoptPendingFolder: adoptPendingFolder,
      actionEpoch: _actionEpoch,
      currentActionEpoch: () => _actionEpoch,
      isDisposed: () => _disposed,
      messageWindow: _messageWindow,
      setIsOpeningConversation: (opening) => _isOpeningConversation = opening,
      clearError: _clearError,
      setError: _setError,
      onOpened: (opened, hydrated) {
        _messages = hydrated;
        _currentConversation = opened;
        _setErrorContext();
      },
      notifySafely: _notifySafely,
    );
  }

  Future<void> applyTopicSwitch(TopicSwitchResponse response) =>
      applyTopicSwitchSession(
        response: response,
        currentConversation: _currentConversation,
        latestConversation: () => _currentConversation,
        latestError: () => _error,
        isStreamActive: _stream.isActive,
        stopStreaming: stopStreaming,
        openWithPendingFolder: (id) =>
            _openConversation(id, adoptPendingFolder: true),
        conversationList: conversationList,
        bumpActionEpoch: () => _actionEpoch++,
        onResetInPlace: (updated) {
          _messages = [];
          _currentConversation = updated;
          _clearError();
          _updateConversationInList();
        },
        notifySafely: _notifySafely,
      );

  void applyTopicCombine(TopicSwitchResponse response) {
    final current = _currentConversation;
    if (current == null ||
        current.id != response.conversationId ||
        response.topic == null) {
      return;
    }
    _actionEpoch++;
    _currentConversation = conversationAfterTopicCombine(current, response);
    _updateConversationInList();
    _notifySafely();
  }

  Future<void>? _primaryEnsureFuture;

  Future<void> enterPrimaryConversation() {
    if (_currentConversation?.isPrimary == true) return Future.value();
    return _primaryEnsureFuture ??= _ensurePrimaryConversation();
  }

  Future<void> _ensurePrimaryConversation() {
    final navigation = _detachStreamForNavigation();
    return ensurePrimaryConversationSession(
      chatService: _chatService,
      navigation: navigation,
      actionEpoch: _actionEpoch,
      currentActionEpoch: () => _actionEpoch,
      messageWindow: _messageWindow,
      selectedModel: _selectedModelId() ?? 'deepseek-v4.1-flash:cloud',
      systemPrompt: _pendingSystemPromptValue,
      thinkingLevel: _pendingThinkingLevelValue,
      setIsOpeningConversation: (opening) => _isOpeningConversation = opening,
      clearError: () => _error = null,
      setRawError: (msg) => _error = msg,
      onActivated: (detailed, hydrated) {
        _currentConversation = detailed;
        _messages = hydrated;
        _setErrorContext();
      },
      clearEnsureFuture: () => _primaryEnsureFuture = null,
      notifySafely: _notifySafely,
    );
  }

  Future<void> loadOlderMessages() async {
    final conversation = _currentConversation;
    if (conversation == null ||
        !conversation.hasMoreMessages ||
        _loadingOlderMessages ||
        _messages.isEmpty) {
      return;
    }
    await fetchOlderMessagesWindow(
      chatService: _chatService,
      conversation: conversation,
      oldestId: _messages.first.id,
      currentConversation: () => _currentConversation,
      getMessages: () => _messages,
      onPrepended: (updated, merged) {
        _currentConversation = updated;
        _messages = merged;
      },
      setLoading: (loading) => _loadingOlderMessages = loading,
      notifySafely: _notifySafely,
    );
  }

  Future<Conversation?> createConversation({
    String? title,
    String? model,
    String? initialMessage,
    String? systemPrompt,
    ThinkingLevel? thinkingLevel,
    String? activeTopicId,
    List<ChatAttachment> initialAttachments = const [],
  }) {
    final navigation = _detachStreamForNavigation();
    return createConversationSession(
      chatService: _chatService,
      conversationList: conversationList,
      folderController: _folders,
      navigation: navigation,
      actionEpoch: _actionEpoch,
      currentActionEpoch: () => _actionEpoch,
      isDisposed: () => _disposed,
      messageWindow: _messageWindow,
      selectedModel: model ?? _selectedModelId() ?? 'deepseek-v4.1-flash:cloud',
      title: title,
      initialMessage: initialMessage,
      systemPrompt: systemPrompt ?? _pendingSystemPromptValue,
      thinkingLevel: thinkingLevel ?? _pendingThinkingLevelValue,
      activeTopicId: activeTopicId,
      initialAttachments: initialAttachments,
      setIsOpeningConversation: (opening) => _isOpeningConversation = opening,
      setIsSending: (sending) => _isSending = sending,
      clearError: _clearError,
      setError: _setError,
      onActivated: (detailed, hydrated) {
        _currentConversation = detailed;
        _messages = hydrated;
        _setErrorContext();
      },
      sendInitialMessage: sendMessage,
      notifySafely: _notifySafely,
    );
  }

  Future<void> updateConversation({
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
  }) async {
    final current = _currentConversation;
    if (current == null) return;
    await patchConversationSettings(
      chatService: _chatService,
      conversationList: conversationList,
      conversationId: current.id,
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
      clearError: _clearError,
      setCurrentConversation: (updated) => _currentConversation = updated,
      setError: _setError,
      notifySafely: _notifySafely,
    );
  }

  Future<bool> switchModelAndRetryLastTurn(String modelId) {
    final conversation = _currentConversation;
    if (conversation == null || isSending) return Future.value(false);
    return retryConversationTurnWithModel(
      chatService: _chatService,
      streamController: _stream,
      conversation: conversation,
      modelId: modelId,
      messageWindow: _messageWindow,
      clearError: _clearError,
      setIsSending: (sending) => _isSending = sending,
      syncStreamingIntoList: _syncStreamingIntoList,
      onHydrated: (refreshed, hydrated) {
        _currentConversation = refreshed;
        _messages = hydrated;
      },
      editUserMessage: editUserMessage,
      setError: _setError,
      notifySafely: _notifySafely,
    );
  }

  Future<void> togglePin(String conversationId) async {
    final updated = await conversationList.togglePin(conversationId);
    if (updated != null && _currentConversation?.id == conversationId) {
      _currentConversation = updated;
      _notifySafely();
    }
  }

  Future<void> setMute(String conversationId, String duration) async {
    final updated = await conversationList.setMute(conversationId, duration);
    if (updated != null && _currentConversation?.id == conversationId) {
      _currentConversation = updated;
      _notifySafely();
    }
  }

  String? clientFolderFor(String? conversationId) =>
      _folders.folderFor(conversationId);

  String? clientFolderNameFor(String? conversationId) =>
      _folders.folderNameFor(conversationId);

  Future<void> attachClientFolder(String? conversationId, String path) =>
      _folders.attach(conversationId, path);

  Future<void> clearClientFolder(String? conversationId) =>
      _folders.clear(conversationId);

  Future<void> deleteConversation(String conversationId) async {
    _clearError();
    _actionEpoch++;

    if (_currentConversation?.id == conversationId) {
      _currentConversation = null;
      _messages = [];
      _notifySafely();
    }
    conversationList.delete(conversationId);
  }

  void undoDeleteConversation(String conversationId) =>
      conversationList.undoDelete(conversationId);

  bool get hasActiveConversation => _currentConversation != null;

  void addAttachments(List<ChatAttachment> attachments) {
    _pendingAttachments ??= [];
    _pendingAttachments!.addAll(attachments);
    _notifySafely();
  }

  List<ChatAttachment>? _pendingAttachments;
  List<ChatAttachment>? get pendingAttachments => _pendingAttachments;

  void clearPendingAttachments() {
    _pendingAttachments = null;
    _notifySafely();
  }

  void _updateConversationInList() {
    final current = _currentConversation;
    if (current != null) conversationList.replaceEntry(current);
  }

  Future<void> sendMessage(
    String content, {
    List<ChatAttachment> attachments = const [],
    String? talkModeInstruction,
  }) async {
    if (content.trim().isEmpty && attachments.isEmpty) return;

    final primaryEnsure = _primaryEnsureFuture;
    if (primaryEnsure != null) {
      await primaryEnsure;
      if (_currentConversation == null) return;
    }

    if (isSending) return;

    if (_currentConversation?.isPrimary == true) {
      onConversationStarted?.call();
    }

    _clearError();
    _actionEpoch++;

    if (_currentConversation == null) {
      await createConversation(
        model: _selectedModelId() ?? 'deepseek-v4.1-flash:cloud',
        initialMessage: content,
        initialAttachments: attachments,
      );
      return;
    }

    _isSending = true;

    final userMessage = ChatMessage(
      id: 'temp-${_uuid.v4()}',
      role: 'user',
      content: content,
      createdAt: DateTime.now(),
      attachments: attachments,
    );
    _messages = [..._messages, userMessage];
    _setErrorContext(messageId: userMessage.id);

    if (_currentConversation != null) {
      _currentConversation = _currentConversation!.copyWith(
        messageCount: _messages.length,
      );
      _updateConversationInList();
    }
    _notifySafely();
    _startTurnStream(
      () => _chatService.streamChatResponse(
        _currentConversation!.id,
        content,
        attachments: attachments,
        hasClientFolder: _folders.hasFolder(_currentConversation!.id),
        clientFolderLabel: clientFolderNameFor(_currentConversation!.id),
        talkModeInstruction: talkModeInstruction,
      ),
    );
  }

  Future<void> regenerateLastAssistant() async {
    if (_currentConversation == null || isSending) return;
    final slice = findRegeneratableTurnSlice(_messages);
    if (slice == null) return;

    _beginLocalTurnMutation(slice.remainingMessages);
    _startTurnStream(
      () => _chatService.regenerateMessage(
        _currentConversation!.id,
        slice.messageId,
      ),
    );
  }

  Future<void> editUserMessage(String messageId, String newContent) async {
    if (_currentConversation == null || isSending) return;
    if (newContent.trim().isEmpty) return;

    final idx = _messages.indexWhere((m) => m.id == messageId);
    if (idx < 0 || !_messages[idx].isUser) return;

    _beginLocalTurnMutation([
      ..._messages.sublist(0, idx),
      _messages[idx].copyWith(content: newContent),
    ]);
    _startTurnStream(
      () => _chatService.editMessage(
        _currentConversation!.id,
        messageId,
        newContent,
      ),
    );
  }

  void _beginLocalTurnMutation(List<ChatMessage> nextMessages) {
    _clearError();
    _actionEpoch++;
    _isSending = true;
    _messages = nextMessages;
    _notifySafely();
  }

  void _startTurnStream(Stream<ChatResponseChunk> Function() openStream) {
    try {
      _consumeAssistantStream(openStream());
    } catch (e) {
      _setError(friendlyStreamError(e));
      _isSending = false;
      _notifySafely();
    }
  }

  Future<void> branchFromMessage(String messageId) {
    final current = _currentConversation;
    if (current == null) return Future.value();
    return branchConversationFromMessage(
      chatService: _chatService,
      conversationList: conversationList,
      conversationId: current.id,
      messageId: messageId,
      loadConversation: loadConversation,
      clearError: _clearError,
      setError: _setError,
      notifySafely: _notifySafely,
    );
  }

  void _consumeAssistantStream(
    Stream<ChatResponseChunk> stream, {
    bool fallbackToRecoveryOnError = false,
  }) {
    bindAssistantTurnStream(
      stream: stream,
      assistantMessageId: 'temp-${_uuid.v4()}',
      streamConversationId: _currentConversation?.id,
      streamActionEpoch: _actionEpoch,
      fallbackToRecoveryOnError: fallbackToRecoveryOnError,
      currentActionEpoch: () => _actionEpoch,
      currentConversation: () => _currentConversation,
      isDisposed: () => _disposed,
      getMessages: () => _messages,
      setMessages: (next) => _messages = next,
      setIsSending: (sending) => _isSending = sending,
      streamController: _stream,
      livenessController: _liveness,
      folderController: _folders,
      recoveryController: _recovery,
      panelController: panel,
      syncStreamingIntoList: _syncStreamingIntoList,
      upsertIntoList: _upsertIntoList,
      applyToolExecution: _applyToolExecution,
      setError: _setError,
      clearError: _clearError,
      notifySafely: _notifySafely,
      updateConversationMessageCount: () {
        if (_currentConversation != null) {
          _currentConversation = _currentConversation!.copyWith(
            messageCount: _messages.length,
          );
          _updateConversationInList();
        }
      },
      reloadCurrentConversation: _reloadCurrentConversation,
      scheduleTitleRefresh: _scheduleTitleRefresh,
      onTopicUpdate: onTopicUpdate,
      onContextPreparing: onContextPreparing,
      onContextUpdate: onContextUpdate,
      onTopicDrift: onTopicDrift,
    );
  }

  void _setErrorContext({String? messageId}) {
    ErrorReporter.instance.setContext(
      conversationId: _currentConversation?.id,
      messageId: messageId,
      context: {'surface': 'chat'},
    );
  }

  Future<void> _detachStreamForNavigation() {
    _actionEpoch++;
    _recovery.cancel();
    _isSending = false;
    _stream.detach();
    _stream.clear();
    return Future.value();
  }

  Future<void> stopStreaming() {
    if (_isOpeningConversation) return Future.value();
    return stopConversationStream(
      chatService: _chatService,
      streamController: _stream,
      recoveryController: _recovery,
      conversationId: _currentConversation?.id,
      setIsSending: (sending) => _isSending = sending,
      bumpActionEpoch: () => _actionEpoch++,
      upsertIntoList: _upsertIntoList,
      notifySafely: _notifySafely,
    );
  }

  void _upsertIntoList(ChatMessage message) {
    _messages = upsertMessageInList(_messages, message);
  }

  void _applyToolExecution(Map<String, dynamic>? execution) {
    final updated = applyToolExecutionToMessages(_messages, execution);
    if (updated == null) return;
    _messages = updated;
    _liveness.noteSignal();
    _notifySafely();
  }

  int _actionEpoch = 0;

  @visibleForTesting
  Future<bool> reloadCurrentConversationForTest() =>
      _reloadCurrentConversation();

  Future<bool> _reloadCurrentConversation() {
    final id = _currentConversation?.id;
    if (id == null) return Future.value(false);
    return reloadConversationWindow(
      chatService: _chatService,
      starController: _stars,
      recoveryController: _recovery,
      conversationId: id,
      epoch: _actionEpoch,
      currentActionEpoch: () => _actionEpoch,
      currentConversationId: () => _currentConversation?.id,
      currentMessageCount: _messages.length,
      messageWindow: _messageWindow,
      maxMessageLimit: _maxMessageLimit,
      onReloaded: (conversation, hydrated) {
        _currentConversation = conversation;
        _messages = hydrated;
      },
      notifySafely: _notifySafely,
    );
  }

  void _scheduleTitleRefresh() => _titleRefresh.schedule(
    shouldSkip: () => _disposed || _isSending,
    conversationList: conversationList,
    currentConversation: () => _currentConversation,
    onTitleChanged: (updated) {
      _currentConversation = updated;
      _notifySafely();
    },
  );

  void clearError() {
    _clearError();
    if (conversationList.error != null) {
      conversationList.clearError();
    }
    _notifySafely();
  }

  @override
  void dispose() {
    _disposed = true;
    _stream.dispose();
    _recovery.dispose();
    _liveness.dispose();
    _titleRefresh.dispose();
    panel.dispose();
    conversationList.dispose();
    super.dispose();
  }
}
