# Architecture Overview — QuickRead AI MVP

> Filled in during Phase 1 (analysis and architecture). Record only what goes beyond [CLAUDE.md](../../CLAUDE.md) and the [PRD](../01-product/prd.md): link to them, don't repeat them. A decision that is hard to reverse gets an ADR in [adr/](adr/README.md), and this page links to it.

## 1. Components and responsibilities

_TODO: frontend, backend, ingestion worker, ChromaDB, SQLite, LiteLLM proxy, vLLM, embedding service. One line each on what it owns._

## 2. Key flows

### 2.1 Upload and ingestion
_TODO: request → file saved → background task → per-page extract → chunk → embed → upsert → status update. Note where failures set `error`._

### 2.2 Chat (RAG) with citations
_TODO: question → scoped retrieval (Top-K 5) → prompt → SSE stream → citation parse → persist both messages._

### 2.3 Delete cascade
_TODO: order of deletes across file, SQLite and Chroma, and what happens if one step fails._

## 3. Data model deviations

_TODO: only changes from PRD §5, each with a reason or an ADR link._

## 4. API deviations

_TODO: only changes from PRD §6 (SSE event format, error shapes)._

## 5. Deployment

_TODO: docker-compose services, ports, volumes, and which services run on the LAN GPU host._

## 6. Test strategy

_TODO: backend and frontend test stacks, how LiteLLM is faked in tests, and which acceptance tests need the real GPU._

## 7. Open questions

- Chunking: may a chunk cross a page boundary, and if so, which page does it cite?
- SSE event format for tokens, citations, and errors.
- How the backend detects that the LAN gateway is down, and what the UI banner reads from.
- Embedding batch size needed to hit the 300 ms/page target.
- Test stack for backend and frontend.
