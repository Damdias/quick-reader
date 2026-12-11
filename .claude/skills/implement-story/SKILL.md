---
name: implement-story
description: Phase 2. Implement one user story (US-x.y) test-first from its acceptance criteria, then tick its tasks.
argument-hint: US-x.y
disable-model-invocation: true
---

# Implement story $ARGUMENTS

Work only on story **$ARGUMENTS**. Load only what it needs.

1. **Load context, narrowly.**
   - The story's section in `docs/02-backlog/user-stories.md` (search for the `### $ARGUMENTS` heading and read only that section).
   - The task items it links to in `docs/03-tasks/`.
   - ADRs in `docs/05-architecture/adr/` that list $ARGUMENTS, and the relevant section of `docs/05-architecture/overview.md`.
   - Read a PRD section only if the story still leaves a question open.
2. **Check it is ready.** If an acceptance criterion is not testable, or the work needs an architecture decision no ADR covers, stop. Say what is missing and suggest running `/refine-story $ARGUMENTS` or `/write-adr`. Don't guess.
3. **Write the acceptance tests first.** Write at least one test per acceptance criterion, named so the criterion can be recognized. Run them and confirm they fail for the right reason.
4. **Implement** the smallest change that makes them pass. Follow the "Change scope" section of `AGENTS.md`.
5. **Verify.** Run the story's tests and the existing suite. Report the actual results.
6. **Update tracking.** Tick the completed items in `docs/03-tasks/`. Note any deviation from the story under its task.
7. **Report** in a few lines: the criteria and the test for each, the files changed, anything deferred.
