# QuickRead AI — Documentation

Read in this order:

1. [01-product/prd.md](01-product/prd.md) — MVP product requirements PRD: scope, architecture, requirements, data models, API, milestones.
2. [02-backlog/user-stories.md](02-backlog/user-stories.md) — User stories (US-x.y) with acceptance criteria, grouped by epic.
3. [03-tasks/functional-tasks.md](03-tasks/functional-tasks.md) — Implementation checklist for features F1–F4.
4. [03-tasks/non-functional-tasks.md](03-tasks/non-functional-tasks.md) — Implementation checklist for NF1–NF7 (infrastructure, performance, resilience, cost, persistence, deployment, scope).
5. [04-sprints/sprint-0.md](04-sprints/sprint-0.md) — Current sprint plan (Sprint 0 — Foundations).
6. [05-architecture/overview.md](05-architecture/overview.md) — Architecture beyond the PRD: flows, deviations, deployment, test strategy, open questions.
7. [05-architecture/adr/](05-architecture/adr/README.md) — Architecture decision records.

Folder layout:

| Folder | Contents | Phase |
|---|---|---|
| `01-product/` | Product requirements (PRD) | Input; change only by agreement |
| `02-backlog/` | User stories | Refined in Phase 1 |
| `03-tasks/` | Functional and non-functional task checklists | Ticked in Phase 2 |
| `04-sprints/` | Sprint plans | Planning |
| `05-architecture/` | Overview and ADRs | Written in Phase 1, read in Phase 2 |

**Phase 1 (analysis and architecture)** refines stories and writes the overview and ADRs. **Phase 2 (implementation)** builds one story per session from those files. See the "Development workflow" section in [CLAUDE.md](../CLAUDE.md).
