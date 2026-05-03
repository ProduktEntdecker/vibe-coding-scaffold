#!/bin/bash
# Enforce: never commit or push directly on main/master
# This is a Claude Code PreToolUse hook for the Bash tool.
# Exit 0 = allow, Exit 2 = block (reason on stderr)

INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty')

# Only check git commit and git push commands
if ! echo "$COMMAND" | grep -qE '^\s*(git\s+commit|git\s+push)'; then
  exit 0
fi

CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)

if [ "$CURRENT_BRANCH" = "main" ] || [ "$CURRENT_BRANCH" = "master" ]; then
  echo "BLOCKED: You are on '$CURRENT_BRANCH'. Create a feature branch first:" >&2
  echo "  git checkout -b feat/ISSUE_NR-description" >&2
  echo "" >&2
  echo "Workflow: Create Issue -> Branch -> Implement -> PR -> Merge" >&2
  exit 2
fi

exit 0
