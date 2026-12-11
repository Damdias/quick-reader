# Sprint 0 — Foundations

| | |
|---|---|
| **Duration** | 5 working days |
| **Dates** | Day 1: `____` → Day 5: `____` |
| **Milestone** | Milestone 1 (Infra & AI Gateway) + project setup for Milestone 2 |
| **Backlog** | [user-stories.md](../02-backlog/user-stories.md) |

## Sprint Goal

> By the end of Sprint 0, the LAN AI gateway serves chat and embeddings, and the backend and frontend skeletons run locally and talk to each other, so Sprint 1 can start building features straight away.

Sprint 0 delivers no user-facing features. It removes setup and infrastructure risk and prepares the backlog.

---

## Sprint Backlog

| ID | Item | Type | Source | Done when |
|---|---|---|---|---|
| S0-1 | AI gateway on the LAN GPU | Story | US-0.1, NF1 | Backend machine gets valid responses from `/v1/chat/completions` and `/v1/embeddings` through LiteLLM |
| S0-2 | Repository & tooling setup | Enabler | — | Repo with `backend/` and `frontend/`, lint/format/test commands working, README with setup steps |
| S0-3 | Backend skeleton | Enabler | NF5, NF6 | FastAPI app starts, `/api/health` responds, SQLite tables created in `./storage/app.db`, config read from `.env` |
| S0-4 | Frontend skeleton | Enabler | NF6 | Vite + React 19 + TS + Tailwind app runs, calls `/api/health`, shows gateway status |
| S0-5 | Spike: PDF extraction & chunking | Spike | F1.2 | PyMuPDF extracts per-page text from sample PDFs; chunker (~500 chars / 80 overlap) keeps `page_number`; findings noted |
| S0-6 | Spike: Chroma + embeddings round trip | Spike | F4.1, NF2 | Sample PDF embedded via LiteLLM, stored in ChromaDB with `doc_id`/`page_number`, queried with a `doc_id` filter; timings recorded against NF2 targets |
| S0-7 | Spike: SSE streaming & react-pdf | Spike | F4.2, F2.2 | A streamed LLM reply renders token by token in the browser; react-pdf renders a sample PDF with page jump |
| S0-8 | Docker Compose baseline | Enabler | US-6.2, NF6 | `docker compose up` starts backend + frontend with `./storage` mounted |
| S0-9 | Backlog refinement for Sprint 1 | Process | — | Sprint 1 stories estimated, acceptance criteria agreed, Definition of Done signed off |

**Stretch (only if everything above is done):** S0-10 — LiteLLM fallback route configured (US-0.2, NF3).

---

## Day-by-Day Plan

### Day 1 — Kickoff & AI infrastructure
- Sprint 0 planning: confirm goal, team roles, and working agreements
- Install/verify NVIDIA drivers and CUDA on the RTX 4070 server
- Start vLLM with `Qwen/Qwen2.5-7B-Instruct-AWQ` (`--gpu-memory-utilization 0.75`)
- Create the repository, branch strategy, and folder structure (S0-2)

### Day 2 — Gateway & skeletons
- Serve `BAAI/bge-small-en-v1.5` on CPU/lightweight container
- Configure LiteLLM Proxy on port 4000; verify both endpoints from the dev machine (S0-1)
- FastAPI skeleton: config via `.env`, SQLModel tables, `/api/health` (S0-3)
- Vite + React + Tailwind skeleton (S0-4)

### Day 3 — Spikes: ingestion & retrieval
- PDF extraction + chunking spike on 3–5 representative PDFs (S0-5)
- Embedding + ChromaDB round trip; time each step on a 50-page PDF (S0-6)

### Day 4 — Spikes: streaming & viewer, Docker
- SSE streaming from LiteLLM → FastAPI → browser (S0-7)
- react-pdf rendering and page jump (S0-7)
- Docker Compose baseline with `./storage` volume (S0-8)

### Day 5 — Hardening, refinement & review
- Fix loose ends; update README and [CLAUDE.md](../../CLAUDE.md) with real commands
- Backlog refinement and estimation for Sprint 1 (S0-9)
- Sprint review: demo gateway, health check, spike results
- Retrospective

---

## Ceremonies

| Ceremony | When | Length (suggested) |
|---|---|---|
| Sprint planning | Day 1, morning | 1–2 h |
| Daily stand-up | Days 2–5 | 15 min |
| Backlog refinement | Day 5 | 1–2 h |
| Sprint review | Day 5, afternoon | 30–45 min |
| Retrospective | Day 5, end of day | 30–45 min |

---

## Definition of Done (proposed, to agree on Day 1)

- Code merged to the main branch via pull request with review
- Lint and tests pass
- Runs locally and via `docker compose up`
- Acceptance criteria of the story met and demoed
- Setup/usage changes reflected in README

---

## Deliverables at Sprint Review

1. Live call to chat and embeddings through LiteLLM on the LAN
2. Backend + frontend running together, showing gateway health
3. Spike results: chunking findings, ingestion timings vs. NF2 targets (< 15 s per 50 pages, < 300 ms/page embedding, < 1.5 s first token)
4. Refined, estimated Sprint 1 backlog

---

## Risks & Mitigations

| Risk | Impact | Mitigation |
|---|---|---|
| vLLM / CUDA setup on the RTX 4070 takes longer than planned | Blocks S0-1, S0-6, S0-7 | Start Day 1; use a mocked OpenAI-compatible endpoint for the skeletons meanwhile |
| Qwen 7B AWQ + KV cache doesn't fit in 12 GB at 0.75 utilization | Gateway unstable | Lower `--max-model-len`; keep embeddings off the GPU |
| Ingestion slower than NF2 targets | Success criteria at risk | Measure in S0-6; plan batching in Sprint 1 if needed |
| Sample PDFs are scanned/image-only | Misleading spike results | Pick text-based PDFs; OCR is out of scope |

---

## Proposed Sprint 1 Candidates

For refinement on Day 5 (Milestone 2 — Backend Core):

- US-1.1 Upload a PDF
- US-1.2 See processing status
- US-1.5 Delete a document
- US-4.1 Ask a question about the document
- US-4.4 Keep my chat history
