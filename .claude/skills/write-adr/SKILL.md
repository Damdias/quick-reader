---
name: write-adr
description: Phase 1. Record an architecture decision as a new ADR from the project template.
argument-hint: short title of the decision
disable-model-invocation: true
---

# Write ADR: $ARGUMENTS

1. Find the next free number in `docs/05-architecture/adr/` (0000 is the template).
2. Copy `0000-template.md` to `NNNN-kebab-title.md`. Fill in Context, Decision and Consequences in under a page, and list the affected stories.
3. Set the status to `Proposed`. Change it to `Accepted` only when the user agrees to the decision.
4. Add a row to the table in `docs/05-architecture/adr/README.md`. In `overview.md`, replace the matching open question with a link to the ADR.
5. If the decision changes a cross-cutting invariant in `CLAUDE.md` (for example, the citation format), list every place that must change with it, and ask before editing CLAUDE.md.
6. To change an accepted ADR, write a new ADR that supersedes it. In the old ADR, edit only its status line.
