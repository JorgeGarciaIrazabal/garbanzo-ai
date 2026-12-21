# Architecture Reference

On-demand reference — read the section you need, not the whole file. For
package-local conventions see `backend/AGENTS.md`, `lib/AGENTS.md`,
`deploy/AGENTS.md`. Keep this file current: update the matching section when you
change layouts, flows, or services (see "Maintaining agent docs" in the root
`AGENTS.md`).

## Chat context and web research

`resolve_context_length` applies `min(model maximum, LLM_CONTEXT_WINDOW)`, with a
default server ceiling of 300,000 tokens for the complete context. The same
effective window drives Ollama `num_ctx`, summarization triggers and the usage
indicator. Smaller models retain their supported window.

The standalone `mcp_stdio_servers/web_search.py` reduces web payloads before
they reach MCP consumers, chat persistence or subsequent model calls. Search
returns at most five sources (three by default), deduplicated by URL, with
1,200 content characters each. Query-term ranking selects literal source
passages across the full returned text, weighting rare terms; it makes no
additional model call. Titles, source URLs, original character counts and
explicit truncation/match flags remain available. `web_fetch` accepts a query
for focused passages, or an offset for sequential retrieval; its default
content budget is 6,000 characters, capped at 12,000. Sequential retrieval keeps
ten links and a `next_offset` cursor. Provider errors propagate. The generic
`TOOL_RESULT_MAX_CHARS` cap remains a final guard for all other tool results.
Tool-result JSON preserves Unicode characters directly, avoiding escape expansion
that could otherwise discard a web page's continuation cursor at that guard.

## OpenCode runtime

Micro-apps and delegated workflows use the pinned `@opencode/cli@2.1.4`
runtime. `just opencode-install` replaces the legacy npm CLI; Docker installs
the same release. The shared process launcher rejects other binary versions,
binds the server to loopback and supplies a random backend-lifetime Basic auth
credential. Readiness checks authenticated `GET /api/info`, HTTP status and
the server version. Process-group cleanup and parent-death handling are shared.

`MicroappAgent` creates sessions with `POST /api/session`, subscribes to
`GET /api/event` and waits for `server.connected` before submitting a durable
inbox prompt to `/api/session/{id}/prompt`. Native events carry a `data` payload.
Only execution completion after delivery of this prompt's inbox item ends its
turn; stale events cannot prematurely complete a new request. Text/reasoning
deltas, terminal text, tool progress and execution failures map to the existing
Garbanzo chunks. SSE heartbeat comments keep the liveness signal active.
Cancellation uses `/api/session/{id}/interrupt`; interactive permission or form
requests fail visibly for unattended runs. `just opencode-smoke` exercises a
real pinned server against a local model stub, including active interruption.

Generated config uses native `providers`, ordered `permissions` and
`mcp.servers`. Project permission rules retain precedence; policy rules
independently cap MCP access to the conversation's allowance. Legacy project
permission/tool/MCP fields are translated when injected, while existing model
and provider settings are preserved. Invalid project JSON fails explicitly.
The V1 external-directory approval boundary is retained in V2, which otherwise
allows outside-directory access by default. Configuration follows the
[upstream migration guide](https://opencode.ai/v2/docs/migrate-v1/).

## Persistent virtual folders

`/folders` is a private file browser available through Settings pages, the
composer's attachment menu and attached-folder chips. Saved folders are attached
through **Attach photos or files** on desktop and mobile; their chips sit inside
the composer and refresh after AI turns or chat changes. Flutter uses
`features/folders/` services and page-local
state. Desktop/Android upload picked bytes with authenticated multipart requests;
downloads fetch bytes through Dio and use the shared `ExportDownloader` (desktop
Save As, mobile share/save). AI download results store resource IDs, rendered
as authenticated buttons rather than token-bearing URLs.

The `/chat` and `/chat/:conversationId` routes share a page key so creating the
first thread during attachment keeps the composer, typed draft and staged files
mounted. `ChatPage.didUpdateWidget` still binds changed conversation IDs.

`VirtualFolderService` persists folders, original file bytes and reusable chat
links in PostgreSQL. Ownership is checked for every operation and both sides of
each chat link. Quotas serialize on user/folder row locks; text updates require
the previous revision. File metadata does not load blobs. Binary documents are
read through `document_extraction.extract_isolated`; PDF/Office extraction is
read-only, while genuine UTF-8 text/source/CSV files support editing.
Duplicate uploads prompt for Replace, Keep both or Cancel. Replacement uses an
owner-scoped multipart content PUT with the selected revision. Keep both retries
creation with explicit copy intent; the server chooses the unique sibling path
under locks. Batch uploads refresh successful writes even when another file fails.

Folders store a bounded purpose/context description editable in the browser
or through the native tool's `update_folder` action. Partial metadata updates
preserve omitted fields. Descriptions accompany names in the attached-folder
manifest as untrusted user-authored context, with file contents read on demand.

The native `virtual_folders` tool discovers folders, attaches them to the current
chat, lists/reads paginated files, creates/edits text, and returns download
references. The backend supplies the current chat identity. Each turn includes
a bounded attached-folder manifest, with file contents loaded only on demand.
Tool results fit the configured model result budget without losing page cursors.
Tool-call announcements commit before folder mutations. On storage rollback,
chat rehydrates ORM state; the turn sink retains the originating epoch so its
error result and assistant reply stay with the original session.
Chat attachment chips refresh when generation ends; the browser reloads on open.
These folders are distinct from live desktop folders served through
`ClientToolBridge` and `delegate_workflow`.

## Automatic visual chat answers

Main chat advertises the presentation-only `render_ui` tool even when the
conversation disables data-changing tools. Known text-only models keep text
generation without tools; unknown capabilities retain the provider's normal
tool path. The model composes a bounded tree
of native components; simple answers remain text. Python validates the shared
`backend/app/schemas/visual_ui_catalog.json` catalog (also a Flutter asset).
The self-contained surface uses A2UI v0.9 through pinned GenUI 0.10.4 and
a2ui_core 0.1.1. The Flutter SDK is confined to `widgets/visual_answers/`;
providers and model calls stay on the existing FastAPI/SSE path.

The normal `tool_result` event and message metadata carry the validated
presentation without text truncation. Its readable summary is saved for future
conversation context, transcript exports, copying and speech (including auto-play
and Talk Mode). A batch consisting only of successful presentations completes the
turn without another model call or a duplicate prose answer. Response recovery
recognizes a saved visual result as a completed reply, and detached completion
notifications include its readable summary. Failed presentations
and mixed tool batches continue normally; successful visuals return a compact
acknowledgement to the current model iteration instead of refeeding their summary.
Models are instructed to gather evidence first and render the final answer alone,
including recommendations, caveats and sources within the surface.

No separate model call selects the presentation. The catalog includes layouts,
Markdown text with heading/caption styles and source links, cards, metrics, tables,
charts, timelines, checklists, forms, choices, comparison cards, key-value details,
callouts, progress indicators and expandable sections. Layout columns use the
surface's available width and text scale, including inside nested cards. Narrow
tables become labeled records with sorting and filtering; both table layouts
initially show ten rows with an explicit show-more control. Dense charts scroll
horizontally and pie labels use a wrapping legend. Forms use up to two columns.
Table filters, chart series selection, expansion and checklist edits are local.
Unsubmitted values are not synchronized between devices. Rooms do not advertise
this tool.

Forms and choices reference saved action IDs. The authenticated `ui-actions`
endpoint resolves the original tool-call message and its saved definition;
clients send field values, never a tool name or endpoint. Existing tool
permissions and argument schemas are checked again at submit. A labeled
Submit is the user's authorization, including for existing proposal tools.
The current server services apply room/style/workflow proposals; normal chat
proposal cards keep their existing flow. Follow-up actions atomically save
the contextual user message with the submission result, then start the existing
detached chat producer. Replays only return that saved message's identity;
clients never send another copy. Flutter observes the answer through its
existing response-recovery polling. Presentations from an older user turn or
primary-chat epoch cannot submit further actions.

Terminal follow-up error chunks and early generation exceptions become durable
assistant error messages, so response-recovery polling can display the failure
and stop rather than waiting indefinitely for a successful reply.

`ui_submissions` claims each `(message_id, action_id)` before execution. A
duplicate returns its saved status and result instead of repeating effects.
An interrupted execution can remain pending; failed or uncertain submissions
never retry automatically. Reloading or **Check submission status** reads the
durable record. Rendering, validation, and request failures remain visible.

## Stack

- **Backend:** FastAPI (async) + SQLAlchemy/AsyncPG + PostgreSQL (pgvector) + JWT auth
- **Frontend:** Flutter (web/desktop/Android) + Provider state management + Freezed data classes
- **Android share target:** `MainActivity` handles `ACTION_SEND` and
  `ACTION_SEND_MULTIPLE`, reads granted content URIs, and forwards files/text
  through `SharedContentService`; the chat composer validates and stages them.
- **Clipboard paste:** images copied to the system clipboard (screenshots) are
  read through `super_clipboard` by `ClipboardImageReader` and staged as
  attachments on Ctrl/Cmd+V in either composer; plain text paste is unchanged.
- **LLM:** Ollama (default) or OpenAI-compatible HTTP endpoints (e.g. local Gufo / llama-server / vLLM via `OpenAIProvider`) through a pluggable provider registry; Ollama also serves local embeddings (`nomic-embed-text`) and typed decision models (`tev1:0.8b` or `clef:cloud`)
- **Web Search (MCP):** Configurable `WEB_SEARCH_PROVIDER` (`ollama` hosted or self-hosted internal `searxng` container + SSRF-guarded direct HTTP fetch) with no silent fallback
- **TTS:** Kokoro (in-process for Talk Mode and legacy speech); Pocket TTS int8 (separate CPU worker for read-aloud)
- **STT:** Faster Whisper (in-process local by default; remote Docker fallback on port 8010)
- **Streaming:** Server-Sent Events (SSE) from backend to frontend
- **Push Notifications:** Firebase Cloud Messaging (FCM) via `fcm_service.py`
- **Scheduler:** APScheduler for daily memory extraction, hourly dirty-user topic consolidation, and user-defined scheduled actions
- **Knowledge Base:** pgvector-based semantic search (`nomic-embed-text` embeddings)
- **Rooms:** Multi-agent chat rooms with WebSocket transport (`rooms_ws.py`)

## Backend Layout (`backend/app/`)

```
core/          config.py (pydantic-settings), security.py (JWT/bcrypt),
               rate_limit.py (in-memory request throttling)
api/           chat_sse.py (shared SSE_HEADERS, detached chat_sse_stream framing,
               disconnect push helper),
               microapps_proxy.py (authenticated /micro-apps reverse proxy)
api/v1/        endpoints/
               auth.py, admin.py, chat.py, visual_ui.py, topics.py, folders.py,
               friends.py, shares.py, styles.py, reports.py, workflows.py,
               version.py, devices.py, health.py, knowledge_base.py, mcp.py,
               memories.py, microapps.py, notifications.py, rooms.py,
               rooms_ws.py, scheduled_actions.py, stt.py, system_prompts.py,
               tts.py, read_aloud.py, usage.py
               →  router.py
models/        SQLAlchemy ORM:
               User, Conversation, Message, UserMemory,
               SystemPromptTemplate, MCPServer, DeviceToken,
               Notification, NotificationPreferences, ScheduledAction,
               KnowledgeDocument, KnowledgeChunk, AvailableModel,
               Room, RoomMember, RoomAgent, RoomMessage
schemas/       Pydantic I/O: auth.py, user.py, chat.py, memory.py, admin.py,
               mcp.py, system_prompt.py, device.py, notification.py,
               scheduled_action.py, usage.py, room.py, knowledge_base.py,
               microapp.py, audio.py
services/      chat_service.py (turn orchestration + tool loop)
               chat_context.py (message history + memory/KB system prompt)
               chat_title.py (conversation auto-titling)
               conversation_turn_sink.py (persists a turn's messages)
               conversation_service.py, user_service.py
               llm_provider.py (abstract base + ProviderRegistry)
               ollama_provider.py (Ollama impl)
               openai_provider.py (OpenAI-compatible SSE/chat/vision/tools/per-request LoRA alias impl)
               stt_service.py, tts_service.py,
               read_aloud_text.py (Markdown-to-speech preparation),
               read_aloud_sessions.py (owned sessions, bounded synthesis/cache)
               memory_service.py, memory_extraction.py
               system_prompt_service.py, mcp_service.py
               knowledge_base_service.py, embedding_provider.py, document_parser.py
               document_text.py, document_extraction.py, document_extract_worker.py
               room_service.py, room_chat_service.py, room_connection_manager.py
               agent_turn.py (shared single-agent turn logic)
               scheduled_action_service.py, usage_service.py, token_counter.py
               model_management_service.py (admin model visibility)
               microapp_workspace.py, microapp_agent.py, microapp_chat_tool.py,
               microapp_registry.py (opencode-driven micro-apps workspace)
               native_tools.py (in-process chat tools: scheduled actions,
               memories, notifications, app_help, submit_report — no MCP
               server needed;
               plus proposal tools create_room / set_conversation_style /
               delegate_workflow that returns a validated proposal the
               frontend executes via REST. It is always advertised: folder
               mode snapshots a client folder; research mode starts in an
               empty server workdir. Leading /agent forces the proposal)
               app_help.py (keyword retrieval over app/docs/help/ guides
               for the app_help tool; parsed once, cached in memory)
               client_tool_bridge.py + client_file_extract.py (idea 17:
               on-demand client-served folder reads — read_file/list_files
               are delegated to the desktop client via a client_tool_request
               SSE chunk parked on ClientToolBridge until the client POSTs
               to /client-tool-result; client_file_extract turns the returned
               bytes into text (shared document readers + markitdown). The backend never
               reads the host filesystem — the folder lives only on the client)
                workflow_service.py + workflow_runner.py (idea 18: delegated
                opencode workflows. The originating user message's file
                attachments are copied into a reserved, diff-excluded input
                directory using Unicode-safe collision handling. Folder mode
                then uploads + git-baselines a client snapshot; research mode
                baselines the input-only workdir.
                workflow_runner seeds the conversation's allowed MCPs and
                reads its hard runtime ceiling and inactivity timeout directly
                from Settings (three hours and ten minutes by default), and
                spawns opencode as a DETACHED
                asyncio task — it outlives the request, so progress is
                persisted on WorkflowRun instead of streamed. On completion the
                summary is written back as an assistant message in the originating
                session epoch. The run ID stays in message metadata and is
                injected into provider-only system context for follow-up reads;
                completion text does not expose IDs or tool instructions.
                Serialization hides the exact legacy retrieval preamble too.
                Topic ingestion retains scope.originating_topic_id.
                workflow_outputs.py snapshots bounded immutable bytes into
                WorkflowArtifact before terminal status commits; research
                cleanup happens only after successful preservation. The native
                workflow_outputs tool reads owner-scoped reports and extracted
                file text in pages; REST serves exact downloadable bytes. Rich
                document extraction runs in the resource-limited
                document_extract_worker.py subprocess.
                Capture failures retain scratch files and report an error.
                Folder diffs
                are served for AUTO-APPLY; research skips diff/apply and serves
                the summary as markdown. An FCM push fires ONLY if nobody is
                watching — workflow_watchers reads the client's own ~1.5s
                polling as the "app is open" signal)
               opencode_config.py + opencode_process.py (shared opencode.json
               builder and subprocess lifecycle — setsid + PR_SET_PDEATHSIG,
               port picking, readiness probe — used by both micro-apps and
               delegated workflows)
               fcm_service.py, device_service.py, notification_service.py
               friendship_service.py, share_service.py, style_service.py,
               virtual_folder_service.py, visual_ui_service.py,
               transcript_export.py, error_reporting.py, geocoding.py,
               version_service.py, decision_service.py,
               image_utils.py (format-preserving image attachment resize/encoding)
db/            base.py, session.py (AsyncSession, init_db), migrations.py
topics/        Self-contained dynamic-context feature: ORM models and Pydantic
               schemas; topic API router; durable/realtime ingestion;
               decomposed semantic graph consolidation (reconciler, clusterer,
               pack builder, worker); hybrid GraphRAG context compiler
               (vector + FTS + 1-hop traversal + pre-warming); active-context
               mutations; scheduler job. `topics/AGENTS.md` records its safety
               and ownership invariants.
jobs/          extract_memories_job.py (daily at 2 AM; dedicated
               MEMORY_EXTRACTION_MODEL, deepseek-v4.1-flash:cloud by default)
               scheduled_action_job.py (user-defined cron/one-shot actions;
               SCHEDULED_ACTION_MODEL fallback, deepseek-v4.1-flash:cloud by default)
               microapps_sync_job.py (periodic git pull of micro-apps repo)
scheduler.py   APScheduler lifecycle + action registration
```

### Shared document extraction

`document_text.py` owns byte readers, public format extensions and readable-text
classification. XLSM workbooks use the same read-only cell reader as XLSX.
Workbook macros are not executed; formula cells use saved cached values rather
than recalculating formulas. `document_extraction.py` owns strict filename/bytes
parsing, archive/text limits (including XLSM) and subprocess execution.
Folders and workflow outputs map
`DocumentExtractionError` to their own errors. `document_extract_worker.py`
enforces a 25 MiB rich-document input limit, 1 GiB address-space limit and
30-second CPU limit; the parent times out at 60 seconds. Extraction preserves
stored bytes and raises for corruption or unsupported content. Client-served
known document formats use the same isolated parser off the API event loop and
return failed tool results when parsing fails. Known Office/HTML formats call
MarkItDown's public format-specific converters directly, avoiding Magika/ONNX
format detection and native thread creation inside the bounded worker. Plain
text and unknown-extension detection retain their existing decoding behavior. Folder storage, workflow
transfers and parser inputs share a 25 MiB file budget from the import-free
`app/file_limits.py`; aggregate storage/snapshot quotas remain independent.
Archive expansion is limited to 250 MiB and extracted text to 25 Mi characters;
model tool-result budgets apply separately.
The parser modules have no workflow, persistence or provider imports.
`app.services` has an import-free initializer; classes are imported from their
owning modules. Worker startup loads only document service modules, so its
resource limits are installed before the parser dependencies load. Provider
registration remains explicit in the application startup flow.

### Startup sequence (`main.py`)

1. `init_db()` — create missing tables + run SQL migrations
2. `_ensure_test_user()` — create test user (if `TEST_USER_EMAIL` + `TEST_USER_PASSWORD` configured)
3. `_promote_admin_emails()` — promote matching emails to `is_admin=True`
4. `seed_builtin_templates_task()` — seed built-in system prompt templates
4b. `_fail_stale_workflow_runs()` — mark `queued`/`running` workflow runs
   orphaned by the restart as `error` (their opencode died with the old
   process, so a polling client would wait on them forever)
5. `TTSService.start_loading()` — background, non-blocking
6. `STTService.start_loading()` — background, non-blocking (skips if `stt_mode=remote`)
7. `start_scheduler()` — APScheduler for memory extraction + scheduled actions
8. `init_firebase()` — FCM push notifications (no-op if credentials missing)

### Backend notes

- Serves Flutter web from `backend/web/` in production.
- All endpoints are under `/api/v1/`. Auth uses the `get_current_user` dependency
  that validates `Authorization: Bearer <token>`.
- Adding a new LLM provider: implement the `LLMProvider` ABC in `services/` and
  register it in `ProviderRegistry`.

## Frontend Layout (`lib/`)

```
main.dart            MaterialApp.router + _AppProviders(key: ValueKey(epoch)):
                     auth epoch wipes & recreates user-scoped providers on logout;
                     PushService.init() at startup; registers device on login
core/
  router.dart        GoRouter configuration refreshed via AuthState
  api_client.dart    Singleton HTTP client (Dio, validateStatus: (_) => true);
                     resolves base URL; stores JWT in SharedPreferences
  api_error.dart     ApiResponseException, apiErrorDetail (422-safe),
                     apiResponseError, expectStatus
  guarded_state.dart GuardedStateMixin (runGuarded, HTTP status mapping,
                     post-dispose notifyListeners guard)
  throttled_message_notifier.dart
                     ThrottledMessageNotifier<T> (80ms stream chunk coalescing
                     shared by ChatStreamController and RoomProvider)
  auth_state.dart    Auth session + epoch ChangeNotifier
  auth_service.dart  Login/register/logout + current user cache
  error_reporter.dart Client error telemetry reporter
  smart_scroll_controller.dart
                     Reader-friendly streaming follow + jump-to-bottom anchor
  responsive.dart    Breakpoint helpers for desktop / tablet / mobile UI
features/chat/
  models/            ChatMessage, Conversation, ChatAttachment, ModelInfo,
                     ChatResponseChunk, SystemPromptTemplate, SearchResult,
                     Style, ThinkingLevel, AgentLiveness
                     (Freezed + json_serializable)
  providers/         ChatProvider, ChatStreamController, AgentLivenessController,
                     ChatResponseRecoveryController, MessageStarController,
                     ConversationListController, ClientFolderController,
                     ModelProvider, SearchProvider, SystemPromptProvider,
                     StyleProvider, ReadAloudController,
                      WorkflowProvider (idea 18: drives delegated workflows —
                      optional folder walk/upload, polling, folder AUTO-APPLY,
                      and research markdown export. Folder diffs apply the
                      moment a run reaches `done` (no review gate —
                      Jorge: "let's just apply"; undo is a separate native
                      action, IDEAS.md idea 20). Idempotent per run, persisted
                      in SharedPreferences, so a reload or a card scrolling
                      back into view can't double-write. Lives above the
                      message list because a run outlasts its progress tile
                      scrolling out of view; restored proposal cards share
                      one hydration before deciding whether to auto-start, so
                      a completed run is never launched again after restart;
                      on completion it calls back into ChatProvider to reload
                      the conversation, so the summary the runner wrote
                      server-side actually appears. WorkflowCompletionNotice
                      hydrates runs independently of visible proposal tiles,
                      remains above the composer for terminal runs in the
                      current epoch, and opens the result in a dialog.
                      Explicit dismissals persist on the device.)
  services/          chat_service.dart (CRUD + SSE streaming),
                     audio_service.dart (STT/TTS), read_aloud_service.dart,
                     tts_audio_source.dart
                     (seekable temporary files on Android; in-memory sources
                     elsewhere), style_service.dart,
                     folder_reader.dart / folder_writer.dart (facades that
                     conditionally export a dart:io impl or a throwing web
                     stub — the folder only exists on desktop clients),
                     workflow_service.dart (delegated-workflow REST),
                     workflow_output_downloader.dart (desktop Save As;
                     web/mobile share/download)
  utils/             text_cleaner.dart (strips markdown/emojis before TTS)
  talk/              Talk Mode — full-screen hands-free voice call over
                     ChatProvider: talk_mode_page.dart, talk_mode_controller.dart
                     (auto-starting state machine + call loop + voice barge-in +
                     language routing: an in-call pin or sole preferred language
                     forces STT, then the resolved language selects the TTS voice),
                     talk_vad.dart
                     (energy VAD), talk_barge_in.dart (talk-over-the-AI detector:
                     margin + absolute gate + echo-adaptive floor; sensitivity is
                     a Voice setting), talk_recorder.dart (Linux PCM or Android
                     VOICE_COMMUNICATION PCM; RMS VAD over the captured samples;
                     capability-gated AEC), talk_tts_queue.dart
                     (sentence-streamed MP3 playback)
  widgets/           ChatPage (route↔provider URL sync + room host; silently
                     reconciles the conversation list and open idle chat every
                     10s while foregrounded, plus once on app resume),
                     ChatTranscriptView, ChatDropZone, ResizableMicroAppPane,
                     ChatInputWidget, ChatMessageWidget, ChatSidebar,
                     StylePicker + styles/ (StylePickerPanel, StyleCardsSegment,
                     StyleCustomizeControls, StyleEditor),
                     SearchWidget, SearchResultsWidget, SystemPromptBanner,
                     SystemPromptEditorDialog, ContextWindowIndicator,
                     ContextSummaryWidget, TopicBanner, EmptyChatState,
                     ImageViewer, MermaidDiagram, MarkdownWidget,
                     message/ ThinkingContent, BranchButton, EditButton,
                     RegenerateButton, SpeakButton, CopyButton,
                     MessageMetadata, MessageContent, AttachmentDisplay
features/topics/
  models/            TopicNode, ActiveContext, TopicSwitchResponse (@immutable DTOs)
  providers/         TopicDiscoveryProvider, ActiveContextProvider
  services/          topic_service.dart, active_context_service.dart
  widgets/           TopicLanding, TopicContextEmptyState, TopicGreetingCard,
                     ActiveContextPanel, ContextTopicSection, ContextTree,
                     TopicArchivesDialog
features/folders/
  models/            SharedFolder (@immutable DTOs)
  pages/             FoldersPage
  services/          folders_service.dart
  widgets/           ChatFolderAttachments, FolderDownloadButton, FolderTextDialog
features/reports/
  models/            UserReport (@immutable DTOs)
  services/          reports_service.dart
  widgets/           SubmitReportDialog
features/memory/
  providers/         MemoryProvider
  pages/             MemoryPage (CRUD UI for user memories)
features/settings/
  pages/             SettingsPage (/settings — authoritative full app settings)
  providers/         SettingsProvider (voice, theme, locale, auto-play toggles),
                     UpdateProvider (Linux/Windows/Android auto-update state)
  services/          update_service.dart (version check), update_installer.dart
                     (desktop staged swap/relaunch; Android PackageInstaller),
                     user_mcp_service.dart
  widgets/           SettingsDrawer (compact quick menu: This conversation,
                     Pages, 1-tap theme toggle, Open full settings),
                     VoiceSettingsTiles (shared Voice & Talk Mode controls)
features/knowledge_base/
  pages/             KnowledgeBasePage
  providers/         KnowledgeBaseProvider
  services/          knowledge_base_service.dart
features/notifications/
  pages/             NotificationsPage
  providers/         NotificationProvider
  services/          notification_api_service.dart, push_service.dart
  models/            AppNotification
features/friends/
  pages/             FriendsPage (send/accept/decline requests, remove
                     friends, incoming shares — accept/decline)
  providers/         FriendsProvider (also holds incomingShares +
                     shareItem/acceptShare/declineShare)
  services/          friends_service.dart, shares_service.dart
  models/            Friend, FriendRequest, FriendsList, SharedItem
  widgets/           FriendPickerField (chips + suggestions; used by rooms
                     create/invite dialogs, raw-email fallback),
                     ShareWithFriendDialog (pick a friend to share a
                     style/prompt template with; wired into the style
                     picker and the prompt template editor)
features/mentions/
  models/            MentionCandidate, mention_sources (pure client-side
                     candidate builders + filter for @/// # autocomplete;
                     no backend endpoint — lists are small, fetch-and-filter),
                     mention_query (trigger scan at cursor + token insertion),
                     mention_markdown (bolds @tokens for bubble rendering)
  widgets/           MentionAutocomplete (wraps a composer; suggestion panel
                     anchored above it — not the cursor — with ↑↓⏎/Esc/tap),
                     MentionTextController (renders @/#// tokens styled)
features/usage/
  pages/             UsagePage
  providers/         UsageProvider
  services/          usage_service.dart
  models/            UsageSummary
features/rooms/
  providers/         RoomProvider
  services/          room_service.dart, room_socket_service.dart (WebSocket)
  models/            RoomModels
  widgets/           RoomChatView (hosted inside ChatPage at /rooms/:roomId),
                     RoomsListView, CreateRoomDialog, AddAgentDialog,
                     RoomMessageBubble, RoomAudioNotePlayer
features/admin/
  pages/             AdminPage
  providers/         AdminProvider
  services/          admin_service.dart
  models/            AdminUser, MCPServer
  widgets/           UsersTab, MCPServersTab, MCPServerDialog
features/tools/
  pages/             SkillsLibraryPage
  providers/         ToolProvider
  models/            MCPTool
features/scheduled_actions/
  pages/             ScheduledActionsPage
  providers/         ScheduledActionsProvider
  services/          scheduled_actions_api_service.dart
  models/            ScheduledAction
features/microapps/
  providers/         MicroappPanelController
  services/          microapp_service.dart
  models/            MicroApp
  widgets/           MicroAppPanel, MicroAppView (native/web conditional impls)
pages/               LoginPage (/login — toggles between sign-in and register)
```

## Chat Message Flow

1. `ChatProvider.sendMessage()` optimistically adds the user message, then calls `ChatService.streamChatResponse()`
2. `ChatService` POSTs to `/api/v1/chat/conversations/{id}/chat` with `Accept: text/event-stream`; Talk Mode also sends its `AppLocalizations`-resolved `talk_mode_instruction`
3. Backend `ChatService` builds history, appends Talk instruction to system context only, calls `LLMProvider.stream_chat()`, yields SSE. Primary chats run `TopicContextCompiler` first: bounded hybrid pgvector cosine similarity + full-text retrieval, hierarchy traversal, 1-hop expansion along `TopicRelation` and causal superseding links, curated assertions, and explicit pins under the token budget. Selecting a parent makes all descendants eligible; selecting a child keeps every ancestor eligible during query reranking. A valid pack supplies the curated ordering; newer grounded assertions form the live delta. Raw topic messages are a bounded cold-topic fallback only when no eligible assertion exists. The compiler applies one ownership, deletion, validity, evidence, and exclusion policy to every source and fails visibly if PostgreSQL vector/FTS execution breaks. Hourly `TopicConsolidationService` drains the durable queue and builds one fair user-level manifest governed by a 128,000-character evidence budget, with a separate 256-candidate-per-topic database scan ceiling. It then calls `TopicSemanticCurator` once per user to rename nodes, link hierarchy (≤3 levels), merge duplicates, and synthesize concise assertions across that evidence. Strict JSON/ownership/grounding/hierarchy validation gates writes; materializer promotes packs atomically. Threads/regenerate/edit/tool loops use `ChatContextBuilder`. Image turns return `unsupported_image_input` without Ollama; Flutter shows amber warning. `ModelProvider` prefers GLM 5.3 Flash vs Kimi K3.1 Pro; `ChatProvider` PATCHes model and retries via edit stream.
4. **Chunk types:**
   - `chunk` — text content
   - `thinking` — reasoning / thought blocks
   - `tool_call` — MCP tool invocation requested by the assistant
   - `tool_result` — result returned from an MCP tool call
   - `action_proposal` — structured proposal from a proposal tool
     (create_room / set_conversation_style); the client renders a
     Confirm/Cancel card from the tool_result message meta (which persists),
     and on confirm executes via its normal REST services
   - `done` — terminal event with metadata
   - `error` — failure metadata
   - `topic_update` — primary topic payload under `metadata.topic_update`
   - `context_preparing` — primary context is using a safe live fallback while
     a pack is unavailable, under `metadata.context_preparing`
   - `context_update` — primary context counts, pack watermark, freshness, and
     fallback state under `metadata.context_update`
   All three topic/context events use `schema_version: 1` and are metadata-only
   frames emitted before the first answer token. Their event-specific payload
   is nested under the matching metadata key; legacy threads never receive
   these events. The terminal `done` metadata includes `context_snapshot` for
   the primary turn (selected source IDs, reasons, scores, token totals, and
   the valid-pack watermark).
5. `ChatProvider` accumulates content, upserts the assistant message live, and
   groups tool events into a high-level activity card. The card maps grounded
   actions to user-facing milestones (researching, reviewing files, updating
   code, validating), while raw inputs/results stay behind **Technical
   details**. Micro-app agent reasoning is not forwarded into the parent
   assistant stream. The provider reloads the conversation on `done`.
6. **Regenerate** — `POST /chat/conversations/{id}/messages/{mid}/regenerate` re-streams the last assistant message
7. **Edit** — `POST /chat/conversations/{id}/messages/{mid}/edit` updates a user message and truncates all later messages, then re-streams
8. **Branch** — `POST /chat/conversations/{id}/messages/{mid}/branch` creates a new conversation from a given message ID

### Windowed message loading (B-03)

A conversation's full history used to be fetched and re-parsed on every load
and after every single turn — slow for long-running conversations. Now:

- `ChatProvider.loadConversation()` requests only the most recent 60
  messages via `GET /conversations/{id}?message_limit=N`, which returns
  `has_more_messages` alongside the window.
- Scrolling to the top of the message list
  (`_maybeLoadOlderMessages` in `chat_page.dart`) pages earlier messages in
  via `GET /conversations/{id}/messages?before=<oldest loaded id>`,
  prepending them and compensating the scroll offset so the view doesn't jump.
- Streaming auto-scroll is handled by `SmartScrollController`
  (`lib/core/smart_scroll_controller.dart`), shared by the chat page and the
  rooms view. It never chases the growing text: at stream start it pins the
  answer's top to the viewport top and holds it there until the stream ends,
  so the reader's position is constant (tool messages inserted mid-answer are
  absorbed by the same pin). Any user scroll-up cancels the pin for the rest
  of the stream. The jump-to-bottom pill rides the stream's tail (opt-in
  bottom-chase) until the user scrolls away. Non-streaming rules are
  unchanged: jump on container switch, follow new messages only when the
  user just sent one or is near the bottom.
- The post-turn reload (`_reloadCurrentConversation`, runs in the stream's
  `onDone`) requests `max(60, however many messages are already displayed)`
  instead of the entire history — cheap for an active conversation, and
  never truncates history the user already scrolled up to see.
- Internal server-side callers that need the full history (regenerate,
  edit, branch, context building) are unaffected — they keep using
  `ConversationService.get(..., include_messages=True)` directly; only the
  read-only `GET /conversations/{id}` REST endpoint is windowed.
- Pagination orders by `Message.seq` (see `docs/database.md`), not
  `created_at`, since rows from the same DB transaction can share a
  timestamp.

### Topic thread creation and legacy switching

The app starts topics with `mode:start` on the topic-switch endpoint. The
orchestration locks the owned source, resolves an owned/suggested/free-text topic,
creates an independent non-primary conversation with inherited settings and
optional eligible pins, and materializes its baseline context in one transaction.
The new conversation ID is recorded under the source's idempotency key. Original
threads keep their messages and context; every successful fresh start appears in
Threads and has a normal `/chat/{id}` link. Topic context read/mutation, pinning,
and combine operations work on these threads. Their own full history and normal
rolling summary remain available alongside compiled topic context.

The current legacy primary is accessible in the topic conversation history.
Closed archived epochs can be resumed explicitly: the server validates ownership,
locks the archive and source, rejects active writers/current epochs, and moves
original message rows into a topic thread while retaining message/evidence IDs.
It updates message-ingestion and completed-workflow conversation references and
stores the new thread ID in the archive payload. Repeated resume opens the same
thread, and archive readers follow the mapping. There is no automatic data migration.
Workflow completion locks its source and refreshes the run's destination before
saving its summary, so a concurrent archive resume cannot leave a late summary
behind in the old primary conversation.

Client navigation detaches UI updates without cancelling the server's
producer; a background SSE consumer still serves client folder tools until completion; the Stop button remains explicit cancellation. Conversation load guards
ignore superseded results, and active-context loads/events/mutations are bound to
the displayed conversation so versions from another thread cannot overwrite it.

The compatibility `mode:switch` flow remains available for old primary sessions:

`POST /api/v1/chat/conversations/{id}/topics/switch` is the primary-chat
topic change action. It runs server-side as a single orchestration:

1. Lock the primary conversation and check the required idempotency key. A
   committed response is replayed verbatim after response loss; the same key
   cannot describe a different request.
2. Optionally record a small archive index for the old topic and session epoch.
   Messages stay in their original rows and retain their evidence links.
3. Advance `session_epoch` and `context_version` once, clear dynamic context,
   and retain only explicit pins when `retain_pinned` is true.
4. Resolve and attach the owned target topic, then materialize the compiler's
   bounded, query-independent baseline from the validated curated pack, live
   assertions, and explicit pins. A topic with no eligible assertion can use a
   bounded raw-evidence fallback while consolidation is preparing. This happens
   inside the same context-version boundary so the
   empty-session preview and token meter are accurate before the first turn.
5. The target stays dirty for the lease-protected consolidation worker; no
   curator/model call runs in the HTTP request. Return its authoritative
   readiness with the committed result. The first user query may rerank the
   baseline using lexical and semantic relevance.

`mode: "combine"` uses the same endpoint and idempotency contract, adds the
topic relation, and keeps the current session epoch.

Archived epochs remain readable until explicitly resumed into a normal thread. The archive detail endpoint resolves messages
from the original conversation and exact stored epoch, pages backward by message
sequence, and checks archive/topic ownership without changing active chat state.

**Frontend coordination** — `TopicDiscoveryProvider.switchTopic()` calls
the endpoint and applies its authoritative topic. `ChatProvider.applyTopicSwitch()`
opens and adds a new response conversation ID to Threads, with stream detachment
and guarded history loading. Same-ID legacy switches retain the session-clearing
path before listeners refresh active context. Late chunks and reloads from the
old action are ignored. `ActiveContextProvider.resetFromServer()` replaces the
local context snapshot; retained pins are returned as `retained_items`. The
active-context panel lists topic threads and archived sessions; ordinary entries
reopen directly, while archived paged messages offer Continue conversation. Submitting from the Topics landing
without a selected topic creates a regular thread and carries the complete first
turn, including attachment-only turns; selecting a topic creates an independent thread with preloaded topic context.
Desktop and mobile navigation contain only Threads and Rooms. Every New
conversation action opens the topic picker using the same page callback;
the composer contains only controls for the current conversation. The primary
conversation remains an internal source for topic creation and legacy history.

All active-context mutations and topic pin changes lock their conversation row
and require its current `context_version`. This serializes concurrent changes,
so a stale mutation returns the authoritative version instead of crossing a
session boundary.

## SSE Streaming Protocol

Each server event: `data: {"type":"chunk","content":"...","metadata":null}\n\n`
Terminal event: `data: {"type":"done","content":null,"metadata":{...}}\n\n`
Client parses lines, strips `data: ` prefix, skips `[DONE]` sentinel.

Event types: `chunk`, `thinking`, `tool_call`, `tool_execution`, `tool_result`,
`action_proposal`, `client_tool_request`, `heartbeat`, `topic_update`,
`context_preparing`, `context_update`, `session`, `done`, `error`.

### Liveness: `heartbeat` and `tool_execution`

`run_agent_turn` bounds tool execution by iteration count. At the limit it
adds a request-local instruction to finish the original request using the
collected results and streams a final pass without tools. One empty synthesis
attempt is retried automatically, still without tools. Final completion is
withheld until a substantive answer is persisted; repeated empty answers take
the normal reported error/rollback path. Synthesis instructions never enter the
persisted conversation history. The engine never fabricates a successful reply
or asks the user to choose a direction merely because the tool limit was hit.

Long runs must never be silent, so the client can tell "still working" from
"hung" without waiting for the turn to end:

- **`heartbeat`** carries `{schema_version, phase, elapsed_s, steps,
  tools_completed, tools_running, activity}` and **no content** — it is never
  persisted and can never be mistaken for part of the answer. Two sources feed
  it: OpenCode 2's SSE heartbeat comments (every ~15 s on its session event
  stream, which the agent relay forwards), and the chat turn engine's own ticker, raced
  against provider reads and long tool calls so a slow model or a minutes-long
  tool still reports life.
- **`tool_execution`** reports a tool's status transitions
  (`started` / `finished` / `failed`) plus the tool's human-readable `title` and
  `duration_ms`. opencode emits tool frames out of order (a `completed` frame
  can arrive before its own `pending`/`running` siblings, and `running` repeats),
  so the backend reduces them through a monotonic status rank and emits each
  transition exactly once. A *running* tool has no `title` yet, so the label is
  derived from its `input` — that is what lets the collapsed progress object
  name the command or file being worked on mid-call.

The frontend renders both through one shared model
(`lib/features/chat/models/agent_progress.dart`), so an in-chat turn and a
delegated workflow describe their work identically. Heartbeats are published on
their own `ValueNotifier` (not the message list) so a liveness tick repaints only
the progress object, never the transcript.

Chat turns run through `DetachedChatStream` in their own database session, so
an Android network drop cancels only the SSE consumer—not model generation.
The completed response is committed even while the client is offline, and the
disconnect notification is sent only after that work finishes. On the
frontend, `ChatProvider` replaces the red transport error with a neutral
recovery notice, polls the conversation with a short interval, and swaps in
the canonical saved response automatically after connectivity returns.

### Automatic error reports

`Report` is also the app's self-hosted error store. On the backend, an
unhandled exception from an authenticated request is re-raised as the normal
500 but first best-effort files a bug report from a fresh database session.
Chat turn failures use the same path and attach the conversation, active
message/tool call, model, truncated last user turn, and traceback. Reports are
deduped per user/fingerprint for five minutes; 4xx responses are never filed.
Set `AUTO_ERROR_REPORTS=false` to disable backend/chat auto-filing.

On Flutter, `FlutterError`, `PlatformDispatcher`, and zone errors share an
`ErrorReporter` singleton. It keeps the latest chat/room context, debounces a
fingerprint for the app session, and submits diagnostics (platform and app
version included) through a bare Dio client so the normal API error interceptor
cannot recurse. The interceptor also reports unexpected 5xx and transport
failures, excluding cancellation, authentication, and the report endpoint.
Admin Reports renders diagnostic metadata, stack traces, and conversation deep
links while manual reports remain unchanged.

## WebSocket Rooms (Multi-Agent)

1. `RoomSocketService` opens a WebSocket to `/api/v1/ws/rooms/{room_id}` (authenticated via `?token=<jwt>` query param), converting the configured HTTP(S) API origin to WS(S)
2. Messages are broadcast as JSON: `{ "id", "sender_user_id", "sender_agent_id", "content", "created_at", "type" }`
3. Agent responses stream over the same socket with `type="chunk"`; terminal messages have `role="assistant"`
4. REST fallback at `POST /rooms/{id}/chat` exists for smoke-testing but returns non-streaming JSON

The client treats routine mobile network changes as recoverable: it retries
with bounded exponential backoff, queues posts made during the gap, and
refetches messages after recovery. Android background/sleep suspends retry
timers and closes the old transport; foreground resume opens a fresh socket so
a stale connection is never reused. The room shows calm inline “Reconnecting…”
and brief “Back online” statuses; a retry action appears only after automatic
retries are exhausted or the server permanently closes the connection.

Room audio notes use multipart HTTP rather than WebSocket base64. The backend
validates a 16 kHz mono WAV (maximum two minutes), transcribes it, stores the
raw bytes in `RoomAudioNote`, and broadcasts a normal `RoomMessage` whose
content is the transcript and whose metadata holds the lightweight playback
descriptor. Agent turns continue in a detached session after the upload
response. Clients fetch raw audio lazily through the member-protected download
endpoint when Play is pressed.

All frontend image entry paths share one asynchronous 3 MiB fitting pipeline.
JPEG/PNG/BMP/GIF retain their formats (including PNG alpha and GIF frames);
oversized WebP becomes PNG. Backend vision resizing also preserves the stored
format instead of silently converting attachments to JPEG.

Images enter through three routes that all funnel into
`FilePickerHelper.validate`: the attach menu, OS-level drag-and-drop, and
clipboard paste. `ClipboardImageReader` wraps `super_clipboard` because a
copied screenshot lands on the clipboard as raw pixels with no text — Flutter's
plain-text `Clipboard` API cannot see it. `MessageComposer` probes the image
first on Ctrl/Cmd+V and only falls back to text insertion when there is no
image, so pasting a copied image file never inserts its path as text instead.
A clipboard read that fails or times out yields "no image" rather than an error
(the capability is genuinely optional on web without the async clipboard API),
so pasting text always keeps working.

Every chat attachment crosses the wire as explicitly tagged base64 bytes,
including PDFs and office documents. The backend still accepts the previous
untagged UTF-8 document payload during client upgrades; this prevents Unicode
text from entering an ASCII-only base64 decode path. Document bytes are kept
with the launching message so a confirmed delegated workflow can copy the exact
files into its isolated `.garbanzo-workflow-inputs/` directory. The directory
is reserved against folder uploads and excluded from returned git diffs.

### Room notification muting

`PATCH /rooms/{id}/members/me/mute` (`{"duration": "8h"|"1w"|"forever"|"unmute"}`)
sets `RoomMember.muted_until`; the backend skips push for members whose mute is
still in effect. NULL means not muted and a far-future sentinel
(`room_service.MUTE_FOREVER`, year 9999) means "forever", so one comparison —
`muted_until > now` — covers both. The frontend mirrors this in
`isMuteActive()` / `RoomMember.isMuted` (`rooms/models/room_models.dart`) and
renders the sentinel as "Always", never as a date.

Triggers: long-press / right-click a room in `RoomsListView`, or the bell in
the room header — both open `showMuteRoomSheet`.

`Room.mutedUntil` (the viewer's own state) is the frontend's single source of
truth — `Room.isMuted` reads it directly, no side cache. `GET /rooms` and
`/rooms/search` (`RoomOut`) populate it server-side (`viewer_email` matched
against the eager-loaded members), so the list can badge muted rooms without
opening each one. `GET /rooms/{id}` (`RoomDetailOut`) does not set this field
itself — it carries the full `members` list instead — so `RoomProvider.openRoom`
backfills `Room.mutedUntil` from `memberFor(viewerEmail)` right after
fetching. `RoomProvider.setMute` takes the PATCH response's `RoomMemberOut` and
writes it onto both the listed `Room` and `_currentRoom` via
`Room.withViewerMutedUntil`, which also keeps the matching entry in
`Room.members` in sync — so `Room.mutedUntil` and `RoomMember.mutedUntil`
never disagree about the local user after a mute/unmute round trip.

## State Management (Flutter)

Main providers per `ChatPage` tree:
- **`ModelProvider`** — available models + selected model. Kept separate so model selection survives conversation switches. For image capability errors it exposes only enabled Vision choices, preferring GLM 5.3 Flash for speed/cost and Kimi K3.1 Pro for capability, then falling back to its location- and capability-aware ranking.
- **`StyleProvider`** — saved styles + built-in styles (model + thinking level + prompt template bundles, `/api/v1/styles`) plus the *pending* thinking level / system prompt the style picker composes for the next new conversation. Same survives-switches rationale as `ModelProvider`. On load it seeds the pendings from the default style (`is_default`) or, absent one, from the last saved style the user explicitly applied (id persisted locally in `SharedPreferences` via `recordLastUsed`, `style_last_used_style_id`) — an explicit default always wins over last-used. Opening a new-topic window (`TopicLanding`, at startup or via New topic) re-composes the pendings through `applyDefaultForNewTopic()`: the default/last-used style is selected, thinking uses the selected style's saved effort (including `off`), or `Medium` when the style has no saved effort, and the new topic thread receives those pending settings at creation; opening the landing does not edit an existing conversation. There is no backend column for "the active style": `selectedStyleId` retains the named model + resolved-prompt identity locally, so the composer pill keeps the selected style name when thinking is overridden. Without a compatible selected identity, the pill and saved-style cards recover the style from an exact model/thinking/resolved-prompt match (`_resolveActiveStyle` in `style_picker.dart`).

### Style editing and built-in styles

**Styles → New style** and a custom card's **Edit** action open one draft form
for name and instructions, with model/thinking settings collapsed. Customize's
**Save style** opens that form seeded from the live conversation (including an
inline prompt with no saved template). Draft changes do not touch the chat.
On narrow screens, the picker is a full-width sheet using nearly all safe
height, with a fixed header and creation action around its scrolling content.
Its editor uses a fullscreen route with Back and Save in the app bar and no
automatic field focus. Both keep their mobile presentation after rotation;
the sheet's width follows the available screen. Wide screens use the anchored
popover and an editor dialog, sharing the same draft and save logic.
`StyleInstructionsAssistant` provides inline generation/refinement through the
existing `/system-prompts/generate` stream using the selected model. It holds
suggestions separately until explicitly accepted; incomplete/error streams and
cancellation preserve the draft. Style saving is disabled while generating or
reviewing a suggestion.
The style POST/PATCH accepts `system_prompt_content` as an alternative to a
template ID. The service creates a private template and saves the style/default
pointer in one transaction. Changed instructions get a new template; unchanged
instructions keep the reference, so editing never mutates a shared prompt.
The client refreshes templates after saving. If that refresh or default-model
sync fails, the editor retains the saved ID and retries sync without creating
another style. Editing and applying a saved style resolve its required prompt
reference independently of the current language filter; a failed resolution
blocks application before any chat settings change.
`SystemPromptService` owns that lookup for both prompt and style providers.
Startup and new-topic seeding resolve required instructions before publishing
pending style identity, effort and prompt together. Request/revision guards and
the landing epoch reject late results after another seed or user customization.
Missing required references and transport failures show a localized landing
error with Retry; new-thread submission and topic activation wait for resolution
or an explicit prompt replacement. Existing-thread sending remains available.

`StyleService` returns detached `StyleOut` projections for create/get/list/update;
their `is_default` comes from the viewing user's `default_style_id`. Mutations
load mapped rows through the visibility-scoped internal lookup. Reads never
assign viewer flags to ORM state, including at request teardown commits.
`User.default_style_id` is the only stored default selection. Migration 052
removes the old style flag/index without changing selected or cleared pointers.

The app ships six built-in styles — Concise, Truth Seeker, Writing & Stories,
Tutoring, Brainstorm, Mistral Writing — in English and Spanish, seeded at startup.
The first five use `deepseek-v4.1-flash:1017-cloud`; Mistral Writing uses
`mistral-large-4:cloud` with the existing localized Writing Coach template.
Each is a row in `styles`
with `is_builtin=TRUE`, `user_id=NULL`, `locale`='en' or 'es', and a
`system_prompt_template_id` referencing a built-in `SystemPromptTemplate`.
`StyleService.seed_builtin_styles` runs after `seed_builtin_templates` in
`main.lifespan`, keys idempotency on `(name, locale)`, and skips a style whose
template isn't seeded yet (retry next startup). `GET /styles` lists the user's
styles first, followed by built-ins. The picker groups these under **Your styles**
and **Predefined**. Built-in content is read-only; edit/delete return 403, but
users can share them or select one as their default through a per-user pointer.
The Customize prompt dropdown lists user templates; the style editor can copy
instructions from existing prompts. Unavailable models disable style application
and display a warning.

- **`ChatProvider`** — conversation/message state and user actions. Message stars are server-confirmed bookmarks: pending saves are serialized per message, the returned boolean is merged into the current message without replacing its content, and reloads wait until outstanding saves finish. Late responses are scoped to the original conversation/session. `StarButton` exposes localized actions for saved user/assistant messages; temporary and streaming messages have no star action. Its focused `ChatStreamController` owns the SSE subscription and throttled live-message notifier; `ClientFolderController` owns local folder persistence and client-served `read_file`/`list_files` responses. A `ChangeNotifierProxyProvider2` in `main.dart` pushes `ModelProvider.selectedModelId` and `StyleProvider`'s pending thinking/prompt into it; new conversations are created with those values. Applying a style to a live conversation is a plain conversation PATCH (model + `thinking_level` + `system_prompt`) — there is no dedicated backend endpoint.

Additional providers:
- **`MemoryProvider`** — user memories CRUD
- **`SettingsProvider`** — voice, theme, auto-play toggles; persisted via `SharedPreferences`
- **`UpdateProvider`** — Linux/Windows/Android auto-update: silent check at
  startup against `GET /api/v1/version/latest`, top banner + Settings section,
  download/install via `UpdateInstaller` (staging-dir swap: Linux renames the
  install dir aside and relaunches; Windows hands off to a swap-on-exit batch
  script; Android asks once for per-source install authorization, verifies the
  APK package/version/signing certificate, then streams it to the system
  PackageInstaller for user confirmation). Banner snooze is per-version in
  `SharedPreferences`. Web, iOS, and macOS are no-ops.
- **`SearchProvider`** — conversation search results
- **`SystemPromptProvider`** — system prompt template library + user default
- **`NotificationProvider`** — in-app notifications + unread count
- **`RoomProvider`** — room list, room details, room messages; mute state lives
  on `Room`/`RoomMember` themselves (see "Room notification muting" above), not
  in the provider
- **`AdminProvider`** — user admin portal (users list, MCP server management)
- **`KnowledgeBaseProvider`** — document uploads + semantic search
- **`UsageProvider`** — token usage summary
- **`ToolProvider`** — available MCP tools

## Docker Services

Dev (`docker-compose.yml`, project `garbanzo-ai`):
- **PostgreSQL** (`garbanzo_ai_postgres`) — port 5432, image `pgvector/pgvector:pg16`, credentials `garbanzo:garbanzo_dev`, database `garbanzo_ai`
- **Faster Whisper Server** (`garbanzo_ai_whisper`) — port 8010, CPU-based STT via `fedirz/faster-whisper-server:latest-cpu` (only used when `STT_MODE=remote`)
- **Pocket read-aloud worker** — started as a separate local process by `just be-dev`, `just dev`, `just dev-apk`, or `just dev-web`; binds localhost port 8021 and shares a per-run token with the backend. It loads English and Spain Spanish checkpoints with immutable weight revisions in the pinned Pocket package config, plus the tested Alba/Lola conditioning, before reporting ready.

Prod (`deploy/docker-compose.yml`, project `garbanzo-prod` — fully separate DB/volumes/network):
The private `read-aloud` container runs Pocket int8 CPU synthesis behind a
6 GiB cgroup limit. Its Hugging Face and Pocket caches use dedicated named
volumes; `HF_TOKEN` grants access to the gated Spanish model and Lola recording.
The backend connects to `read-aloud:8021` with a shared worker token and waits
for worker readiness. The worker has no public port. The release script builds
and tags its pinned image alongside the backend before updating the stack.

Read-aloud requests create user-owned sessions. The backend prepares Markdown
as spoken text, divides it into bounded sentence and paragraph units, then
submits one unit at a time to the worker. The worker returns incremental 24 kHz
mono PCM; the backend encodes one continuous MP3 file with ordered segment
offsets for replay and paragraph resume. A 72 ms pause between synthesis units
provides MP3 decoder pre-roll; seek offsets start two frames inside that pause
so resuming a paragraph does not repeat the prior speech or clip its opening.
This MP3 cache belongs
to the backend, separate from the worker's persistent model caches. It is
limited to 512 MiB, expires sessions after 30 minutes idle, and clears orphaned
files when the backend restarts. Production uses ephemeral backend container
storage by default, so a restart cannot resume an earlier session. SSE reports
preparation, progress and terminal errors separately from a clean completion.
Android and desktop use one app-scoped just_audio controller with authenticated
streaming. The controls render beside the active message's Listen action,
including a circular speed control and an overflow menu for Stop, paragraph
navigation, and retry. Selecting another message cancels the old session; Android pauses
playback when the app leaves the foreground until the user resumes. Web Listen
and voice preview controls are disabled because the authenticated streaming
player has not been implemented for web.

ngrok and cloudflared are selectable connectors for HTTP, SSE, and WebSockets.
They forward to `backend:8000` in the private Docker network. In dual mode,
`PUBLIC_APP_URL` selects the primary release URL while both origins are accepted
by CORS. The Cloudflare published application is remotely configured with the
same service URL; its token stays in `deploy/.env`. See `deploy/AGENTS.md` and
`deploy/README.md`. WebRTC media, where enabled, needs TURN independently.

> Legacy Kokoro TTS runs **in-process** in the backend for Talk Mode and the
> existing `/tts/speak` API. STT can
> also run in-process (`stt_mode=local`, the default) bypassing the Docker
> container entirely. Both modes default to the multilingual Faster Whisper
> `small` checkpoint, balancing transcription accuracy with CPU latency. TTS
> and STT independently select CPU or CUDA through `TTS_DEVICE` and
> `STT_DEVICE`. Production GPU deployments use a shared CUDA 12.6 stack because
> CTranslate2 requires CUDA 12; CPU remains the portable default. TTS inference
> is serialized around the singleton Kokoro model. Talk Mode starts
> prefetching each newly arrived chunk during current playback so sentence
> boundaries do not wait on inference. Read-aloud uses the separate Pocket
> service and does not change Talk Mode voice settings.


### Typed decisions (Clef)

`services/decision_service.py` uses Ollama `/v1/systemone` independently of the
chat-provider interface. It validates bounded yes/no question maps, exact model
and question identities, finite probabilities and token usage. Enabled decision
features validate server version and model capability before database startup;
a failed runtime classification raises `DecisionError` and is never converted
to a successful negative answer. Decision-only models are hidden from chat pickers.

Room auto-agent eligibility can use Clef instead of generating judge JSON.
A first check considers only the latest utterance and one preceding utterance
for brief acceptances; a positive request then gets a second expertise/context
check. This avoids historical questions making closing acknowledgments trigger
a reply. Each stage has its own configured deadline.
Mentions, active/self filters, always/round-robin modes and depth caps remain
deterministic. Selection failures broadcast a room error while preserving the
already-saved user message. Replies themselves still use each agent's model.

Topic decisions respect local-only/cloud-allowed privacy. Clef confirms the
existing embedding drift candidate as advice only; it never switches or merges
topics. Relevance classification covers at most 16 already-budgeted optional
context groups. Required/pinned groups are untouched, unscored units keep their
existing selection, and accepted units are ordered by their decision probability
without mixing it into hybrid retrieval scores. Inputs are bounded. Topic,
epoch/version and source eligibility/content are revalidated after network
inference; stale results raise a retryable turn error rather than injecting
obsolete context. This path does not alter generative topic curation or memory
extraction. Flags are optional in local development; production Compose enables
both after provisioning Clef. The explicit policy accepts only probabilities
above 0.5; this is not an accuracy or calibrated-confidence guarantee.
