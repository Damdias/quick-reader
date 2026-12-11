# Functional Tasks — QuickRead AI MVP

Task breakdown of the functional requirements in [prd.md](../01-product/prd.md) §4. Each task references its PRD requirement ID. Non-functional work is tracked separately in [non-functional-tasks.md](non-functional-tasks.md).

**Milestone mapping:** F1 + F4 backend → Milestone 2 · F1–F2 + F4.3 UI → Milestone 3 · F2.3, F3, F4.5 → Milestone 4

---

## F1. Document Management (Library)

### F1.1 Upload PDF

- [ ] `POST /api/documents/upload` endpoint accepting multipart `.pdf` uploads
- [ ] Reject non-PDF files and files over **50 MB** with a clear error
- [ ] Save file to `./storage/pdfs/` and create a `documents` row with status `processing`
- [ ] Frontend drag-and-drop zone and "browse" file picker
- [ ] Show upload progress and validation errors in the UI

**Acceptance:** a valid PDF up to 50 MB uploads and appears in the library; invalid files are rejected with a visible message.

### F1.2 Ingestion & Status

- [ ] Background task triggered after upload
- [ ] Extract text per page with PyMuPDF; store `page_count`
- [ ] Chunk text (~500 chars, 80-char overlap), keeping `page_number` on every chunk
- [ ] Generate embeddings via LiteLLM `/v1/embeddings`
- [ ] Store vectors in ChromaDB with metadata `doc_id`, `page_number`
- [ ] Set status to `ready` on success or `error` on failure
- [ ] UI polls or refreshes status and shows `processing` / `ready` / `error` badges

**Acceptance:** after upload the document moves from `processing` to `ready`, and its chunks are queryable in Chroma by `doc_id`.

### F1.3 Document List

- [ ] `GET /api/documents` returning title, page count, upload date, status, note count, chat message count
- [ ] Home view rendering documents as cards/rows with those fields

**Acceptance:** the home view lists every uploaded document with correct counts after a page reload.

### F1.4 Select & Delete

- [ ] `GET /api/documents/{doc_id}` returning details and a PDF stream URL
- [ ] Clicking a document opens the Reader Workspace
- [ ] `DELETE /api/documents/{doc_id}` removing the PDF file, the `documents`/`notes`/`chat_messages` rows, and all Chroma vectors for that `doc_id`
- [ ] Delete action in the UI with a confirmation prompt

**Acceptance:** after delete, nothing for that document remains on disk, in SQLite, or in Chroma.

---

## F2. Split-Screen PDF Reader

### F2.1 Layout

- [ ] Resizable two-pane layout: PDF viewer left (60% default), Study Assistant right (40% default)
- [ ] Study Assistant with **Chat** and **Notes** tabs

### F2.2 Navigation Controls

- [ ] Render PDF with react-pdf (PDF.js)
- [ ] Previous/next page buttons
- [ ] Direct page-number input
- [ ] Zoom in / zoom out / fit-to-width
- [ ] Shared "current page" state that other components (notes, chat, citations) can read and set

**Acceptance:** user can move to any page and zoom; other panes can programmatically jump the viewer to a page.

### F2.3 Text Selection Actions

- [ ] Detect text selection in the PDF text layer
- [ ] Floating mini-toolbar near the selection with **Add to Notes** and **Ask AI**
- [ ] **Add to Notes** opens a new note prefilled with the quote and current page
- [ ] **Ask AI** opens the Chat tab with the selection attached as `selected_text`

---

## F3. Page-Linked Note Taking

### F3.1 Create Note

- [ ] `POST /api/documents/{doc_id}/notes` (fields: `page_number`, optional `quote_text`, `content`)
- [ ] Note editor in the Notes tab (Markdown/plain text)
- [ ] Auto-tag the note with the current page; attach the quote if created from a selection

### F3.2 View & Filter Notes

- [ ] `GET /api/documents/{doc_id}/notes`
- [ ] Toggle between chronological view and grouped-by-page view
- [ ] Page badge on each note that jumps the viewer to that page

### F3.3 Edit & Delete Notes

- [ ] `PUT /api/notes/{note_id}` (updates `content`, `updated_at`)
- [ ] `DELETE /api/notes/{note_id}`
- [ ] Inline edit and delete in the UI, persisted immediately

**Acceptance:** created, edited, and deleted notes are reflected after a page reload.

### F3.4 Export Notes

- [ ] Generate a `.md` file with all notes (with page numbers and quotes) and saved Q&A for the active document
- [ ] One-click download button

---

## F4. Persistent RAG Q&A & Fast-Learn Tools

### F4.1 Scoped Retrieval

- [ ] Embed the user question via LiteLLM
- [ ] Query ChromaDB filtered by `doc_id`, Top-K = 5
- [ ] Include `current_page` / `selected_text` in the prompt context when provided

### F4.2 Grounded Streaming Answers

- [ ] `POST /api/documents/{doc_id}/chat` streaming tokens via SSE
- [ ] System prompt: answer only from retrieved chunks; cite inline as `[Page X]`
- [ ] Each chunk passed to the LLM labelled with its page number
- [ ] Frontend SSE client rendering tokens as they arrive

### F4.3 Interactive Citations

- [ ] Parse `[Page X]` tokens in assistant messages (including while streaming)
- [ ] Render them as clickable pills that jump the PDF viewer to page X

### F4.4 Persistent Chat History

- [ ] Save the user message before streaming and the assistant message after the stream completes
- [ ] Extract cited page numbers into `chat_messages.citations`
- [ ] `GET /api/documents/{doc_id}/chat`; load history when the document is opened

**Acceptance:** reopening a document shows its full Q&A history with working citation pills.

### F4.5 Quick-Learn Action Buttons

- [ ] **Summarize Current Page:** send the active page's text directly to the LLM (no retrieval) for a 3-bullet takeaway
- [ ] **Explain Simpler:** re-explain the selected text, or the last answer if nothing is selected, with an everyday analogy
- [ ] **Quiz Me:** generate 2 comprehension questions about the current page/section
- [ ] Buttons in the Chat tab; results stream and save like normal chat messages
