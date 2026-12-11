# Non-Functional Tasks — QuickRead AI MVP

Task breakdown of the non-functional requirements and success criteria in [prd.md](../01-product/prd.md) §1, §3 and §7. Feature work is tracked separately in [functional-tasks.md](functional-tasks.md).

---

## NF1. AI Infrastructure & Gateway (Milestone 1)

- [ ] Run vLLM on the RTX 4070 serving `Qwen/Qwen2.5-7B-Instruct-AWQ` with `--gpu-memory-utilization 0.75`
- [ ] Serve `BAAI/bge-small-en-v1.5` embeddings on CPU or a lightweight container (keep GPU VRAM for the KV cache)
- [ ] Configure LiteLLM Proxy at `http://<LAN-IP>:4000` exposing `/v1/chat/completions` and `/v1/embeddings`
- [ ] Verify both endpoints from the app machine over the LAN
- [ ] Make the gateway URL and model names configurable in the backend (environment variables), not hard-coded

**Acceptance:** chat and embedding requests from the backend succeed through LiteLLM with no cloud calls.

---

## NF2. Performance & Latency

| Target | Source |
|---|---|
| Upload + indexing of a 50-page PDF in **< 15 s** | §1 Success Criteria |
| Embedding ingestion **< 300 ms per page** | §7 |
| First streamed token **< 1.5 s** over LAN | §7 |

- [ ] Batch embedding requests during ingestion rather than one call per chunk
- [ ] Run ingestion as a background task so the upload request returns immediately
- [ ] Start the SSE stream as soon as the first LLM token arrives (no buffering in FastAPI or a proxy)
- [ ] Add timing logs for: extraction, chunking, embedding, Chroma write, retrieval, time-to-first-token
- [ ] Benchmark with a standard 50-page PDF and record results against the targets

**Acceptance:** measured timings on the reference PDF meet all three targets.

---

## NF3. Resilience & Fallback

- [ ] Configure a LiteLLM fallback route to a cloud provider (e.g., Gemini Flash / OpenAI) used when the LAN vLLM server is unreachable
- [ ] Backend health endpoint reporting whether the AI gateway is reachable
- [ ] UI status banner when AI is unavailable or running on the fallback
- [ ] Ingestion failures set document status to `error` and show the reason; they never leave a document stuck in `processing`
- [ ] Mid-stream LLM errors end the SSE stream cleanly with an error event the UI can display

**Acceptance:** with the GPU server down, chat either works via fallback or the UI clearly says why it doesn't.

---

## NF4. Cost

- [ ] All inference during normal operation goes to the LAN server (zero cloud inference cost)
- [ ] Fallback usage is logged so unexpected cloud spend is visible

---

## NF5. Persistence & Data Integrity

- [ ] All state lives under `./storage/` (`app.db`, `chroma_db/`, `pdfs/`)
- [ ] Documents, notes, and chat history survive browser reloads and backend restarts
- [ ] Deleting a document cleans up all three stores consistently (no orphaned files, rows, or vectors)
- [ ] Create database tables on first start (or via migrations)

---

## NF6. Portability & Deployment

- [ ] `docker-compose.yml` covering the frontend and backend
- [ ] Persistent volume mapped to `./storage`
- [ ] LAN gateway address supplied by environment variable / `.env`
- [ ] Setup instructions in a README (start the stack, configure the LAN gateway)

**Acceptance:** `docker compose up` on a fresh machine runs the app with data persisted in `./storage`.

---

## NF7. Scope Constraints

These are deliberate MVP limits; tasks must not add them:

- No authentication or multi-user features (single-tenant open workspace)
- No OCR — image-only PDFs are expected to fail ingestion or yield empty text (surface this as `error`)
- PDF only — no EPUB, DOCX, or URL ingestion
- RAG scoped to a single document — no cross-document search
