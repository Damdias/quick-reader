#!/usr/bin/env bash
# PreToolUse guard for Edit/Write. Reads the hook JSON on stdin.
# - Denies hand edits to lockfiles (they change through the package manager).
# - Asks before editing an ADR whose status is Accepted.
# Anything else: no output, exit 0, normal permission flow continues.
set -euo pipefail

input=$(cat)
file=$(jq -r '.tool_input.file_path // empty' <<<"$input")
[ -z "$file" ] && exit 0

decide() { # $1 = deny|ask, $2 = reason
  jq -n --arg d "$1" --arg r "$2" \
    '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:$d,permissionDecisionReason:$r}}'
  exit 0
}

case "$(basename "$file")" in
  package-lock.json|pnpm-lock.yaml|yarn.lock|bun.lockb|uv.lock|poetry.lock|Pipfile.lock)
    decide deny "Lockfiles change only through the package manager. Run the install command instead of editing $(basename "$file")." ;;
esac

case "$file" in
  */docs/05-architecture/adr/*.md|docs/05-architecture/adr/*.md)
    if [ -f "$file" ] && grep -Eiq '^[-* ]*\**Status:\**[[:space:]]*Accepted' "$file"; then
      decide ask "$(basename "$file") is an accepted ADR. Supersede it with a new ADR rather than rewriting it; only its status line should change."
    fi ;;
esac

exit 0
