# Database Reference

## Persistent virtual folders

Migration `050_virtual_folders.sql` adds `VirtualFolder` (owner is `users.email`),
`VirtualFile` and `ConversationFolder`. Files store original bytes in PostgreSQL
BYTEA, deferred in metadata queries and included in normal database backups.
`(folder_id,path)` is unique; relative paths are canonical and portable, with
traversal, control characters and file/directory prefix collisions rejected.
`sha256` hashes the current bytes; `revision` starts at 1 and increments on text
edits or explicit original-byte upload replacements. Replacement preserves ID/path
while updating bytes, MIME, size, hash and timestamps; it uses the size delta for
quotas and does not add a file slot. Keeping both creates a separate file with
a unique numbered sibling path selected under the same user/folder locks.
Edits, replacements and file deletion require the revision read by the caller;
stale requests fail with 409. Text extraction never changes stored bytes.

Migration `051_virtual_folder_metadata.sql` adds non-null `description` TEXT,
defaulting existing folders to an empty string. The purpose/context description
is limited to 2,000 characters at the API/service boundary, persists independently
of chat links, and is included with the name in attached-folder AI context.
Metadata updates lock the folder and apply only supplied fields, so renaming
preserves its description and editing the description preserves its name.

The service locks the user, then folder, then conversation as applicable so
concurrent writes cannot evade user/folder quotas or overwrite stale revisions.
Locks use PostgreSQL `FOR NO KEY UPDATE`: the IDs never change, and chat ingestion
can already hold foreign-key `KEY SHARE` locks on the same owner/conversation.
Limits are 25 MiB/file, 100 MiB and 500 files/folder, 500 MiB and 100 folders/user,
and 20 folder links/conversation. `ConversationFolder` links are independent of
file ownership: detaching or deleting a chat retains the folder and its files.
Deleting a folder cascades to its files and chat links; deleting its user also
cascades. A folder can be linked to multiple conversations of the same owner.

PostgreSQL with the `pgvector` extension (embeddings). ORM models live in
`backend/app/models/`. Keep this file current: new models or columns with
non-obvious semantics get a bullet here in the same commit.

## Migrations (no Alembic)

Schema comes from two automatic steps at backend startup (`init_db()`):

1. `Base.metadata.create_all()` — creates missing tables (never alters existing ones).
2. `run_migrations()` (`backend/app/db/migrations.py`) — applies
   `backend/migrations/*.sql` in filename order, once each, tracked in a
   `schema_migrations` table.

When a SQLAlchemy model gains a new column, add an idempotent SQL file to
`backend/migrations/` following the naming pattern `NNN_description.sql`
(e.g. `012_add_title.sql`). Always use `ADD COLUMN IF NOT EXISTS`. Every
database (dev and prod) picks it up on the next backend start. A failing
migration intentionally crashes the backend at startup so it never serves a
half-migrated schema.

## Model Notes

- `UISubmissionRecord` (`ui_submissions`, migration `054`) is a durable
  at-most-once claim for a generated presentation action. `message_id` points
  to the canonical `render_ui` tool-result message; its foreign key cascades
  on physical message deletion. `(message_id, action_id)` is unique, so even
  retries with new request IDs cannot run the same form twice. `id` is the
  client submission identifier; `values` stores validated submitted fields.
  `pending` is committed before tool execution, then becomes `completed` or
  `failed` with its result. Follow-up actions save the user message and completed
  result in one transaction before starting detached generation; replay never
  creates or starts another turn. A crash may leave `pending` with an uncertain
  outcome; it must never be treated as permission to retry. The original
  component tree remains in `Message.meta.result.presentation`; no separate
  surface table or duplicated chat history exists.

- `User` uses `email` as the primary key. Fields: `email`, `hashed_password`, `full_name`, `is_admin`, `is_disabled`, `default_system_prompt`, `default_model`, `default_style_id`, `profile_picture_b64`, `timezone`, `locale`, `location`, `created_at`.
- `User.timezone` (nullable IANA zone name) / `User.locale` (nullable BCP 47
  tag) are reported by the client via `PATCH /auth/me` and feed the dynamic
  `<context>` block (`chat_context.build_dynamic_context_block`) injected
  into every chat turn's system prompt so "today"/"this weekend" resolve in
  the user's local time. Persisted on the user rather than sent per-request
  so server-initiated turns (room agents, scheduled actions) know the
  timezone too. Validated against the server's `zoneinfo` at the API
  boundary (`UserUpdate.validate_timezone`); plain VARCHAR in the DB since
  the IANA registry evolves. `NULL` = never reported → the block carries
  only server UTC time.
- `User.location` (nullable VARCHAR) is the opt-in coarse location for the
  same `<context>` block — always a human-readable "City, Country" string,
  never coordinates. Set either by `POST /auth/me/location` (client sends
  coordinates once; `services/geocoding.py` reverse-geocodes city-level via
  Nominatim, `NOMINATIM_URL` env, and only the result is stored) or manually
  via `PATCH /auth/me`. `NULL` = sharing off (the settings toggle's default
  and its "off" state) → no location line in the prompt.
- `Conversation.model` defaults to `DEFAULT_MODEL` (`"deepseek-v4.1-flash:cloud"` by
  default) — it must match a model ID returned by `GET /api/v1/chat/models`.
- Model selections are denormalized in `users.default_model`,
  `conversations.model`, `styles.model_id`, `room_agents.model`, and
  `scheduled_actions.model`; pending style shares also snapshot `model_id` in
  `shared_items.payload`. Model-retirement migrations must update all six plus
  the `available_models` admin-visibility primary key. Migration 037 upgrades
  the app's retired MiniMax M3, GLM 5.2, dated DeepSeek V4 Flash/Pro previews,
  Kimi K2.7 Code, and Qwen 3.6 IDs through an explicit allowlist, leaving
  custom Ollama tags untouched. DeepSeek Flash migrates to the generic Flash
  tag; DeepSeek Pro migrates to and remains a separate generic Pro model rather
  than replacing Flash. The provider hides the retired dated aliases if they
  remain installed in Ollama, avoiding duplicate selector entries. Migration 047
  moves the shared built-in styles to `deepseek-v4.1-flash:cloud`, rewrites
  `users.default_model`, `room_agents.model`, and `scheduled_actions.model`,
  and registers the new model in `available_models`. It deliberately leaves
  `conversations.model` (in-flight thread history) and user-saved styles
  untouched, so those keep the model they were created with.
  Migration 053 subsequently moves all DeepSeek-family style selections
  (`deepseek-*` / `deepseek:*`), including user-saved styles and pending style
  share snapshots, to `deepseek-v4.1-flash:1017-cloud`. It preserves other style
  fields, default pointers, namespaced custom models, and existing conversations.
  It registers the snapshot and `mistral-large-4:cloud` without overriding
  existing admin visibility choices. Startup seeds the new localized Mistral
  writing styles using the existing writing-coach templates.
- `Conversation.use_memory` (boolean) controls whether user memories are injected into LLM context.
- `Conversation.use_knowledge_base` (boolean) controls whether KB chunks are injected.
- `Conversation.is_pinned` (boolean) surfaces conversations in the sidebar.
- `Conversation.is_primary`/`active_topic_id`/`topic_is_pinned`/`context_version`/`session_epoch` — single legacy primary per user (partial unique index); ordinary topic threads also carry a pinned topic and monotonic context version. `context_summary` is rolling summary to save window. `session_epoch` (migration 043) isolates active messages across topic switches without deleting historical rows.
- `Conversation.enabled_tools` (JSONB): `null`=all, `[]`=none, `["srv:tool"]`=subset; garbo key `"__garbo__:<tool>"`.
- `Message.meta` JSONB (tokens/timing/thinking), `role` in `user|assistant|system|tool_call|tool_result`, `seq` is `time.time_ns()` monotonic for pagination (`created_at` shares txn time, `seq DESC` with NOT NULL), `session_epoch` matches owning conversation epoch for primary isolation.
- `Message.is_starred` (048) is an owner bookmark, default false. It persists independently of `meta`, memory, and Active Context pins. Only saved user/assistant messages and valid `render_ui` visual answers (`tool_result`) in an owned, non-deleted conversation can be starred; setting the desired boolean is idempotent. A newly branched copy starts unstarred.
- `UserMemory`/`KnowledgeDocument`/`KnowledgeChunk` — memories + RAG docs/embeddings.
- Topics: `Topic`/`TopicAlias` graph, `TopicRelation` (044) cross-topic graph edges (`id`,`user_id`,`source_topic_id`,`target_topic_id`,`relation_type`,`confidence`,`metadata`), `Topic.centroid_embedding` vector(768) (044) for semantic topic routing, `MessageTopic` membership, `TopicAssertion` + `TopicAssertionEvidence` claims (with vector cosine index on assertions and centroids), `TopicExclusion` suppression, `TopicContextVersion` immutable pack. The curator uses one payload-bounded call per user, fairly allocates evidence across topics from a bounded candidate scan, canonicalizes labels, builds a 3-level hierarchy, merges duplicates, and synthesizes concise grounded assertions. It promotes the resulting packs atomically.
- Assertions `uncertain|active|rejected` with `valid_from`/`valid_until`; exclusions filter before ranking.
- `TopicIngestionEvent`/`TopicIngestionState` — idempotent queue + watermarks/lease; `ActiveContextItem` stores pinned and dynamic sources. Switching materializes the target topic's bounded baseline dynamic set inside the switch's existing context-version boundary; the first turn may rerank it.
- `TopicArchive` (042) — small index of a preserved switch boundary (`id`,`user_id`,`topic_id`,`from_topic_id`,`conversation_id`,`message_count`,`payload{topic_label,conversation_title,session_epoch}`,`short_summary`,`created_at`). Original `Message` rows remain authoritative. An explicit resume moves a closed epoch into a non-primary conversation with the same epoch and message IDs; `payload.resumed_conversation_id` durably maps retries and old archive links to that thread. No bulk startup migration or transcript copies are used. Completed workflow and message-ingestion conversation references follow the moved rows.
- `TopicSwitchOperation` (046) — committed idempotency result keyed by `(conversation_id,idempotency_key)`, with a request fingerprint and response JSON. The locked source conversation row serializes competing operations. For `mode:start`, the response JSON identifies the new topic thread while the record stays keyed to the source; fingerprints include operation mode and supplied setting overrides.
- Migration 041 backfills non-deleted messages as `backfill` events; legacy titles provisional until curation.
- `Room`, `RoomMember`, `RoomAgent`, `RoomMessage` support multi-person/agent chat rooms.
- `RoomAudioNote` stores the raw WAV bytes, MIME type, and duration for one
  `RoomMessage` (unique FK, cascade delete). The message content is the visible
  STT transcript used by room agents; `RoomMessage.meta.audio_note` carries only
  the note id/MIME/duration so message lists never embed multi-megabyte audio.
- `Friendship` (Idea 5) — one row per relationship, directional at request
  time (`requester_email` → `addressee_email`), status
  `pending`/`accepted`/`blocked` (plain VARCHAR, validated at the API
  boundary). Decline/remove DELETE the row so either side can retry;
  blocked rows persist; `block()` reorients the row so `requester_email` is
  always the blocker (only they see it in `GET /friends` `blocked` and only
  they can unblock — the blocked side never learns a block exists). Rooms
  respect blocks: a blocked pair can't be put in a room together by either
  party (`FriendshipService.is_blocked`, generic 403). A unique index on
  the
  (requester, addressee) pair plus service-level reverse-direction handling
  (a request answering an existing reverse pending accepts it) keep at most
  one row per pair. `GET /friends/search` only searches accepted friends —
  never the users table — so the API can't be used for account enumeration
  (the one deliberate disclosure is exact-match existence when sending a
  request).
- `SharedItem` (Idea 9) — one row per pending share: `sender_email`,
  `recipient_email`, `kind` (`style`/`prompt`), and `payload` (JSONB
  snapshot of the shared item's content). Sharing requires an accepted
  `Friendship` between the two emails. Accepting materializes an
  independent copy from `payload` (a new `Style`/`SystemPromptTemplate`
  owned by the recipient) and deletes the row — there is no live link back
  to the original, so edits or deletes on the sender's side afterwards
  never affect the recipient's copy. Declining just deletes the row.
- `RoomAgent.enabled_tools` (JSONB) mirrors `Conversation.enabled_tools`: `null` = all, `[]` = none, `["srv:tool"]` = subset.
- `RoomAgent.thinking_level` mirrors `Conversation.thinking_level`
  (`off`/`low`/`medium`/`high`, `NULL` = provider default); passed as
  `ChatOptions.think` on the agent's turns.
- `RoomMember.muted_until` (nullable timestamptz) suppresses push + in-app
  notifications for that member while `now() < muted_until`; messages still
  post to the room and still count as unread (WhatsApp behaviour). `NULL` =
  not muted. "Mute forever" is stored as a far-future sentinel
  (`room_service.MUTE_FOREVER`, year 9999) rather than a separate boolean
  column, so every reader — the notification skip-check in
  `room_chat_service._notify_offline_members`, the frontend badge — only ever
  needs one comparison against "now". No background job expires mutes; the
  timestamp is compared lazily at notification time. The viewer's own
  `muted_until` also surfaces on the list/search response (`RoomOut`, not just
  `RoomDetailOut.members[].muted_until`) so the room-list sidebar can badge
  muted rooms without fetching each room's full member list — populated by
  `RoomOut.from_model(room, viewer_email=...)` scanning the (already
  eager-loaded) `room.members` for the caller's own row; `None` when
  `viewer_email` is omitted or the viewer isn't a member.
- `Conversation.thinking_level` (nullable, one of `off`/`low`/`medium`/`high`)
  controls reasoning depth for thinking-capable models (Idea 2: "Styles").
  `NULL` preserves the implicit pre-existing behavior — `ollama_provider`
  auto-enables thinking (`think=True`) whenever the model advertises the
  `thinking` capability. An explicit value overrides that: `off`
  force-disables thinking even for a capable model; `low`/`medium`/`high`
  map straight onto Ollama's `think` chat option, which the installed
  `ollama-py` SDK types as `bool | Literal["low", "medium", "high"]`
  (`ollama/_types.py`). Set from `chat_service._stream_assistant_turn` onto
  `ChatOptions.think` right before every provider call — it always wins over
  whatever a client's request-level `ChatOptions` carried, since clients
  aren't expected to set `think` directly. Either way, the value is only
  ever sent to Ollama for models that advertise the `thinking` capability
  (`ModelInfo.supports_thinking` on `GET /chat/models`, computed by
  `OllamaProvider.list_models`). The same response exposes the provider's
  `supports_tools` and `supports_vision` flags plus normalized effort metadata;
  unknown providers leave the normalized list null rather than guessing.
- `GET /chat/models` also returns `thinking_levels` when the provider reports a
  normalized set and `default_thinking_level` when it reports a default. The
  Ollama adapter currently reports the explicit binary set `off`/`high` for
  models advertising `thinking`; it does not claim unsupported low/medium
  levels. `null` means capability detail is unknown.
- Idea 17 ("include a folder in a chat") deliberately stores **nothing** in the
  DB: the attached folder lives only on the desktop client (SharedPreferences),
  so the backend never learns or reads a host path. Each chat request sets
  `has_client_folder` to advertise the client-served `read_file`/`list_files`
  tools; reads are delegated back to the client at turn time via a
  `client_tool_request` SSE chunk + the `POST …/client-tool-result` endpoint
  (bridged in-process by `ClientToolBridge`).
- `ScheduledAction` stores user-defined cron or one-shot prompts.
  `conversation_id` (migration 034; user-report 89b954f7) optionally pins
  a recurring action to a single conversation so its run history
  accumulates in one chat instead of spawning a new conversation each fire.
  Set on the first run; NULL for one-off (`run_at`) actions. `ON DELETE SET
  NULL` so deleting the conversation lets the next run start a fresh one.
- `User.default_style_id` (migration 035; user-report f1af13d5) is the
  per-user default style for new conversations — a reference to any
  *visible* style (built-in or user-owned), so a shared built-in like
  "Truth Seeker" can be a user's default without mutating the shared row
  (which would affect every user). `ON DELETE SET NULL`. The response's
  `style.is_default` is projected per-user into a detached `StyleOut` response
  by `StyleService`, without assigning it to the mapped row. Reads remain
  read-only even when request teardown commits. Migration 052 removes the legacy
  `Style.is_default` column and partial unique index. It preserves existing
  pointers, including NULL, without backfilling from stale legacy flags: doing
  so could resurrect a default the user explicitly cleared. The API's
  `is_default` field remains a per-user response value.
- `Report` (026; extended by 033, idea 22) stores in-app bug reports / feature requests:
  `type` is `bug|feature`, `status` flows `open → in_progress → closed` and is
  admin-controlled (`PATCH /admin/reports/{id}`); values are enforced by
  Pydantic literals, not DB enums, matching how other string states are
  handled. User-owned via `user_id → users.email` CASCADE. Automatic error
  reports additionally store nullable `metadata` JSONB (trace/context), indexed
  `conversation_id` (a navigation hint, not an FK), `severity`, and `source`
  (`frontend|backend`); manual reports leave them NULL.
- `Notification` / `NotificationPreferences` support in-app + FCM push notifications.
- `DeviceToken` stores FCM tokens per user per platform.
- `MCPServer` stores registered MCP server configs. `owner_email` (nullable FK,
  ON DELETE CASCADE) sets scope: `NULL` = global (admin-managed, tools offered to
  everyone and to rooms); set = personal to that user (tools offered only to that
  user's chats, never rooms). `created_by` is audit-only (SET NULL).
- `AvailableModel` stores admin-controlled per-model visibility (`model_id`, `is_enabled`).
- `SystemPromptTemplate` stores built-in and user-created prompt templates.
  Built-in rows carry a non-null `locale` (BCP-47 primary subtag, e.g. `en` /
  `es` — seeded in both languages) so the picker can filter by the user's UI
  language; user-saved rows keep `locale = NULL` (language-neutral, surface in
  every locale). Added by 028_system_prompt_locale.sql; existing English
  builtins are retroactively tagged `en` by the migration.
- `Style` (Idea 2: "Styles", subtask 2) is a saved, reusable bundle of
  `model_id` + `thinking_level` + `system_prompt_template_id` a user can name
  ("Deep Work", "Quick Answers") and reuse across conversations — the picker
  picker applies it through a conversation PATCH. A style
  is either owned by a user (`user_id` = their email) or shared as a
  **built-in** (`user_id = NULL`, `is_builtin = TRUE`); built-ins are seeded
  by `StyleService.seed_builtin_styles` at startup from
  `BUILTIN_STYLES` (six per supported locale — Concise, Truth
  Seeker, Writing & Stories, Tutoring, Brainstorm, Mistral Writing in English; the
  same six named in Spanish), each referencing a built-in
  `SystemPromptTemplate` of the same `(name, locale)` as its prompt half.
  They surface in the picker as one-tap cards below the user's own styles
  and their content is read-only — `StyleService.update`/`delete` raise
  `BuiltinReadOnlyError` for content updates/deletion (the endpoint maps to 403).
  Per-user default changes remain allowed. `locale` on built-ins
  holds the BCP-47 tag ('en'/'es') so the picker surfaces them in the user's
  language; user-saved rows keep `locale = NULL` (language-neutral, surface
  in every locale). `description` is a short subtitle shown under the
  built-in's name in the card (e.g. "Short, direct, to-the-point
  answers"). All three columns added by 030_styles_builtin.sql; the
  migration also makes `user_id` nullable so a built-in can exist (`NULL`
  never matches a user row). Default selection lives on the user, allowing
  different users to select the same built-in independently.
  `thinking_level` reuses the exact `off`/`low`/`medium`/`high`
  representation as `Conversation.thinking_level` above (shared Pydantic
  `ThinkingLevel` literal in `app/schemas/chat.py`, not redefined).
  `system_prompt_template_id` is nullable with `ON DELETE SET NULL`
  (018_styles.sql): deleting the referenced template only clears that
  half of the bundle — it never cascades to delete the style itself, since
  the model/thinking-level choices remain meaningful on their own (mirrors
  `UserMemory.source_conversation_id`). `User.default_style_id` selects the
  style used for new conversations; the response flag is viewer-specific.
  Creation and selection updates write only the per-user pointer, and reads
  project it without mutating style rows. Migration 052 retires the redundant
  flag/index; historical migration 018 skips its old index when ORM-first
  startup has already created the current schema without the flag.
- Conversations use soft delete (`is_deleted=True`), not hard delete.
- `WorkflowRun` (032_workflow_runs.sql) is one delegated opencode run (idea
  18). It exists because the run is **detached**: it keeps going after the
  client that started it disconnects, so its state can't live in the SSE
  stream. `status` flows `draft` → `uploading` → `queued` → `running` →
  `done` | `error` | `cancelled`.
  - `scope.mode` is `"folder"` or `"research"` (missing on legacy rows means
    folder). Folder runs upload a snapshot and return a diff. Research runs
    start empty, skip diff/apply, and expose `summary` as markdown.
    `scope.mcp_tools` captures the conversation MCP whitelist (`null` = all
    visible, `[]` = none) without storing connection credentials on the run.
  - `workdir` is the absolute path of the server-side folder snapshot or empty
    research scratch directory, git-init'd at `/start`. It is internal and
    never serialized. Folder mode releases it after `/applied`; research
    releases it only after generated artifacts and terminal state commit together.
    Capture failure retains the workspace and marks the run as an error.
  - `progress` (JSONB) is the appended list of translated opencode chunks,
    replayed via `GET /{id}?since=<n>`. Streamed text is coalesced into the
    previous entry and the list is capped (2000 entries) so a runaway run
    can't bloat the row.
  - `tool_call_id` is the `delegate_workflow` proposal's id, which is how a
    proposal card re-finds its run after a reload — no client-side storage
    needed for the *run* itself. The **applied/not-applied** flag the
    auto-apply path needs (so a reload doesn't double-write the diff) is kept
    client-side in `SharedPreferences` keyed by run id; the run row never
    learns whether the diff has landed on the user's disk.
  - `conversation_id` is nullable for room-originated runs; when set, the
    final summary is written back as an assistant `Message` carrying
    `meta.workflow_run_id`. Its content contains the result; provider-only
    system context carries the internal retrieval reference. Chat serialization
    and transcript export hide the exact legacy run-ID/tool-instruction preamble.
  - `session_epoch` (049_workflow_outputs.sql) captures the originating chat
    epoch at creation; completion stays in that epoch after a topic switch.
    `scope.originating_topic_id` keeps topic ingestion on the original topic.
    Legacy runs have a null epoch. `scope.baseline_revision` is the pre-agent
    git revision, including permission-envelope plumbing, so agent commits
    cannot hide generated artifacts.
  - `artifacts_status` is `pending`, `ready`, `error`, or `unavailable`.
    Historical runs default to `unavailable`; that differs from a successful
    capture with zero files. `artifacts_error` records explicit capture errors.
    `summary` retains the complete captured agent text, including intermediate
    streamed text; it is independently readable even if file capture fails.
  - Runs left in `queued`/`running` by a backend restart are swept to
    `error` at startup (`main._fail_stale_workflow_runs`) — their opencode
    subprocess died with the old process, so a polling client would
    otherwise wait forever. Pending artifact capture is also marked as an
    explicit preservation error and its workspace retained; `/applied` refuses
    pending or failed preservation.

- `WorkflowArtifact` (049_workflow_outputs.sql) stores immutable generated file
  bytes in PostgreSQL BYTEA, with canonical relative `path`, `media_type`,
  `size_bytes`, `sha256`, and timestamp. `(run_id, path)` is unique. The parent
  run supplies ownership; run deletion cascades to artifacts. Bytes are deferred
  in ORM metadata listings and included in normal database backups. Snapshot
  bounds are 25 MiB/file, 50 MiB/run and 2,000 files, with 10,000 visited entries
  and depth 100. Symlinks/special files are rejected. Input copies, Git/OpenCode
  state, dependency/cache directories and generated configuration are excluded.
  Folder artifacts contain added/modified files compared with the saved baseline;
  deletions remain diff information. Artifacts survive scratch cleanup and apply.
