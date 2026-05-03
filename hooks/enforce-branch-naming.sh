#!/bin/bash
# Enforce: branch names must follow the pattern TYPE/NUMBER-description
# Supports both GitHub issues (feat/42-desc) and Linear issues (feat/SCA-331-desc)
# This is a Claude Code PreToolUse hook for the Bash tool.
# Exit 0 = allow, Exit 2 = block (reason on stderr)

INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty')

# Check branch creation commands
if ! echo "$COMMAND" | grep -qE 'git\s+(checkout\s+-b|switch\s+-c|worktree\s+add)'; then
  exit 0
fi

# Extract branch name from various git commands
BRANCH_NAME=""
if echo "$COMMAND" | grep -qE 'git[[:space:]]+(checkout[[:space:]]+-b|switch[[:space:]]+-c)'; then
  BRANCH_NAME=$(echo "$COMMAND" | sed -E 's/.*(-b|-c)[[:space:]]+([^[:space:]&;|]+).*/\2/')
elif echo "$COMMAND" | grep -qE 'git[[:space:]]+worktree[[:space:]]+add'; then
  BRANCH_NAME=$(echo "$COMMAND" | sed -E 's/.*-b[[:space:]]+([^[:space:]&;|]+).*/\1/')
fi

if [ -z "$BRANCH_NAME" ]; then
  exit 0
fi

# Allow special branches (release, hotfix, dependabot, etc.)
if echo "$BRANCH_NAME" | grep -qE '^(release|hotfix|dependabot|coderabbitai)/'; then
  exit 0
fi

# Enforce pattern: type/NUMBER-description OR type/PREFIX-NUMBER-description (Linear)
if echo "$BRANCH_NAME" | grep -qE '^(feat|fix|chore|refactor|test|docs)/[0-9]+-'; then
  exit 0
fi
if echo "$BRANCH_NAME" | grep -qE '^(feat|fix|chore|refactor|test|docs)/[A-Z]+-[0-9]+-'; then
  exit 0
fi

# Branch name doesn't match
echo "BLOCKED: Branch name '$BRANCH_NAME' does not follow the required pattern." >&2
echo "" >&2
echo "Required format: TYPE/ISSUE_NR-description" >&2
echo "  feat/42-tax-engine" >&2
echo "  fix/17-login-redirect" >&2
echo "  chore/5-update-deps" >&2
echo "  feat/SCA-331-n26-parser    (Linear issues)" >&2
echo "" >&2
echo "Create an issue first, then use its number in the branch name." >&2
exit 2
