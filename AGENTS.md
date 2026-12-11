# AGENTS.md

Instructions for any AI coding agent working in this repository (Claude Code, Codex, Cursor, Gemini CLI, Copilot and others). This is the single source of project instructions: tool-specific files such as `CLAUDE.md` import or point to it and add only tool-specific setup.

## Project status

Pre-implementation. No code, build tooling, or tests exist yet. Once they do, add the real build, lint, and test commands here (including how to run a single test) and remove this note.

**QuickRead AI** is a split-screen PDF reader with page-linked notes and a document-scoped RAG chat backed by a local LAN GPU. Work follows the PRD milestones in order: (1) LAN inference gateway, (2) FastAPI backend core, (3) React reader, (4) notes and study aids.

## Docs map

Start at [docs/README.md](docs/README.md). In short:

- [docs/01-product/prd.md](docs/01-product/prd.md): the MVP PRD, the source of truth for requirements.
- [docs/02-backlog/user-stories.md](docs/02-backlog/user-stories.md): user stories (US-x.y) with acceptance criteria and links to tasks.
- [docs/03-tasks/functional-tasks.md](docs/03-tasks/functional-tasks.md) (F1–F4) and [docs/03-tasks/non-functional-tasks.md](docs/03-tasks/non-functional-tasks.md) (NF1–NF7): task checklists. Tick items off as they are completed.
- [docs/04-sprints/sprint-0.md](docs/04-sprints/sprint-0.md): the current sprint (sprints are 5 working days).
- [docs/05-architecture/overview.md](docs/05-architecture/overview.md) and [docs/05-architecture/adr/](docs/05-architecture/adr/README.md): architecture beyond the PRD, and decision records.

## Development workflow

Story-driven with acceptance tests, in two phases kept in separate sessions. The docs are the handoff between phases; don't rely on earlier chat history.

- **Phase 1, analysis and architecture:** make a story's acceptance criteria testable and record decisions. Procedures: [refine-story](.claude/skills/refine-story/SKILL.md), [write-adr](.claude/skills/write-adr/SKILL.md).
- **Phase 2, implementation:** one story per fresh session. Write the acceptance tests first, then the code, then tick `docs/03-tasks/`. Procedure: [implement-story](.claude/skills/implement-story/SKILL.md).

These procedure files are plain Markdown. Agents without a skills feature should read and follow them directly, reading `$ARGUMENTS` as the story ID or title being worked on.

## Change scope

- Change only what the current story or request needs. No drive-by refactors, renames, reformatting, or comment rewrites in code you are not otherwise changing.
- Don't add a dependency, a new top-level folder, or a new service without saying why and asking first.
- Before calling work done, list every file you changed. If one is outside the story's scope, explain why or revert it.
- Prefer reading a specific section (PRD §n, one story, one ADR) over reading whole documents.
- When editing `docs/`, follow [.claude/rules/docs.md](.claude/rules/docs.md).

## Protected files

Some tools enforce these rules automatically; every agent must follow them regardless.

- `docs/01-product/prd.md`: ask before editing. Don't change it to make an implementation fit; flag the conflict and propose an ADR.
- Accepted ADRs in `docs/05-architecture/adr/`: don't rewrite them. Supersede one with a new ADR and change only the old one's status line.
- Lockfiles (`package-lock.json`, `pnpm-lock.yaml`, `yarn.lock`, `uv.lock`, `poetry.lock`): change them only through the package manager.
- `.env` and `.env.local`: never read or edit them.
- `storage/`: runtime data; never edit it.

## Intended architecture

**Frontend:** React 19 + Vite + TypeScript, Tailwind, react-pdf (PDF.js). It has two views:
- Library: upload (max 50 MB), list, and delete documents, with each document's ingestion status (`processing` → `ready` / `error`).
- Reader Workspace: a resizable split, with the PDF viewer on the left (60%) and a Study Assistant on the right (40%) holding Chat and Notes tabs. Selecting text in the PDF shows a floating toolbar with "Add to Notes" and "Ask AI".

**Backend:** FastAPI (Python 3.11+), Uvicorn, PyMuPDF for per-page text extraction, SQLModel/SQLAlchemy over SQLite.

**Persistence:** everything lives under `./storage/`:
- `storage/app.db`: SQLite tables `documents`, `notes`, `chat_messages` (schemas in PRD §5; `chat_messages.citations` is a JSON list of page numbers).
- `storage/chroma_db`: persistent ChromaDB vectors. Each chunk carries metadata `doc_id` and `page_number`.
- `storage/pdfs/`: the uploaded files.

**AI layer:** the app talks only to a **LiteLLM proxy** at `http://<LAN-IP>:4000` through its OpenAI-compatible `/v1/chat/completions` and `/v1/embeddings`. It never calls vLLM directly. Behind the proxy:
- Chat model: `Qwen/Qwen2.5-7B-Instruct-AWQ` on vLLM, on an RTX 4070 (12 GB), with `--gpu-memory-utilization 0.75`.
- Embeddings: `BAAI/bge-small-en-v1.5`, run on CPU or a light container so GPU VRAM stays free for the KV cache.
- Fallback: when the LAN server is unreachable, LiteLLM routes to a configured cloud key (Gemini Flash or OpenAI), or the UI shows a status banner.

## Cross-cutting invariants

These rules span several files, so keep them consistent:

- **Ingestion pipeline** (runs as a background task after `POST /api/documents/upload`): extract text per page, chunk at about 500 chars with 80 chars of overlap, embed through LiteLLM, then upsert to Chroma with `doc_id` and `page_number`. Page numbers must survive chunking, because citations depend on them.
- **Retrieval is always scoped to one document.** Chroma queries filter on `doc_id` with Top-K = 5. Cross-document search is out of scope for the MVP.
- **Citation contract:** the system prompt makes the model answer only from the retrieved chunks and cite them inline as `[Page X]`. The frontend parses that exact token into clickable pills that jump the viewer to that page. The backend saves the cited page numbers to `chat_messages.citations`. If you change the format, change the prompt, the parser, and the storage together.
- **Chat streaming:** `POST /api/documents/{doc_id}/chat` takes an optional `current_page` and `selected_text`, streams tokens over SSE, and then saves both the user message and the assistant message.
- **Delete cascades** across all three stores: the PDF file, the SQLite rows (document, notes, chat), and the Chroma vectors for that `doc_id`.
- **Quick-learn actions:**
  - Summarize Page sends the raw page text straight to the LLM (no retrieval) for a 3-bullet takeaway.
  - Explain Simpler re-explains the selected text or the last answer through an analogy.
  - Quiz Me produces 2 questions about the current page.
- **No authentication.** The app is a single-tenant open workspace; all state persists server-side across reloads.

The full REST endpoint list is in PRD §6.

## Targets to design against

- Upload and indexing of a 50-page PDF: under 15 s.
- Embedding: under 300 ms per page.
- First streamed token over the LAN: under 1.5 s.
- Deployment: the whole stack runs from `docker-compose.yml`, with volumes mapped to `./storage`.
- Out of scope: OCR, EPUB/DOCX/URL ingestion, and multi-user features.
