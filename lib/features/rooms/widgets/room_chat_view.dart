import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:garbanzo_ai/core/auth_service.dart';
import 'package:garbanzo_ai/core/log.dart';
import 'package:garbanzo_ai/core/mute_util.dart';
import 'package:garbanzo_ai/core/reading_column.dart';
import 'package:garbanzo_ai/core/smart_scroll_controller.dart';
import 'package:garbanzo_ai/core/widgets/fade_slide_in.dart';
import 'package:garbanzo_ai/core/widgets/mute_sheet.dart';
import 'package:garbanzo_ai/core/widgets/skeleton.dart';
import 'package:garbanzo_ai/features/chat/models/chat_attachment.dart';
import 'package:garbanzo_ai/features/chat/services/clipboard_image_reader.dart';
import 'package:garbanzo_ai/features/chat/widgets/input/attach_menu_button.dart';
import 'package:garbanzo_ai/features/chat/widgets/input/attachment_preview.dart';
import 'package:garbanzo_ai/features/chat/widgets/input/file_picker_helper.dart';
import 'package:garbanzo_ai/features/chat/widgets/input/message_composer.dart';
import 'package:garbanzo_ai/features/chat/widgets/input/pulsing_dot.dart';
import 'package:garbanzo_ai/features/chat/widgets/input/voice_recording_helper.dart';
import 'package:garbanzo_ai/features/mentions/models/mention_candidate.dart';
import 'package:garbanzo_ai/features/mentions/models/mention_sources.dart';
import 'package:garbanzo_ai/features/mentions/widgets/mention_autocomplete.dart';
import 'package:garbanzo_ai/features/mentions/widgets/mention_text_controller.dart';
import 'package:garbanzo_ai/features/rooms/models/room_models.dart';
import 'package:garbanzo_ai/features/rooms/providers/room_provider.dart';
import 'package:garbanzo_ai/features/rooms/widgets/room_connection_banner.dart';
import 'package:garbanzo_ai/features/rooms/widgets/room_members_agents_panel.dart';
import 'package:garbanzo_ai/features/rooms/widgets/room_message_bubble.dart';
import 'package:garbanzo_ai/l10n/gen/app_localizations.dart';

/// Room chat rendered inside the main chat shell's content pane — the shell
/// keeps its sidebar, so switching between chats and rooms never leaves the
/// page.
///
/// Reads the app-level [RoomProvider]; opens the room's socket on mount,
/// follows [roomId] changes, and closes the socket when disposed (unless a
/// newer view has already taken the connection over).
class RoomChatView extends StatefulWidget {
  const RoomChatView({
    super.key,
    required this.roomId,
    required this.onOpenSettings,
    this.onOpenDrawer,
  });

  final String roomId;

  /// Opens the settings end-drawer (owned by the shell's Scaffold).
  final VoidCallback onOpenSettings;

  /// Narrow layouts only: opens the chats/rooms drawer.
  final VoidCallback? onOpenDrawer;

  @override
  State<RoomChatView> createState() => _RoomChatViewState();
}

class _RoomChatViewState extends State<RoomChatView>
    with WidgetsBindingObserver {
  final _scroll = SmartScrollController();
  final List<ChatAttachment> _attachments = [];
  final _composerController = MentionTextController(triggers: {'@'});
  final _composerFocus = FocusNode();
  final VoiceRecordingHelper _voiceHelper = VoiceRecordingHelper();
  bool _isRecording = false;
  bool _isPostingAudio = false;
  int _recordingDuration = 0;
  Timer? _recordingTimer;
  RoomProvider? _providerRef;

  /// Monotonic mount counter: a disposed view must never close a socket a
  /// newer view (re)opened. Only one RoomChatView exists at a time.
  static int _mountCounter = 0;
  late final int _mountId;

  @override
  void initState() {
    super.initState();
    _mountId = ++_mountCounter;
    _scroll.attach();
    WidgetsBinding.instance.addObserver(this);
    // openRoom notifies listeners, so it can't run synchronously here (we're
    // mid-build and the sidebar watches the same provider).
    final provider = context.read<RoomProvider>();
    if (provider.currentRoom?.id != widget.roomId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) provider.openRoom(widget.roomId);
      });
    }
  }

  @override
  void didUpdateWidget(covariant RoomChatView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.roomId != widget.roomId) {
      final provider = context.read<RoomProvider>();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) provider.openRoom(widget.roomId);
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Follow the live streaming bubble as it grows. Agent chunk updates flow
    // through the ValueNotifier (not notifyListeners), so the scroll-follow
    // needs its own listener.
    final provider = context.read<RoomProvider>();
    if (!identical(provider, _providerRef)) {
      _providerRef?.streamingMessage.removeListener(_onStreamingUpdate);
      _providerRef = provider;
      provider.streamingMessage.addListener(_onStreamingUpdate);
    }
  }

  @override
  void didChangeMetrics() {
    // Keep the newest messages visible while the on-screen keyboard opens.
    _scroll.handleKeyboardInset(View.of(context).viewInsets.bottom);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final provider = _providerRef;
    if (provider == null) return;
    switch (state) {
      case AppLifecycleState.resumed:
        provider.resumeConnection();
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        provider.suspendConnection();
      case AppLifecycleState.inactive:
        // Notification shade, app switcher, and brief OS interruptions should
        // not churn a healthy socket. A real background transition follows.
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _providerRef?.streamingMessage.removeListener(_onStreamingUpdate);
    _composerController.dispose();
    _composerFocus.dispose();
    _recordingTimer?.cancel();
    _voiceHelper.dispose();
    _scroll.dispose();
    final provider = _providerRef;
    final roomId = widget.roomId;
    // Deferred so leaveRoom's notifyListeners can't fire mid-teardown, and
    // guarded so a swap to another room (whose openRoom is in flight) or a
    // newer mount never gets its socket closed from under it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_mountCounter == _mountId && provider?.currentRoom?.id == roomId) {
        provider?.leaveRoom();
      }
    });
    super.dispose();
  }

  /// Streaming tick: hand the update to the shared smart-scroll helper, which
  /// chases the growing bubble until its top can reach the viewport top, then
  /// pins it there once and releases the scroll to the user.
  void _onStreamingUpdate() {
    _scroll.handleStreamingTick(_providerRef?.streamingMessageId);
  }

  Future<void> _toggleAudioNote() async {
    if (_isRecording) {
      await _stopAudioNote();
    } else {
      await _startAudioNote();
    }
  }

  Future<void> _startAudioNote() async {
    try {
      await _voiceHelper.startRecording();
    } on VoiceRecordingException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
      return;
    }
    if (!mounted) return;
    setState(() {
      _isRecording = true;
      _recordingDuration = 0;
    });
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_isRecording) return;
      setState(() => _recordingDuration++);
      if (_recordingDuration >= 120) unawaited(_stopAudioNote());
    });
  }

  Future<void> _stopAudioNote() async {
    if (!_isRecording) return;
    _recordingTimer?.cancel();
    _recordingTimer = null;
    setState(() {
      _isRecording = false;
      _isPostingAudio = true;
    });
    try {
      final recording = await _voiceHelper.stopRecording();
      if (recording == null || !mounted) return;
      await context.read<RoomProvider>().sendAudioNote(
        recording.bytes,
        filename: recording.filename,
      );
    } catch (error) {
      logDebug('Room audio note failed: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.messageAudioNoteSendFailed,
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isPostingAudio = false);
    }
  }

  String _formatRecordingDuration(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  /// Stage images pasted into the composer (Ctrl/Cmd+V), through the same
  /// validation the attach button uses — so size fitting, duplicate names and
  /// oversized rejections behave identically whichever way an image arrives.
  Future<void> _stagePastedImages(List<ClipboardImage> images) async {
    final result = await FilePickerHelper.validate(
      files: images,
      existingNames: _attachments.map((a) => a.name).toSet(),
    );
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    for (final error in result.validationErrors) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
    if (result.rejected.isNotEmpty) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.messageFilesTooLarge(result.rejected.join('\n'))),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
    if (result.added.isNotEmpty) {
      setState(() => _attachments.addAll(result.added));
    }
  }

  /// `@` candidates for the composer: `@all`, then members and agents of
  /// the open room. Evaluated on each keystroke so it tracks live room
  /// state (agents added mid-session, etc.).
  List<MentionCandidate> _mentionCandidates() {
    final room = _providerRef?.currentRoom;
    if (room == null) return const [];
    return [
      MentionCandidate(
        kind: MentionKind.member,
        id: 'all',
        label: AppLocalizations.of(context)!.labelAllLowercase,
        sublabel: 'Everyone and all agents',
        insertText: '@all',
      ),
      ...roomMentionCandidates(room),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RoomProvider>();
    final room = provider.currentRoom;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final me = AuthService.instance.cachedUser?.email;
    final messages = provider.messages;

    final lastSenderIsMe =
        messages.isNotEmpty && messages.last.senderUserId == me;
    _scroll.handleStructural(
      itemCount: messages.length,
      containerId: room?.id,
      forceFollow: lastSenderIsMe,
    );

    final body = room == null && provider.error == null
        ? const SkeletonList(showAvatar: true, itemCount: 6)
        : Column(
            children: [
              if (provider.error != null)
                _ErrorBanner(
                  message: provider.error!,
                  onDismiss: () => provider.openRoom(widget.roomId),
                ),
              RoomConnectionBanner(
                state: provider.connectionState,
                backOnline: provider.backOnline,
                onRetry: provider.retryConnection,
              ),
              Expanded(
                child: messages.isEmpty
                    ? _EmptyState(room: room)
                    : Stack(
                        children: [
                          _buildMessageList(provider, room, me),
                          Positioned(
                            right: 16,
                            bottom: 12,
                            child: ValueListenableBuilder<bool>(
                              valueListenable: _scroll.showJumpToBottom,
                              builder: (context, show, _) => AnimatedSwitcher(
                                duration: const Duration(milliseconds: 150),
                                child: show
                                    ? FloatingActionButton.small(
                                        heroTag: 'room_jump_to_bottom',
                                        tooltip: AppLocalizations.of(
                                          context,
                                        )!.jumpToLatestMessage,
                                        onPressed: () => _scroll.resumeFollow(),
                                        child: const Icon(
                                          Icons.keyboard_arrow_down,
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
              _TypingStrip(typingUsers: provider.typingUsers, room: room),
              MentionAutocomplete(
                controller: _composerController,
                focusNode: _composerFocus,
                sources: {'@': _mentionCandidates},
                child: MessageComposer(
                  controller: _composerController,
                  focusNode: _composerFocus,
                  enabled: provider.canPost,
                  hintText: AppLocalizations.of(
                    context,
                  )!.hintMessageTheRoomUseAgentnameOr,
                  onSend: (text) {
                    provider.sendMessage(
                      text,
                      attachments: List.of(_attachments),
                    );
                    setState(() => _attachments.clear());
                  },
                  onChanged: provider.handleComposerChanged,
                  onBlur: provider.handleComposerBlur,
                  onPasteImage: (images) =>
                      unawaited(_stagePastedImages(images)),
                  hasExtraContent: _attachments.isNotEmpty,
                  above: _attachments.isEmpty
                      ? null
                      : AttachmentPreviewBar(
                          attachments: _attachments,
                          onRemove: (i) =>
                              setState(() => _attachments.removeAt(i)),
                          colorScheme: colorScheme,
                          textTheme: theme.textTheme,
                        ),
                  leading: AttachMenuButton(
                    buttonKey: const ValueKey('room_attach_button'),
                    enabled:
                        provider.canPost && !_isRecording && !_isPostingAudio,
                    existingNames: () =>
                        _attachments.map((a) => a.name).toSet(),
                    onAdded: (added) =>
                        setState(() => _attachments.addAll(added)),
                  ),
                  overlay: !_isRecording
                      ? null
                      : Container(
                          decoration: BoxDecoration(
                            color: colorScheme.errorContainer.withValues(
                              alpha: 0.9,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              PulsingDot(color: colorScheme.error),
                              const SizedBox(width: 6),
                              Text(
                                AppLocalizations.of(context)!.messageRecording(
                                  _formatRecordingDuration(_recordingDuration),
                                ),
                              ),
                            ],
                          ),
                        ),
                  idleTrailingBuilder: (_) => _isPostingAudio
                      ? const SizedBox.square(
                          dimension: 40,
                          child: Padding(
                            padding: EdgeInsets.all(8),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : IconButton(
                          key: const ValueKey('room_audio_note_button'),
                          onPressed: provider.canPost ? _toggleAudioNote : null,
                          tooltip: _isRecording
                              ? AppLocalizations.of(context)!.labelStopRecording
                              : AppLocalizations.of(
                                  context,
                                )!.labelRecordAudioNote,
                          icon: Icon(_isRecording ? Icons.stop : Icons.mic),
                          color: _isRecording ? colorScheme.error : null,
                        ),
                ),
              ),
            ],
          );

    return Column(
      children: [
        AppBar(
          automaticallyImplyLeading: false,
          leading: widget.onOpenDrawer == null
              ? null
              : IconButton(
                  tooltip: 'Open chats and rooms',
                  icon: const Icon(Icons.menu),
                  onPressed: widget.onOpenDrawer,
                ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                room?.name ?? 'Loading…',
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
              if (room != null)
                Text(
                  _subtitleForRoom(room, provider.onlineUsers.length),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          actions: [
            Builder(
              builder: (buttonContext) {
                final muted = room?.isMuted ?? false;
                return IconButton(
                  key: const ValueKey('room_mute_button'),
                  tooltip: muted
                      ? muteStatusLabel(room?.mutedUntil)
                      : 'Mute notifications',
                  icon: Icon(
                    muted
                        ? Icons.notifications_off
                        : Icons.notifications_none_outlined,
                  ),
                  onPressed: room == null
                      ? null
                      : () => _showMuteSheet(buttonContext, provider, room),
                );
              },
            ),
            IconButton(
              tooltip: 'Members & agents',
              icon: const Icon(Icons.group_outlined),
              onPressed: room == null ? null : () => _showPanel(context),
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              tooltip: AppLocalizations.of(context)!.settings,
              onPressed: widget.onOpenSettings,
            ),
            const SizedBox(width: 8),
          ],
        ),
        Expanded(child: body),
      ],
    );
  }

  Widget _buildMessageList(RoomProvider provider, Room? room, String? me) {
    final messages = provider.messages;
    return ListView.builder(
      controller: _scroll.controller,
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemCount: messages.length,
      itemBuilder: (_, i) {
        final m = messages[i];

        Widget bubble(RoomMessage msg, {required bool isStreaming}) =>
            FadeSlideIn(
              child: ReadingColumn(
                child: RoomMessageBubble(
                  message: msg,
                  room: room,
                  currentUserEmail: me,
                  isStreaming: isStreaming,
                ),
              ),
            );

        // The in-flight agent bubble subscribes to the streaming channel
        // directly, so per-chunk updates repaint only this one widget instead
        // of the whole list. The anchor key lets the smart scroll helper
        // locate the bubble to chase/pin it while streaming.
        if (m.id == provider.streamingMessageId) {
          return KeyedSubtree(
            key: _scroll.streamAnchorKey,
            child: ValueListenableBuilder<RoomMessage?>(
              valueListenable: provider.streamingMessage,
              builder: (context, live, _) => bubble(
                live != null && live.id == m.id ? live : m,
                isStreaming: true,
              ),
            ),
          );
        }
        return bubble(m, isStreaming: false);
      },
    );
  }

  String _subtitleForRoom(Room room, int onlineCount) {
    final memberWord = room.memberCount == 1 ? 'member' : 'members';
    final agentWord = room.agentCount == 1 ? 'agent' : 'agents';
    final base =
        '${room.memberCount} $memberWord · ${room.agentCount} $agentWord';
    if (onlineCount > 0) return '$base · $onlineCount online';
    return base;
  }

  Future<void> _showMuteSheet(
    BuildContext context,
    RoomProvider provider,
    Room room,
  ) async {
    final duration = await showMuteSheet(
      context: context,
      name: room.name,
      mutedUntil: room.mutedUntil,
    );
    if (duration != null) await provider.setMute(room.id, duration);
  }

  void _showPanel(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const RoomMembersAgentsPanel(),
    );
  }
}

/// "X is typing…" strip rendered just above the composer.
class _TypingStrip extends StatelessWidget {
  const _TypingStrip({required this.typingUsers, required this.room});

  final List<String> typingUsers;
  final Room? room;

  String _label() {
    final names = typingUsers.map(_displayName).toList();
    if (names.isEmpty) return '';
    if (names.length == 1) return '${names[0]} is typing…';
    if (names.length == 2) return '${names[0]} and ${names[1]} are typing…';
    return 'Several people are typing…';
  }

  String _displayName(String userId) {
    final members = room?.members ?? const [];
    for (final m in members) {
      if (m.userId == userId) return m.displayName;
    }
    return userId.contains('@') ? userId.split('@').first : userId;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final label = _label();
    return AnimatedSize(
      duration: const Duration(milliseconds: 150),
      alignment: Alignment.bottomCenter,
      child: label.isEmpty
          ? const SizedBox(width: double.infinity)
          : ReadingColumn(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
                child: Row(
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.room});
  final Room? room;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.forum_outlined,
              size: 64,
              color: cs.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Welcome to ${room?.name ?? 'this room'}',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              AppLocalizations.of(context)!.messageRoomEmptyHint,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onDismiss});
  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: cs.errorContainer,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Icon(Icons.error_outline, size: 18, color: cs.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: cs.onErrorContainer, fontSize: 13),
            ),
          ),
          IconButton(
            icon: Icon(Icons.refresh, size: 18, color: cs.onErrorContainer),
            tooltip: AppLocalizations.of(context)!.labelRetry,
            onPressed: onDismiss,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
