---
paths:
  - "docs/**"
---

# Editing docs

- Keep each fact in one place: link to the PRD, CLAUDE.md, a story or an ADR rather than copying it.
- In `docs/03-tasks/`, only tick boxes or append a short note under a task. Don't reword or renumber tasks or requirement IDs (F1.1, NF2, US-1.1); other docs link to them.
- In `docs/02-backlog/user-stories.md`, refine acceptance criteria in place; keep story IDs stable.
- New ADRs follow `docs/05-architecture/adr/0000-template.md` and get a row in `adr/README.md`.
- Relative links must still resolve after any move or rename.
