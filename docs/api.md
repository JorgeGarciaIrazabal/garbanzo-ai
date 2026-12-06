# API Endpoint Reference

All endpoints are prefixed with `/api/v1/`. Auth uses the `get_current_user`
dependency validating `Authorization: Bearer <token>`. Keep this table current:
when you add or change an endpoint, update the matching row in the same commit.

| Group | Endpoints |
|-------|-----------|
| **Auth** | `POST /auth/login`, `POST /auth/register` (disabled, 403), `POST /auth/refresh`, `GET /auth/me`, `PATCH /auth/me` (profile incl. `timezone`/`locale`/`location`), `POST /auth/me/location` (coords → reverse-geocoded city, coords never stored), `POST /auth/me/password`, `POST /auth/me/avatar`, `DELETE /auth/me/avatar` |
| **Admin** | `POST /admin/users`, `GET /admin/users`, `PATCH /admin/users/{email}`, `GET /admin/mcp-servers`, `POST /admin/mcp-servers`, `PATCH /admin/mcp-servers/{id}`, `DELETE /admin/mcp-servers/{id}`, `POST /admin/mcp-servers/{id}/test-connection`, `GET /admin/models`, `POST /admin/models/sync`, `PATCH /admin/models` |
| **Chat** | `GET/POST /chat/conversations`, `POST /chat/conversations/primary` (idempotently ensure the user's unified primary conversation), `GET /chat/conversations/search`, `GET /chat/conversations/{id}` (optional `message_limit` — most-recent-N window instead of full history, B-03), `GET /chat/conversations/{id}/messages?before=&limit=` (page in older messages), `GET /chat/conversations/{id}/export?format=docx|markdown` (download the transcript; default `docx` is a real Word document with the assistant's markdown rendered as headings/lists/code/tables, `Content-Disposition` names the file `chat-<title>.<ext>`; primary chats export the visible session epoch; valid `render_ui` visual answers export via their readable summary), `PATCH /chat/conversations/{id}`, `PATCH /chat/conversations/{id}/mute`, `POST /chat/conversations/{id}/client-tool-result` (desktop client returns an on-demand folder read — idea 17; body `{tool_call_id, ok, filename?, data?(base64), entries?, error?}`), `DELETE /chat/conversations/{id}`, `POST /chat/conversations/{id}/chat` (SSE stream whose detached producer finishes if the client disconnects; accepts either nonblank `message` text or at least one attachment; `has_client_folder` advertises client-served read tools; optional `talk_mode_instruction` adds localized ephemeral system context for that turn; images sent to a known text-only model return `error_type=unsupported_image_input`; topic turns may begin with `topic_update`, `context_preparing`, and `context_update` metadata-only events), `GET/POST /chat/conversations/{id}/ui-actions`, `POST /chat/conversations/{id}/ui-actions/follow-up/{message_id}/stream` (live SSE stream for a newly submitted visual follow-up turn), `POST /chat/conversations/{id}/messages/{mid}/regenerate` (detached SSE; accepts assistant replies and valid `render_ui` visual answers), `POST /chat/conversations/{id}/messages/{mid}/edit` (detached SSE), `POST /chat/conversations/{id}/messages/{mid}/branch`, `PATCH /chat/conversations/{id}/messages/{mid}/star` (idempotent owner bookmark; body `{is_starred: boolean}`, response `{id,is_starred}`; saved user/assistant messages and valid `render_ui` visual answers only, unavailable or unowned messages return 404; message lists/detail/pages include `is_starred`), `DELETE /chat/conversations/{id}/chat` (cancel stream), `GET /chat/models` (includes provider-reported `thinking_levels` and `default_thinking_level` when known), `GET /chat/health/llm` |
| **Topics & Context** | `GET /chat/topics?mode=personal|explore`, `POST /chat/conversations/{id}/topics/switch` (`mode:start` creates a resumable topic thread; `combine` updates context; legacy `switch` advances primary sessions), `PATCH /chat/conversations/{id}/topic` (pin/unpin the active conversation topic with `context_version`), `GET /chat/topics/{topic_id}/context-status`, `GET /chat/conversations/{id}/context`, `POST /chat/conversations/{id}/context/items`, `PATCH /chat/conversations/{id}/context/items/{item_id}`, `POST /chat/conversations/{id}/context/fresh-start`, `GET /chat/topics/{topic_id}/conversations` (owned active threads and the legacy primary for that topic, newest first, `limit` 1..200, default 100), `POST /chat/topics/{topic_id}/archives/{archive_id}/resume` (idempotently promote a closed owned session to a resumable thread while preserving message IDs), `GET /chat/topics/{topic_id}/archives` (list preserved primary-chat session epochs), `GET /chat/topics/{topic_id}/archives/{archive_id}` (read a bounded message page from one owned epoch) |
| **System Prompts** | `GET /system-prompts/templates` (optional `?locale=` query — filters builtins to the requested language when one is seeded for it; user-saved templates always surface), `POST /system-prompts/templates`, `PATCH /system-prompts/templates/{id}`, `DELETE /system-prompts/templates/{id}`, `GET /system-prompts/user-default`, `PUT /system-prompts/user-default`, `POST /system-prompts/generate` (SSE stream) |
| **STT** | `POST /stt/transcribe` (optional `language` form field — ISO code or `"auto"`/omitted for per-clip detection, idea 13), `GET /stt/health` |
| **TTS** | `POST /tts/speak`, `POST /tts/speak/stream` (text is limited to 5,000 characters per request; both take optional `language` — ISO code; swaps in that language's default voice when `voice` doesn't speak it, idea 13), `GET /tts/voices` (each voice carries `language` + ISO `lang_code`; en/es/fr/hi/it/pt), `GET /tts/health` |
| **Read-aloud** | `POST /tts/read-aloud/sessions` (create from message text, voice preferences and language mode; maximum 100,000 characters), `GET /tts/read-aloud/sessions/{id}` (owned session status and prepared segments), `GET /tts/read-aloud/sessions/{id}/events` (SSE progress and terminal status), `GET /tts/read-aloud/sessions/{id}/audio?start_segment=` (continuous MP3 from a prepared segment), `PATCH /tts/read-aloud/sessions/{id}` (playback state and position), `DELETE /tts/read-aloud/sessions/{id}` (cancel), `GET /tts/read-aloud/voices` (curated catalog), `GET /tts/read-aloud/voices/{id}/preview` (voice sample) |
| **Memories** | `POST /memories`, `GET /memories`, `GET /memories/{id}`, `PATCH /memories/{id}`, `DELETE /memories/{id}` |
| **Knowledge Base** | `POST /kb/documents`, `GET /kb/documents`, `GET /kb/documents/{id}`, `DELETE /kb/documents/{id}`, `GET /kb/search` |
| **Virtual Folders** | `GET/POST /folders` (list/create), `PATCH/DELETE /folders/{id}` (edit name/description or delete), `GET/POST /folders/{id}/files` (metadata list/multipart upload with `file` and optional relative `path`), `POST /folders/{id}/text` (create UTF-8 text with `{path,content}`), `GET/PUT /folders/{id}/files/{file_id}/content` (original-byte download/replacement with multipart `{file,revision}`), `GET /folders/{id}/files/{file_id}/text?offset=0&limit=12000` (paged text, revision and `editable` flag), `PUT /folders/{id}/files/{file_id}/text` (`{content,revision}`, 409 on stale edits), `DELETE /folders/{id}/files/{file_id}?revision=N`, `GET /folders/{id}/download` (ZIP), `GET /folders/conversations/{conversation_id}` (attached folders), `PUT/DELETE /folders/conversations/{conversation_id}/{folder_id}` (attach/detach; validates both owners) |
| **Rooms** | `POST /rooms`, `GET /rooms`, `GET /rooms/search`, `GET /rooms/{id}`, `PATCH /rooms/{id}`, `DELETE /rooms/{id}`, `GET /rooms/{id}/members`, `POST /rooms/{id}/members`, `DELETE /rooms/{id}/members/{email}`, `PATCH /rooms/{id}/members/me/mute`, `GET /rooms/{id}/agents`, `POST /rooms/{id}/agents`, `PATCH /rooms/{id}/agents/{id}`, `DELETE /rooms/{id}/agents/{id}`, `GET /rooms/{id}/messages`, `POST /rooms/{id}/chat`, `POST /rooms/{id}/audio-notes` (multipart 16 kHz mono WAV, ≤2 min; transcribes, persists, and starts detached agent turns), `GET /rooms/{id}/audio-notes/{note_id}` (member-only raw playback), `GET /rooms/{id}/export` (`?format=markdown|json|docx`; `docx` renders the transcript as a Word document), `WS /ws/rooms/{room_id}` |
| **Micro-apps** | `POST /microapps/workspace`, `GET /microapps/workspace`, `DELETE /microapps/workspace`, `GET /microapps/apps`, `GET /microapps/houses`, `POST /microapps/houses`, `POST /microapps/agent/chat`, `POST /microapps/agent/abort`, `GET /microapps/changes`, `POST /microapps/publish`, `POST /microapps/revert`; plus non-`/api/v1` reverse proxy `/micro-apps/{app_slug}/{rest:path}` when `MICROAPPS_PROXY_MODE=true` |
| **Workflows** | `POST /workflows` (create a delegated opencode run in `draft`; body `{instruction, mode:"folder"|"research", conversation_id?, room_id?, tool_call_id?, folder_label?}`; an owned conversation imports the launching user message's attachments into the isolated workspace), `GET /workflows?conversation_id=` (hydrate proposal cards after reload), `POST /workflows/{id}/files` (folder mode only: upload a snapshot batch), `POST /workflows/{id}/start` (git-baseline the folder snapshot or attachment-backed research workdir and launch the **detached** run), `POST /workflows/{id}/cancel` (stop a live run: cancels the runner task, terminates its opencode child, records `cancelled`; 409 when the run is not running), `GET /workflows/{id}?since=` (status + progress after the cursor; the poll doubles as the "user is watching" signal that suppresses the completion push), `GET /workflows/{id}/changes` and `POST /workflows/{id}/applied` (folder mode diff/cleanup), `GET /workflows/{id}/output` (completed research mode: markdown summary attachment), `GET /workflows/{id}/outputs?offset=0&limit=20` (owner-scoped generated file metadata, max 50/page), `GET /workflows/{id}/outputs/file?path=` (exact preserved bytes, authenticated attachment download) |
| **MCP (Tools)** | `GET /mcp/tools`, `GET /mcp/servers`, `POST /mcp/servers`, `PATCH /mcp/servers/{id}`, `DELETE /mcp/servers/{id}`, `POST /mcp/servers/{id}/test-connection` |
| **Notifications** | `GET /notifications`, `GET /notifications/unread-count`, `POST /notifications/read-all`, `PATCH /notifications/{id}/read`, `DELETE /notifications/{id}`, `GET /notifications/preferences`, `PATCH /notifications/preferences` |
| **Devices** | `POST /devices/register`, `DELETE /devices/register` |
| **Friends** | `POST /friends/requests`, `POST /friends/requests/{id}/accept`, `POST /friends/requests/{id}/decline`, `GET /friends` (friends + incoming + outgoing), `GET /friends/search?q=` (accepted friends only), `DELETE /friends/{email}`, `POST /friends/{email}/block` (204; replaces any relationship), `DELETE /friends/{email}/block` (blocker only) |
| **Shares** | `POST /shares` (share a style/prompt template with a friend, 400 if not friends or item not owned), `GET /shares/incoming`, `POST /shares/{id}/accept` (materializes an independent copy, deletes the share), `POST /shares/{id}/decline` (204) |
| **Reports** | `POST /reports` (submit a bug/feature report; optional diagnostics: `metadata`, `conversation_id`, `severity: info|warning|error`, `source: frontend|backend`), `GET /reports/mine`; admin triage: `GET /admin/reports?status=` (optional filter), `PATCH /admin/reports/{id}` (status only) |
| **Scheduled Actions** | `POST /scheduled-actions`, `GET /scheduled-actions`, `GET /scheduled-actions/{id}`, `PATCH /scheduled-actions/{id}`, `DELETE /scheduled-actions/{id}` |
| **Styles** | `POST /styles`, `GET /styles` (returns the user's saved styles plus the shared built-ins), `GET /styles/{id}`, `PATCH /styles/{id}` (built-ins: only `is_default` writable — sets a per-user default pointer; content fields 403), `DELETE /styles/{id}` (403 on built-ins) |
| **Usage** | `GET /usage/summary` |
| **Health** | `GET /health` (includes `version` — the release baked in at deploy, `APP_VERSION`) |
| **Version** | `GET /version/latest` (no auth; latest GitHub release for `GITHUB_REPO`, ~5-min cache — tag/notes/assets; feeds Linux, Windows, and Android auto-updaters) |

### Generated visual-answer actions

- `GET /chat/conversations/{id}/ui-actions?tool_call_id=...` returns
  `{available, submissions}` for the owner's saved presentation.
- `POST /chat/conversations/{id}/ui-actions` accepts
  `{tool_call_id, surface_id, action_id, submission_id, values}`. The server
  resolves the saved action and validates values and current tool permissions.
  Returns `{action_id, submission_id, status, values, result}`; status is
  `pending`, `completed`, or `failed`. A completed follow-up's result includes
  `message_id`, `conversation_id`, and `display_text` (also stamped on the user
  message's `meta.ui_display_text` so chat bubbles and exports show the clean
  selected label or field summary rather than internal prompt instructions): its
  user message was saved atomically and its assistant response started
  server-side. Clients must not resend it; instead they may attach to
  `POST /chat/conversations/{id}/ui-actions/follow-up/{message_id}/stream`
  within the 5-second claim window to receive live SSE chunks (404 when already
  claimed or finished, in which case clients fall back to polling recovery).
  Tool results
  contain the existing tool's response or a service-applied proposal result.
- Repeated submissions return the existing record. Changing values after an
  action is claimed returns 409. Old user turns/primary epochs and active
  generation are unavailable for new submissions (409); disabled tools return
  403, unknown resources 404, and invalid fields/arguments 422. Failed and
  pending submissions never execute again. All `ui-actions` endpoints require
  JWT auth.
- Presentation payloads use the existing `tool_result` SSE/message shape with
  `tool_name: render_ui`, `result: {ok:true,presentation:{summary,surface_id,
  components,actions}}`. Layout components reference child IDs, rooted at
  `root`; components follow the shared native catalog. Actions are either
  `follow_up` (`prompt`) or `tool` (`tool`, fixed `arguments`, and `bindings`
  mapping tool argument names to form field names). Each action submits once.
  A batch containing only successful `render_ui` calls ends the turn without
  an assistant text message; its final `done` metadata includes
  `visual_answer:true`, and turn metadata (`thinking`, `kb_sources`,
  `memories_used`, token/timing fields) is stamped onto the `render_ui`
  `tool_result`. The saved tool-result content remains the readable summary
  (used for speech, text-view toggle, and transcript exports).

### Virtual folders

Virtual folders return metadata arrays; file bytes never appear in metadata.

Folder responses include `description`, a purpose/context string (up to 2,000
characters). `POST /folders` accepts `{name,description?}`, defaulting to an empty
description. `PATCH /folders/{id}` accepts name and/or description, preserving
omitted fields; an empty description clears it. Empty patches, explicit nulls,
unknown fields and invalid values return 422.
Limits: 25 MiB/file, 100 MiB and 500 files/folder, 100 folders and 500 MiB/user,
20 folders/chat. Duplicate uploads and file/directory path collisions return 409.
Multipart upload accepts optional `keep_both=true`: if that exact path exists,
the server assigns a unique sibling name such as `report (2).pdf` under its quota
locks. `PUT /folders/{id}/files/{file_id}/content` accepts multipart `file` and
the selected `revision` to replace original bytes (including binary documents),
preserving ID/path and incrementing revision. Stale replacement returns 409;
replacement quotas use the size delta and do not consume another file slot.
Quota overflow returns 413. Empty files are valid. Text edits require genuine
UTF-8 text/source/CSV files; PDF/Office extraction is read-only, with explicit
errors for unsupported/corrupt documents. Creates return 201; deletes return 204.
Spreadsheet text extraction supports XLSX and XLSM, including sheet names and
saved cell values. Macros are not executed and formulas are not recalculated;
the 25 MiB document extraction input limit also applies to XLSM.
The native `virtual_folders` tool adds paginated discovery, metadata updates
(`update_folder` with `folder_id` and name and/or description), read/write, current-chat
attachment and download references; downloads render authenticated buttons in chat.
Operations respect normal conversation tool selection.

Style creation and updates accept optional `system_prompt_content` for inline
instructions. Nonempty content creates a user-owned system prompt template named
after the style, in the same transaction as the style and any default selection.
On update, unchanged content keeps the existing template; changed content creates
a new template without modifying the original or other styles that use it.
Omitted content leaves the template unchanged; explicit null or an empty string
clears its reference (and means no template on creation). Content follows saved
template string constraints, with empty content allowed for clearing. Supplying
both `system_prompt_content` and `system_prompt_template_id`, even as null,
returns 422. Built-in styles still reject content updates with 403. Responses
include `system_prompt_template_id`; clients reload the template list after a save
to obtain any newly created instructions. `is_default` is computed from the
requesting user's `default_style_id` for every response. Reading a style or its
list does not modify style rows, including shared built-ins.

Read-aloud session creation accepts `{text, voice_en, voice_es, language_mode,
start_paragraph?}`. Text over 100,000 characters returns 413. A new session
cancels the user's prior active session. Status includes ordered segments with
`id`, `index`, `paragraph`, `language`, `duration_ms`, and `start_ms`, plus
`generated_duration_ms`, `position_ms`, `total_paragraphs`, `state`, and error
fields. `completed` means synthesis finished; the client tracks playback
completion separately. SSE emits one `segment_ready` event per segment, then
`completed`, `failed`, `cancelled`, or `expired`; keep-alive comments are not
progress events. Audio is one MP3 stream, optionally starting at a prepared
segment. A missing session returns 404, another user's session is hidden as
404, and an owned expired session returns 410 while its tombstone is retained.
`PATCH` accepts `{state: playing|paused|buffering|completed, position_ms,
update_seq}`. `update_seq` rises for each client report; older reports are
ignored so a delayed request cannot undo a pause or backward seek.

### Topic conversation/context behavior

`POST /chat/conversations/primary` ensures the single primary (else legacy thread); `GET ?kind=primary|thread|all` filters. Compiler runs only for primary when `TOPIC_CONTEXT_ENABLED`. Legacy/regenerate/edit/tool loops keep old path.

Primary SSE may prefix 3 metadata-only events (`schema_version:1`) before first token:
`topic_update` (`context_version`, `topic{id,label,parent_id,parent_label,description,pinned}`, `reason`),
`context_preparing` (`context_version`, `state:preparing`, topic),
`context_update` (counts, budget, `pack{id,version,watermark}|null`, `freshness:ready|live|preparing`); `done` includes `context_snapshot`. `GET /chat/conversations/{id}/context` returns high-level synthesized `topic_description`, `context_summary`, and declarative `context_sections` ("Topic Scope & Purpose", "Information Included in Context") rather than raw message transcripts or provenance IDs. A topic switch materializes the compiler's bounded, query-independent baseline first, so this endpoint has real eligible sources and token counts before the first new turn. The compiler renders the validated curated pack, newer grounded assertions, and explicit pins after ownership/deletion/validity/exclusion checks. Hierarchy is context-bearing: selecting a parent considers descendant assertions, while selecting a child considers its ancestor assertions. It uses bounded raw topic evidence only while no eligible curated assertion exists, and marks that state as `preparing`; raw transcripts are not mixed into prepared topic context.

**MCP server scoping.** `mcp_servers.owner_email` splits servers into *global*
(NULL owner, admin-managed) and *personal* (owner = a user). `admin/mcp-servers`
CRUD only sees/touches global servers (404 on personal ones); `mcp/servers` CRUD
only sees/touches the caller's own. `GET /mcp/tools` returns global + the
caller's personal tools; rooms get global-only.

The bundled Ollama MCP tools return bounded source content: `web_search(query,
max_results=3)` accepts 1–5 results with up to 1,200 content characters each.
`web_fetch(url, query="", max_chars=6000, offset=0)` returns query-matched
passages, or sequential pages when query is empty. `max_chars` accepts
500–12,000; `offset` is nonnegative and only used without a query. Results
retain citation URLs, original character counts and explicit truncation flags.
Query mode reports `query_matched`; page mode returns `next_offset` (null at
the end) and at most ten links. These schemas are exposed by `GET /mcp/tools`.

**Delegated workflows (idea 18).** Folder lives only on desktop (idea 17); run works on server snapshot uploaded by client, opencode edits copy, diff is auto-applied — no review gate (`/start` is detached, survives client close, summary → assistant message + FCM). Paths forced inside snapshot (400 on `..`/abs/symlink), `workdir` never serialized, `/changes` returns `base_sha256` for conflict check. Research mode (`scope.mode=research`): no upload/diff, git-init workdir, MCP allowance from conversation, summary → `/output`; leading `/agent` forces it. `POST /workflows` copies attachments to `.garbanzo-workflow-inputs/` (25 MiB/file, 50 MB/run, Unicode-safe) — reserved dir excluded from snapshot/diff.

### Topic thread creation and legacy topic switching

The app sends `mode: "start"` to
`POST /chat/conversations/{id}/topics/switch`. It creates a non-primary
conversation with the selected topic pinned and its eligible baseline context
materialized before returning. The source conversation keeps its messages,
settings, epoch, and topic. A new start of the same topic creates another thread;
retrying a start with the same source and `idempotency_key` returns the original
result. Reusing the key for a different operation or target returns 409.
Model, system prompt, thinking effort, memory/knowledge settings and enabled tools
inherit from the source. Optional `model`, `system_prompt` and `thinking_level`
overrides apply only to `start`; an explicit null clears prompt or effort.
`retain_pinned` copies eligible explicit pins into the new thread. The response
is a `TopicSwitchResponse` with the **new** `conversation_id`.

Topic threads support the context read/mutation endpoints, topic pinning, and
`mode: "combine"` without replacing their message history. They appear in the
regular `kind=thread` conversation list. Supplying an unavailable or foreign
`active_topic_id` to regular conversation creation returns 404.

The compatibility `mode: "switch"` path is still primary-only:

`POST /chat/conversations/{id}/topics/switch` is the single entry point for
changing the active topic in the legacy primary conversation. It performs these
steps in one transaction:

1. **Serialize and replay** — The server locks the primary conversation and
   records the response under the required `idempotency_key`. Repeating the
   same request returns that response; reusing the key for another target is
   a `409 idempotency_key_reused`.
2. **Index the old session** — If `archive: true` (default), a small
   `topic_archives` row records the old topic and `session_epoch`. Original
   message rows remain the authoritative history.
3. **Advance** — The session epoch and context version advance once. Dynamic
   context items are cleared. With `retain_pinned: true` (default), explicitly
   pinned source references remain; otherwise they are cleared too.
4. **Activate** — The owned topic is attached, or the supplied label creates
   one. The topic is marked dirty for the durable consolidation worker; the
   request does not await curator/model work.

The request must provide exactly one of `topic_id` or `label`. `mode: "combine"`
adds a relation without advancing the epoch. The response returns the
authoritative topic, `context_version`, `session_epoch`, `context_status`,
`retained_items`, archive metadata, and the echoed `idempotency_key`.
If the conversation is not primary or the topic is not owned, returns 409/404.

`GET /chat/topics/{topic_id}/archives/{archive_id}` reads preserved history
without changing the current topic or epoch. It returns the latest `limit`
messages in chronological order (`1..200`, default 100); pass the oldest returned
message ID as `before` to page backward. The archive, topic, conversation, and
cursor must all belong to the authenticated user and the archived epoch.

`POST /chat/topics/{topic_id}/archives/{archive_id}/resume` returns a
`ConversationOut`. It locks the owned archive/source and moves only the closed
epoch's original message rows into a normal topic thread. Message IDs, stars,
metadata and evidence links are preserved; historical messages are not re-ingested.
The archive exposes `resumed_conversation_id` and its detail reader follows that
thread. Repeated resume returns the same thread; a deleted target returns 404.
Current epochs and sessions with active replies/workflows return 409. The latest
unarchived primary session stays accessible in the per-topic conversation list.

`GET /chat/conversations/{id}/context` resolves each selected source from its
owned authoritative row and includes a bounded `source_excerpt`, source label
and date, and `source_conversation_id` when the source can be reopened. The add
source UI selects a recent message and sends its ID; IDs are not exposed as a
manual user input. The summary, sections, excerpts, and token count use the same
eligibility policy as prompt compilation; invalid or privacy-deleted rows are
scrubbed instead of being rendered from client-supplied metadata.

`GET /mcp/tools` includes built-in native descriptors under `server_id=__garbo__`
so restricted conversations can enable output retrieval in the tool picker.

**Workflow output retrieval.** Run responses include `session_epoch`,
`artifacts_status` (`pending|ready|error|unavailable`) and `artifacts_error`.
Terminal state and file artifacts commit atomically before research cleanup.
Capture failure preserves the report/workspace and returns an error state.
Historical files deleted before preservation are explicitly unavailable.
`/outputs` returns `{run_id,status,artifacts_status,files:[{id,path,media_type,
size_bytes,sha256}],next_offset}`. Downloads use private/no-store, attachment
disposition and octet-stream; invalid canonical paths return 400, missing or
foreign-owner runs/files 404, unavailable outputs 409. Folder `/changes` and
`/applied` remain unchanged; applying does not discard archived outputs. Pending/failed preservation blocks
workspace discard; startup marks interrupted pending preservation as an error.

Native `workflow_outputs` respects the conversation's enabled-tools whitelist.
Actions: `list_runs` (owner only, optional conversation_id filter), `read_report`,
`list_files`, `read_file`. Reads require `run_id`; file reads require `path`.
Offsets are zero-based; list pages max 50 entries, text pages max 12,000 characters.
Text results include `{content,offset,total_chars,has_more,next_offset}` and file
results identify `representation:extracted_text`. Pages shrink to fit the
configured serialized tool-result budget, preserving the cursor. Running runs,
missing reports, invalid arguments, unavailable files, unsupported binaries and
failed extraction return explicit `{ok:false,error}`. Failed/cancelled reports
are labelled with their actual status. Raw bytes remain downloadable. Document
extraction runs in an isolated process (60s wall time, 30s CPU, 1 GiB address
space), with 250 MiB expanded archive and 25 Mi-character extracted text limits.


Room WebSocket `error` events also report automatic reply-selection failures
after a post has been saved. This error does not mean the user's message was
lost; clients should keep the message and show the error. Topic classification
failures use the existing chat error path, with stale-context errors requiring
a retry rather than silently using obsolete evidence.
