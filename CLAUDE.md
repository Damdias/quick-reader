# CLAUDE.md

Project instructions are shared by all AI agents and live in AGENTS.md, imported here:

@AGENTS.md

## Claude Code specifics

- **Skills:** the workflow procedures run as slash commands: `/refine-story US-x.y` and `/write-adr <title>` in Phase 1, and `/implement-story US-x.y` in Phase 2.
- **Rules:** `.claude/rules/docs.md` loads automatically when working in `docs/`.
- **Guards:** `.claude/settings.json` asks before editing the PRD and denies `.env` access and edits under `storage/`. The `.claude/hooks/guard-edits.sh` hook blocks hand-edits to lockfiles and asks before changing an accepted ADR.
- Keep anything tool-neutral in AGENTS.md, not here.
