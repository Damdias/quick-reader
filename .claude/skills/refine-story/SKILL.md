---
name: refine-story
description: Phase 1. Make a user story (US-x.y) ready to implement - testable acceptance criteria, linked tasks, open decisions identified.
argument-hint: US-x.y
disable-model-invocation: true
---

# Refine story $ARGUMENTS

Goal: after this, `/implement-story $ARGUMENTS` can run in a fresh session without asking questions.

1. Read the `### $ARGUMENTS` section of `docs/02-backlog/user-stories.md`, its linked tasks in `docs/03-tasks/`, and the PRD sections those tasks cite.
2. Check `docs/05-architecture/overview.md` and the ADRs for decisions already made.
3. Rewrite each acceptance criterion so it is observable and testable: concrete inputs, expected outputs, limits (sizes, timings, page numbers). Keep the story ID and its task links.
4. List the decisions the story depends on that are not yet made. For each one, either add it to "Open questions" in the overview or propose an ADR with `/write-adr`.
5. Edit only this story's section and the files from step 4. Then report what changed and what is still open.
