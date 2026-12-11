# Product Backlog — User Stories (QuickRead AI MVP)

User stories derived from [prd.md](../01-product/prd.md). Each story links to its implementation tasks in [functional-tasks.md](../03-tasks/functional-tasks.md) or [non-functional-tasks.md](../03-tasks/non-functional-tasks.md).

**Persona — Reader:** a student, engineer, or researcher working through dense PDFs (textbooks, manuals, papers) who wants to understand material quickly without switching between apps.

**Priority:** all stories are MVP scope. *Must* = required for the MVP success criteria; *Should* = in the MVP but can slip to the end of its milestone.

**Story ID format:** `US-<epic>.<n>`

---

## Backlog Summary

| ID | Story | Epic | Milestone | Priority | Tasks |
|---|---|---|---|---|---|
| US-0.1 | AI gateway on the LAN GPU | Infrastructure | M1 | Must | NF1 |
| US-0.2 | Fallback when the GPU server is down | Infrastructure | M1–M2 | Should | NF3 |
| US-1.1 | Upload a PDF | Library | M2–M3 | Must | F1.1 |
| US-1.2 | See processing status | Library | M2–M3 | Must | F1.2 |
| US-1.3 | Browse my library | Library | M3 | Must | F1.3 |
| US-1.4 | Open a document | Library | M3 | Must | F1.4 |
| US-1.5 | Delete a document | Library | M2–M3 | Must | F1.4, NF5 |
| US-2.1 | Read side by side with the assistant | Reader | M3 | Must | F2.1 |
| US-2.2 | Navigate and zoom | Reader | M3 | Must | F2.2 |
| US-2.3 | Act on selected text | Reader | M4 | Must | F2.3 |
| US-3.1 | Write a page-linked note | Notes | M4 | Must | F3.1 |
| US-3.2 | Save a highlighted quote as a note | Notes | M4 | Must | F3.1, F2.3 |
| US-3.3 | Review notes and jump to their page | Notes | M4 | Must | F3.2 |
| US-3.4 | Edit and delete notes | Notes | M4 | Must | F3.3 |
| US-3.5 | Export notes and Q&A | Notes | M4 | Should | F3.4 |
| US-4.1 | Ask a question about the document | AI Q&A | M2–M3 | Must | F4.1, F4.2 |
| US-4.2 | Jump to cited pages | AI Q&A | M3 | Must | F4.3 |
| US-4.3 | Ask about a selection | AI Q&A | M4 | Must | F2.3, F4.1 |
| US-4.4 | Keep my chat history | AI Q&A | M2–M3 | Must | F4.4 |
| US-5.1 | Summarize the current page | Quick-Learn | M4 | Must | F4.5 |
| US-5.2 | Explain it simpler | Quick-Learn | M4 | Should | F4.5 |
| US-5.3 | Quiz me | Quick-Learn | M4 | Should | F4.5 |
| US-6.1 | Fast indexing and answers | Quality | M2–M4 | Must | NF2 |
| US-6.2 | Run the whole stack with one command | Quality | M4 | Should | NF6 |

---

## Epic 0 — Infrastructure

### US-0.1 AI gateway on the LAN GPU

> **As the** app operator, **I want** chat and embedding models served from my LAN RTX 4070 behind one OpenAI-compatible gateway, **so that** the app has zero cloud inference cost.

**Acceptance criteria**
- Given vLLM and LiteLLM are running, when the backend calls `/v1/chat/completions` and `/v1/embeddings` on the gateway, then both return valid responses.
- Gateway URL and model names are configurable, not hard-coded.
- No cloud provider is called during normal operation.

### US-0.2 Fallback when the GPU server is down

> **As a** reader, **I want** the app to keep working or tell me clearly when the AI server is unavailable, **so that** I'm never left staring at a chat that silently fails.

**Acceptance criteria**
- Given the LAN server is unreachable, when I ask a question, then LiteLLM routes to the configured fallback provider, **or** the UI shows a clear status banner.
- Reading and notes keep working while AI is unavailable.

---

## Epic 1 — Document Library

### US-1.1 Upload a PDF

> **As a** reader, **I want** to drag and drop or browse to upload a PDF, **so that** I can start studying it in the app.

**Acceptance criteria**
- I can upload by drag-and-drop or the file picker.
- `.pdf` files up to 50 MB are accepted.
- Non-PDF files and files over 50 MB are rejected with a clear message.
- The new document appears in my library immediately.

### US-1.2 See processing status

> **As a** reader, **I want** to see whether my PDF is still processing, ready, or failed, **so that** I know when I can ask questions about it.

**Acceptance criteria**
- A new upload shows `processing`, then changes to `ready` or `error` without a manual reload.
- A failed document shows `error` and is not left stuck in `processing`.
- AI chat is available only once the document is `ready`.

### US-1.3 Browse my library

> **As a** reader, **I want** to see all my uploaded PDFs with key details, **so that** I can find what I'm studying and see how far I've got.

**Acceptance criteria**
- Each document shows title, page count, upload date, note count, and chat message count.
- The library looks the same after a browser reload.

### US-1.4 Open a document

> **As a** reader, **I want** to click a document to open it in the reader, **so that** I can pick up where I left off.

**Acceptance criteria**
- Clicking a document opens the Reader Workspace with that PDF loaded.
- Its notes and chat history are loaded automatically.

### US-1.5 Delete a document

> **As a** reader, **I want** to delete a document I no longer need, **so that** my library stays tidy and storage is freed.

**Acceptance criteria**
- I'm asked to confirm before deleting.
- After deletion, the PDF file, its notes, its chat history, and its search index are all removed.
- The document no longer appears in the library.

---

## Epic 2 — Split-Screen Reader

### US-2.1 Read side by side with the assistant

> **As a** reader, **I want** the PDF and my study assistant side by side, **so that** I can read, take notes, and ask questions without switching apps.

**Acceptance criteria**
- The PDF is on the left (60%) and the Study Assistant on the right (40%) by default.
- I can drag the divider to resize the panes.
- The assistant has **Chat** and **Notes** tabs.

### US-2.2 Navigate and zoom

> **As a** reader, **I want** to move between pages and adjust zoom, **so that** I can read comfortably and get to any section quickly.

**Acceptance criteria**
- Previous/next buttons move one page.
- Typing a page number jumps directly to that page.
- Zoom in, zoom out, and fit-to-width work.

### US-2.3 Act on selected text

> **As a** reader, **I want** a small toolbar to appear when I highlight text, **so that** I can save it or ask about it in one click.

**Acceptance criteria**
- Selecting text in the PDF shows a floating toolbar near the selection.
- The toolbar offers **Add to Notes** and **Ask AI**.
- The toolbar disappears when the selection is cleared.

---

## Epic 3 — Page-Linked Notes

### US-3.1 Write a page-linked note

> **As a** reader, **I want** my notes automatically tagged with the page I'm on, **so that** I always know where each note came from.

**Acceptance criteria**
- I can write a note in Markdown or plain text in the Notes tab.
- The note is tagged with the current page number automatically.
- The note persists after a browser reload.

### US-3.2 Save a highlighted quote as a note

> **As a** reader, **I want** to save highlighted text as a note, **so that** I can capture key passages with my own comments.

**Acceptance criteria**
- Choosing **Add to Notes** on a selection opens a new note with the quote and page number filled in.
- I can add my own text before saving.
- The saved note displays the quote separately from my comment.

### US-3.3 Review notes and jump to their page

> **As a** reader, **I want** to browse my notes by date or by page and jump to the page a note refers to, **so that** I can revisit context quickly.

**Acceptance criteria**
- Notes can be viewed chronologically or grouped by page.
- Clicking a note's page badge moves the PDF viewer to that page.

### US-3.4 Edit and delete notes

> **As a** reader, **I want** to edit or delete my notes, **so that** they stay accurate as my understanding improves.

**Acceptance criteria**
- I can edit a note inline; changes save immediately and update the "last edited" time.
- I can delete a note; it's removed immediately.
- Changes persist after a reload.

### US-3.5 Export notes and Q&A

> **As a** reader, **I want** to download my notes and Q&A for a document as Markdown, **so that** I can review or reuse them outside the app.

**Acceptance criteria**
- One click downloads a `.md` file for the active document.
- The file contains every note (with page number and quote) and the saved Q&A.

---

## Epic 4 — AI Q&A

### US-4.1 Ask a question about the document

> **As a** reader, **I want** to ask questions and get answers grounded in this PDF, **so that** I can understand it without hunting through pages.

**Acceptance criteria**
- Answers stream in token by token.
- Answers use only content from the active document (no other documents, no outside facts presented as from the document).
- If the document doesn't contain the answer, the assistant says so.
- Every answer cites its sources as `[Page X]`.

### US-4.2 Jump to cited pages

> **As a** reader, **I want** to click a citation in an answer to go to that page, **so that** I can verify the answer against the source.

**Acceptance criteria**
- `[Page X]` citations appear as clickable pills, including while the answer is streaming.
- Clicking a pill moves the PDF viewer to page X.

### US-4.3 Ask about a selection

> **As a** reader, **I want** to ask the AI about text I've highlighted, **so that** I get help with exactly the passage I'm stuck on.

**Acceptance criteria**
- Choosing **Ask AI** on a selection opens the Chat tab with the selection attached.
- The answer takes the selected text and current page into account.

### US-4.4 Keep my chat history

> **As a** reader, **I want** my questions and answers saved per document, **so that** I can come back later and review them.

**Acceptance criteria**
- Reopening a document shows its full chat history in order.
- Citation pills in past answers still work.
- History for one document never appears in another.

---

## Epic 5 — Quick-Learn Tools

### US-5.1 Summarize the current page

> **As a** reader, **I want** a one-click 3-bullet summary of the page I'm on, **so that** I can grasp the key points before reading in detail.

**Acceptance criteria**
- The **Summarize Page** button produces exactly 3 bullet takeaways for the current page.
- The summary streams into the chat and is saved to history.

### US-5.2 Explain it simpler

> **As a** reader, **I want** a simpler explanation using an everyday analogy, **so that** I can understand difficult concepts.

**Acceptance criteria**
- **Explain Simpler** re-explains my selected text, or the last answer if nothing is selected.
- The explanation uses an everyday analogy.
- The result is saved to chat history.

### US-5.3 Quiz me

> **As a** reader, **I want** quick comprehension questions on what I just read, **so that** I can check that I actually understood it.

**Acceptance criteria**
- **Quiz Me** generates 2 comprehension questions about the current page/section.
- The questions are saved to chat history.

---

## Epic 6 — Quality

### US-6.1 Fast indexing and answers

> **As a** reader, **I want** uploads to be ready quickly and answers to start almost instantly, **so that** the tool feels faster than reading on my own.

**Acceptance criteria**
- A standard 50-page PDF is uploaded and indexed in under 15 seconds.
- Embedding takes under 300 ms per page.
- The first answer token appears in under 1.5 seconds over the LAN.

### US-6.2 Run the whole stack with one command

> **As the** app operator, **I want** to start the app with Docker Compose and keep data in `./storage`, **so that** setup is simple and my documents survive restarts.

**Acceptance criteria**
- `docker compose up` starts the frontend and backend.
- PDFs, the database, and the vector index persist in `./storage` across restarts.
