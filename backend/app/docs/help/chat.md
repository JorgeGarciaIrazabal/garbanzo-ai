# Chat

## How much context can a chat use?
The server allows up to 300,000 tokens in total for instructions, conversation
history, tool results and the generated response. Models with smaller context
windows use their supported maximum. The context indicator shows the effective
window for your model; your administrator can configure a different ceiling.

## How do I start a new conversation?
Press **New Chat** at the top of the conversation list (the left sidebar on
desktop, the drawer on mobile).

## Do conversations sync across my devices?
Yes. While the app is open, the conversation list and the chat you are viewing
refresh automatically within about ten seconds of a change made on another
signed-in device. Returning to the app also refreshes them immediately. A reply
that is currently streaming on the local device is left untouched.

## What happens if I lose internet while the assistant is replying?
The response keeps generating on the server. The chat keeps any text you
already received and shows a small connection status instead of an error. Once
your device is online again, the completed response appears automatically; you
do not need to resend the message or regenerate the answer.

## How do I send a message?
Type in the input bar and press Enter (or the send button). While the
assistant is replying you can press the stop button to cancel generation.

## What do / and # do in the input bar?
Typing `/` at the start of a word suggests prompt templates and the **Agent**
command. Picking a template pastes its content into the field. Use `/agent`
followed by a task to force the autonomous agent instead of a normal chat
response. Typing `#`
suggests available tools; picking one inserts a `#tool_name` mention that
nudges the assistant to use that tool for your request. Use the arrow keys
and Enter (or tap) to pick a suggestion; Esc dismisses it.

## What happens when the assistant reaches its research limit?
The assistant answers from the results it has already collected and explains
any gaps. You do not need to send **Continue** to get that answer. If the model
returns no answer, the app automatically tries once more. If it still cannot
answer, the app shows an error rather than claiming the request was completed.

## Can answers include interactive visuals?
Yes. In main chat, the assistant automatically uses charts, comparison cards,
tables, metrics, timelines, checklists or forms when they make an answer easier
to understand or use. It can also show recommendations and caveats in callouts,
key-value details, progress indicators and expandable explanations. The visual
contains the answer, including its conclusion, without repeating it underneath. Simple answers stay as text. You can also explicitly ask
for a visual comparison, a chart of uploaded data, or an interactive plan.

Cards and forms adapt to the available space on phones and desktops, including
larger text sizes. Tables turn into labeled records on smaller screens; you can
filter, sort, **Copy CSV**, **Expand table** on wider screens, or use **Show
more rows** for longer results. Show or hide chart series, scroll dense charts
sideways, expand chart data or supporting details, pick dates with the calendar
selector in forms, or check items in a plan without sending another message.
Checklist progress stays intact while you browse the chat, though local
interactions and unsubmitted form edits are not synced across devices.

A form's labeled Submit button applies the stated action immediately, without
another confirmation. Each action can be submitted once. Completed results (and
links to any newly created room or item) remain visible when you reopen the
conversation. Choices send a contextual follow-up and stream the assistant's
reply live; unclicked follow-up choices on earlier turns step aside once the
conversation moves on, while older unsubmitted forms stay visible in read-only
mode.

If a connection fails during submission, use **Check submission status** to
inspect the saved outcome. Pending or failed submissions do not run again
automatically. Visual answers support **Star message**, **Regenerate**,
**Branch**, **View as text** / **View visual**, Copy, Listen, automatic
read-aloud, and Talk Mode using the visual answer's readable summary.

## How do I attach images or files?
Use the paperclip (**Attach photos or files**) next to the input bar, or paste
an image straight from the clipboard: copy a screenshot and press **Ctrl+V**
(**Cmd+V** on macOS) while the composer is focused. The image is attached for
you, ready to send. Pasting normal text still just inserts the text, and a
pasted image goes through the same checks as a picked one.
Images
are sent to vision-capable models; documents (PDF, text, etc.) have their
text extracted and included with your message. You can send an attachment by
itself or add instructions in the message field first.
New chats use the vision-capable GLM 5.3 Flash model by default. If you switch
to a text-only model, the app opens a warning with enabled **Vision** choices:
**GLM 5.3 Flash** for faster, lower-cost responses or **Kimi K3.1 Pro** for smarter,
higher-cost responses. Choosing one switches and retries automatically. Only
the current conversation's model changes: your selected style and its prompt
and settings, tools, and original attachment stay in place. If neither preferred
model is enabled, the warning offers another compatible Vision model when one
is available.
Pictures larger than 3 MB are automatically resized before they are attached.
Their format is preserved when possible; an oversized WebP is converted to PNG.
Filenames and extracted document text preserve accents, ñ, and other Unicode
characters.

On Android, you can also choose **Garbanzo AI** from another app's Share menu.
Shared pictures, files, and any accompanying text are staged in the chat
composer so you can review them and add instructions before sending.

Documents and other non-image attachments accept up to 25 MiB per file.
XLSX and XLSM attachments use saved cell values for their spreadsheet preview.

## How do I include a folder in a chat? (desktop)
On the desktop app, open the paperclip menu and choose **Folder**, or drag a
folder onto the chat. The assistant can then read files inside that folder on
demand (PDFs, spreadsheets, Word/PowerPoint, code, and plain text) as you ask
about them — it reads them only when relevant, and shows which file it is
reading. Access is strictly sandboxed: the assistant can **never** read
anything outside the folder you attached, and it never modifies those files on
its own — to change them, see delegating a task below. A chip above the input
bar shows the attached folder; tap its **×** to detach it. This option is
desktop-only — web can't reach your files.

XLSX and macro-enabled XLSM spreadsheets are read as sheet names and saved cell
values. Macros are not run and formulas are not recalculated. Live-folder reads
are limited to 25 MiB per file.

## Can the assistant change files in my folder?
Not directly, but it can hand the job to an agent that does. When you ask for
something big — "refactor this module", "add tests across the package", "fix
every occurrence of X" — the assistant **delegates the task** to an autonomous
coding agent, and an activity card appears in the chat. Expand it to watch
grounded milestones such as researching, reviewing
files, updating code, and checking the result. Raw agent reasoning is not
shown; the status is based on actions the agent actually performed.

Your own files are never at risk *while it works*: the app uploads a **copy** of
the attached folder and the agent only ever touches that copy. When it finishes,
the resulting changes are **written straight into your folder** — no review step
in between. There is no built-in undo yet, so keep anything precious under
version control (or a backup) if you want an easy way back.

Three things worth knowing:

- **It keeps running if you close the app.** The work happens on the server,
  so you can carry on elsewhere. If the app is closed when it finishes you
  get a notification; if you're still in the app you don't — the progress
  line and the summary in the conversation already tell you.
- **You can watch what it's doing, and stop it.** The progress line always
  names the current action ("Running `npm test`", "Editing parser.py") and how
  long since the agent last reported anything, so a run that is thinking hard
  looks different from one that has stalled. Expand it for the full history
  with per-step timings. An agent that has genuinely gone quiet for ten minutes
  is ended automatically; one that is still working can run for up to three
  hours by default. Your server administrator can configure both limits. Press
  the stop button on the progress line to end a run yourself.
- **Your edits win.** If you change one of those files yourself while the agent
  is working, that file is reported as a conflict and skipped rather than
  overwritten.
- **Big folders are trimmed.** Hidden files, `.git`, and `node_modules` are
  never uploaded, and files over 25 MiB are skipped. Expanding the progress
  line tells you when something was left out — the agent can't act on what
  it never received.

## Can I use the agent without attaching a folder?
Yes. Ask for deep research or another complex, multi-step task and the
assistant can delegate it with no folder attached. To force delegation, start
the message with `/agent`, for example `/agent deep research on the 2026 World
Cup`.

Folderless work runs in a private server workspace, can use web research
and the MCP tools allowed in this conversation, and keeps running if you close
the app. It never reads or writes files on your device, so it works on web and
Android as well as desktop. When it finishes, use **Download** on the progress
line to export the markdown report (share sheet on web/Android, Save As on
desktop).

## Can chat read an agent's report and generated files?
Yes. Ask a follow-up such as “explain the report” or “read the spreadsheet the
agent created.” Chat can retrieve the complete report and preserved output files
without asking you to paste them. Enable **workflow_outputs** in tool selection
if you have restricted the conversation's tools. Reports and files remain
available after the run finishes and after you reopen the app. A completion
stays in the topic that launched it; you can explicitly ask chat to find earlier
runs after switching topics.
Completion messages show the result; chat handles report and file retrieval
internally without requiring run IDs or tool commands from you.
A **Workflow finished** notice stays above the message composer until you
dismiss it. Select **View result** to read the result even after many more
messages. Dismissal is saved on this device; old-topic completions do not
interrupt a fresh topic.

Text, PDF and supported Office documents can be read as extracted text. Binary
files without a text representation remain available as downloads. Failed or
cancelled runs may contain partial results. If preservation or extraction fails,
chat reports the error. Files deleted by runs completed before output
preservation was added cannot be recovered, although saved reports remain
readable.

## How do I export a conversation?
Open a thread's **⋮** menu in the sidebar and choose **Download transcript**,
then pick a format:

- **Word document (.docx)** — a real Word file, one heading per turn, with
  headings, lists, code blocks, and tables from the assistant's replies kept
  as real Word structure, so you can open and edit it in Word.
- **Markdown (.md)** — plain text, for pasting into a note or wiki.

The download always contains the thread's **full** history, not just the part
scrolled into view, and it names the file after the thread title. Visual
answers are included via their readable summary, while internal tool calls and
raw tool results are left out of the transcript (a closing line says how many
were skipped). On desktop you get a Save As dialog; on web and Android, the
share sheet.

If you attach files to the same message that launches the agent, the agent gets
private input copies in its workspace in both folder and folderless mode. Those
copies never overwrite the originals and are not included in changes written
back to an attached folder. Each delegated input file is limited to 25 MiB. If an
older app version did not retain the original bytes, attach the file again.

## Can it work on slides, spreadsheets, or images?
Your files come back **byte-for-byte intact** — a `.xlsx` or `.pptx` the agent
changed is still a valid, openable file, and binary files it didn't touch are
left alone. What's limited is how well the agent can *understand* them: it
reads files as text, so it can't view a slide deck the way you do. It works
best on code and text formats. It can still handle office files by scripting
them (for example with a spreadsheet library), but treat that as something to
review carefully rather than assume.

One practical limit: files over 25 MiB aren't uploaded at all — which many real
decks exceed. The agent can still produce one (its output is written to your
folder on completion), but anything over 25 MiB it generates is reported as
skipped rather than written.

## How do I dictate a message?
Press the microphone button in the input bar and speak; the recording is
transcribed into the input field. For fully hands-free conversation, see
Talk Mode.

## How do I edit a message I already sent?
Hover (or long-press) your message and choose **Edit**. Editing rewrites the
message, removes everything after it, and reruns the conversation from that
point (**Save & rerun**).

## How do I get a different answer?
Use **Regenerate** on the assistant's reply — it deletes that response and
generates a new one.

## How do I branch a conversation?
Use the fork button on any message to start a new conversation that shares
history up to that point. The original conversation is untouched.

## How do I bookmark a message?
Choose **Star message** below a saved user message or assistant reply. The
filled star stays visible and the bookmark survives reloads. Choose
**Unstar message** to remove it. A reply becomes available to star after it
finishes streaming. This bookmarks the message; it does not create a memory
or pin a source in Active Context. Copies in a new branch start unstarred.

## How do I search my conversations?
Use the search icon above the conversation list. Results match titles and
message content.

## How do I pin a conversation?
Open the conversation's context menu in the list and choose **Pin**. Pinned
conversations stay at the top. **Unpin** the same way.

## How do I mute a conversation?
Open the conversation's context menu and choose **Mute** — pick a duration
or mute forever. Muted conversations post normally but send no
notifications. A "Muted" badge shows in the list; unmute from the same menu.

## How do I delete a conversation?
From the conversation's context menu, choose **Delete conversation**. This
permanently removes the conversation and its messages.

## What is the context window indicator?
A small gauge near the input showing how much of the model's context the
conversation uses. Long conversations are automatically summarized in the
background so they keep fitting; the summary is shown in the chat as a
collapsible block.

## Why does the assistant know today's date or my location?
Every message includes background context: the current time, your local
timezone (reported automatically by the app), and — only if you enabled it
in Settings — your approximate (neighbourhood-level) location. See the
Settings guide for location sharing.
