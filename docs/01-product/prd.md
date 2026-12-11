# Product Requirements Document: QuickRead AI

| | |
|---|---|
| **Product name** | QuickRead AI (Fast-Learn PDF Reader) |
| **Version** | 1.0 (MVP) |
| **Target stack** | React (TypeScript), FastAPI (Python), SQLite, ChromaDB, LiteLLM + vLLM (RTX 4070) |

---

## 1. Product Overview & Objective

### Problem Statement

Readers dealing with dense PDFs (textbooks, technical manuals, research papers) spend too much time re-reading paragraphs, flipping back to check definitions, and switching between separate note-taking and AI chat apps.

### Solution

A unified, split-screen web application where users upload PDFs, read them cleanly, capture page-linked notes, and ask context-aware questions powered by a zero-cost local RAG pipeline on a LAN GPU server.

### MVP Success Criteria

- Zero cloud inference cost during normal operation via the LAN RTX 4070.
- End-to-end PDF upload and indexing in under **15 seconds** for a standard 50-page document.
- Every AI response includes clickable page citations that navigate the PDF viewer directly to the source page.
- All uploaded PDFs, notes, and Q&A history persist across browser reloads without requiring user authentication.

---

## 2. User Scope & Non-Goals (MVP)

### In Scope

- Single-tenant / open workspace (no login or authentication).
- Uploading, viewing, selecting, and deleting PDF documents.
- In-app PDF reading with page navigation, zoom, and text selection.
- Creating, editing, and viewing notes linked to specific PDF pages or highlighted text.
- Persistent RAG chat per document with streaming answers and page citations.
- One-click "Learn Quick" prompts (Summarize Page, Explain Selection, Quiz Me).

### Out of Scope (Post-MVP)

- User authentication, multi-user permissions, and role management.
- OCR for scanned/image-only PDFs.
- EPUB, DOCX, or web URL ingestion.
- Cross-document global search/chat (MVP scopes RAG strictly to the active PDF).

---

## 3. System Architecture & Tech Stack

### Frontend

- React 19 + Vite + TypeScript
- Tailwind CSS
- react-pdf (PDF.js)

### Backend

- FastAPI (Python 3.11+), Uvicorn
- PyMuPDF (`fitz`) for text extraction
- LangChain / LlamaIndex, or a lightweight custom RAG pipeline

### Persistence

| Store | Technology | Location | Purpose |
|---|---|---|---|
| Relational DB | SQLite via SQLModel/SQLAlchemy | `./storage/app.db` | Document metadata, notes, chat logs |
| Vector DB | ChromaDB (persistent) | `./storage/chroma_db` | Local embeddings |
| File storage | Local filesystem | `./storage/pdfs/` | Uploaded PDFs |

### AI Inference Layer (LAN Server — RTX 4070 12GB)

| Component | Details |
|---|---|
| AI gateway | LiteLLM Proxy at `http://<LAN-IP>:4000`, exposing OpenAI-compatible `/v1/chat/completions` and `/v1/embeddings` |
| Chat LLM | `Qwen/Qwen2.5-7B-Instruct-AWQ` served via vLLM (`--gpu-memory-utilization 0.75`) |
| Embeddings | `BAAI/bge-small-en-v1.5` served via LiteLLM/FastEmbed (CPU or lightweight container, to preserve GPU VRAM for the KV cache) |

---

## 4. Functional Requirements

### F1. Document Management (Library)

| ID | Requirement | Description |
|---|---|---|
| F1.1 | Upload PDF | User can drag-and-drop or browse to upload `.pdf` files (max size: **50 MB**). |
| F1.2 | Ingestion status | Backend saves the file, extracts text per page, chunks text (~500 chars, 80-char overlap), generates embeddings via LiteLLM, and stores vectors in ChromaDB with metadata (`doc_id`, `page_number`). UI displays processing status (`processing` → `ready` / `failed`). |
| F1.3 | Document list | Home view displays cards/rows of uploaded PDFs showing title, page count, upload date, note count, and chat message count. |
| F1.4 | Select & delete | Clicking a document opens the Reader Workspace. Deleting removes the file, SQLite rows, and ChromaDB vectors. |

### F2. Split-Screen PDF Reader

| ID | Requirement | Description |
|---|---|---|
| F2.1 | Layout | Resizable two-pane layout: PDF Viewer on the left (60% width), Study Assistant (Chat + Notes tabs) on the right (40% width). |
| F2.2 | Navigation controls | Page forward/back buttons, direct page number input, zoom in/out, and fit-to-width. |
| F2.3 | Text selection actions | Highlighting text in the PDF surfaces a floating mini-toolbar with two actions: **Add to Notes** and **Ask AI**. |

### F3. Page-Linked Note Taking

| ID | Requirement | Description |
|---|---|---|
| F3.1 | Create note | User can write a Markdown/plain-text note in the Notes tab. The note automatically tags the current active `page_number` (and optionally captures selected quote text). |
| F3.2 | View & filter notes | Notes are listed chronologically or grouped by page number. Clicking a note's page badge scrolls the PDF viewer to that page. |
| F3.3 | Edit & delete notes | Full CRUD support with immediate persistence to SQLite. |
| F3.4 | Export notes | One-click download of all notes and saved Q&A for the active document as a `.md` file. |

### F4. Persistent RAG Q&A & Fast-Learn Tools

| ID | Requirement | Description |
|---|---|---|
| F4.1 | Scoped retrieval | User questions are embedded via LiteLLM and query ChromaDB filtered strictly by `doc_id` (Top-K = 5 chunks). |
| F4.2 | Grounded streaming answers | FastAPI streams tokens via Server-Sent Events (SSE). The system prompt enforces answering strictly from retrieved chunks and citing sources inline as `[Page X]`. |
| F4.3 | Interactive citations | `[Page X]` is rendered in the chat UI as clickable pills that jump the left PDF viewer to page X. |
| F4.4 | Persistent chat history | Every user question, assistant answer, and list of cited page numbers is saved to SQLite and reloaded automatically when the user reopens that PDF. |
| F4.5 | Quick-Learn action buttons | See below. |

**F4.5 Quick-Learn actions:**

- **Summarize Current Page:** sends the active page text directly to the LLM for a 3-bullet takeaway.
- **Explain Simpler:** re-explains the selected text or last answer using an everyday analogy.
- **Quiz Me:** generates 2 quick comprehension questions based on the current page/section.

---

## 5. Data Models (SQLite Schema)

### `documents`

| Column | Type | Description |
|---|---|---|
| `id` | UUID / String (PK) | Unique document identifier |
| `title` | String | Original filename or user-editable title |
| `file_path` | String | Local path to stored PDF |
| `page_count` | Integer | Total pages extracted via PyMuPDF |
| `status` | String | `processing`, `ready`, `error` |
| `created_at` | DateTime | Upload timestamp |

### `notes`

| Column | Type | Description |
|---|---|---|
| `id` | UUID / String (PK) | Unique note identifier |
| `document_id` | String (FK) | Reference to `documents.id` |
| `page_number` | Integer | Page number where the note was created |
| `quote_text` | Text (nullable) | Highlighted text snippet from the PDF |
| `content` | Text | User's note content |
| `created_at` | DateTime | Creation timestamp |
| `updated_at` | DateTime | Last edit timestamp |

### `chat_messages`

| Column | Type | Description |
|---|---|---|
| `id` | UUID / String (PK) | Unique message identifier |
| `document_id` | String (FK) | Reference to `documents.id` |
| `role` | String | `user` or `assistant` |
| `content` | Text | Message text |
| `citations` | JSON | List of cited page numbers (e.g., `[4, 12]`) |
| `created_at` | DateTime | Message timestamp |

---

## 6. API Specification (FastAPI)

| Method | Endpoint | Description |
|---|---|---|
| `POST` | `/api/documents/upload` | Upload PDF, save to disk, trigger background chunking & Chroma indexing |
| `GET` | `/api/documents` | List all uploaded documents with status and metadata |
| `GET` | `/api/documents/{doc_id}` | Get single document details + raw PDF stream URL |
| `DELETE` | `/api/documents/{doc_id}` | Delete PDF file, SQLite records, and ChromaDB collection entries |
| `GET` | `/api/documents/{doc_id}/notes` | Fetch all saved notes for a document |
| `POST` | `/api/documents/{doc_id}/notes` | Create a new page-linked note |
| `PUT` | `/api/notes/{note_id}` | Update an existing note |
| `DELETE` | `/api/notes/{note_id}` | Delete a note |
| `GET` | `/api/documents/{doc_id}/chat` | Retrieve full saved Q&A history for a document |
| `POST` | `/api/documents/{doc_id}/chat` | Submit a question (with optional `current_page` / `selected_text`), stream SSE response, save Q&A |

---

## 7. Non-Functional Requirements

| Category | Requirement |
|---|---|
| **Latency** | First token streamed in < 1.5 s over LAN; embedding ingestion < 300 ms per page. |
| **Resilience** | If the LAN vLLM server is unreachable, LiteLLM automatically routes requests to a configured fallback API key (e.g., Gemini Flash / OpenAI) or the UI shows a clear status banner. |
| **Portability** | Entire application stack containerized via `docker-compose.yml`, with persistent volumes mapped to `./storage`. |

---

## 8. Milestones & Delivery Plan

1. **Milestone 1 — Infra & AI Gateway:** Configure vLLM + LiteLLM on the RTX 4070 server and verify the `/v1/chat/completions` and `/v1/embeddings` endpoints.
2. **Milestone 2 — Backend Core:** Build the FastAPI app, SQLite models, PyMuPDF chunker, ChromaDB ingestion, and SSE streaming RAG endpoint.
3. **Milestone 3 — Frontend Reader:** Build the React document library, split-screen react-pdf viewer, and clickable citation jump logic.
4. **Milestone 4 — Notes & Study Aids:** Wire up page-linked notes CRUD, the floating text-selection popover, quick-study buttons, and Markdown export.
