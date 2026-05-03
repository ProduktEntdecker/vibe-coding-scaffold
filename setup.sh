#!/bin/bash
# vibe-coding-scaffold — Setup Script
# Installs /start, /wrap commands, skills, and branch-protection hooks for Claude Code.
#
# Usage: bash setup.sh

set -e

CLAUDE_DIR="$HOME/.claude"
COMMANDS_DIR="$CLAUDE_DIR/commands"
HOOKS_DIR="$CLAUDE_DIR/hooks"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=== vibe-coding-scaffold — Setup ==="
echo ""

# 1. Create directories
mkdir -p "$COMMANDS_DIR" "$HOOKS_DIR"

# 2. Install commands (start, wrap)
cp "$SCRIPT_DIR/commands/start.md" "$COMMANDS_DIR/start.md"
cp "$SCRIPT_DIR/commands/wrap.md" "$COMMANDS_DIR/wrap.md"
echo "Installed /start and /wrap commands."

# 3. Install skills as slash-commands (develop, init-repo)
# Each skill's SKILL.md becomes a slash-command via symlink.
SKILL_COUNT=0
if [ -d "$SCRIPT_DIR/skills" ]; then
  for SKILL_DIR in "$SCRIPT_DIR/skills"/*/; do
    SKILL_NAME=$(basename "$SKILL_DIR")
    SKILL_FILE="$SKILL_DIR/SKILL.md"
    if [ -f "$SKILL_FILE" ]; then
      ln -sf "$SKILL_FILE" "$COMMANDS_DIR/$SKILL_NAME.md"
      SKILL_COUNT=$((SKILL_COUNT + 1))
    fi
  done
  echo "Installed $SKILL_COUNT skills as slash-commands."
fi

# 4. Install hooks
cp "$SCRIPT_DIR/hooks/enforce-branch.sh" "$HOOKS_DIR/enforce-branch.sh"
cp "$SCRIPT_DIR/hooks/enforce-branch-naming.sh" "$HOOKS_DIR/enforce-branch-naming.sh"
chmod +x "$HOOKS_DIR/enforce-branch.sh"
chmod +x "$HOOKS_DIR/enforce-branch-naming.sh"
echo "Installed branch protection hooks."

# 5. Configure hooks in settings.json
SETTINGS_FILE="$CLAUDE_DIR/settings.json"

if [ -f "$SETTINGS_FILE" ] && grep -q "enforce-branch.sh" "$SETTINGS_FILE" 2>/dev/null; then
  echo ""
  echo "Hooks already configured in settings.json — skipping."
  echo ""
  echo "=== Setup complete! ==="
  echo ""
  echo "Available commands:"
  echo "  /start  — Begin a session (sync, context, status)"
  echo "  /wrap   — End a session (learnings, notes, push)"
  if [ "$SKILL_COUNT" -gt 0 ]; then
    for SKILL_DIR in "$SCRIPT_DIR/skills"/*/; do
      SKILL_NAME=$(basename "$SKILL_DIR")
      echo "  /$SKILL_NAME"
    done
  fi
  echo ""
  echo "Active hooks:"
  echo "  enforce-branch        — Blocks commits/pushes on main/master"
  echo "  enforce-branch-naming — Enforces type/ISSUE-description pattern"
  exit 0
fi

# Create or update settings.json with hook configuration
HOOKS_CONFIG=$(cat <<ENDJSON
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "$HOOKS_DIR/enforce-branch.sh",
            "timeout": 5,
            "statusMessage": "Checking branch policy..."
          },
          {
            "type": "command",
            "command": "$HOOKS_DIR/enforce-branch-naming.sh",
            "timeout": 5,
            "statusMessage": "Checking branch naming..."
          }
        ]
      }
    ]
  }
}
ENDJSON
)

if [ -f "$SETTINGS_FILE" ]; then
  echo ""
  echo "NOTE: settings.json already exists. Add the following hooks config manually:"
  echo ""
  echo "$HOOKS_CONFIG"
  echo ""
  echo "Merge the 'hooks' section into your existing $SETTINGS_FILE"
else
  echo "$HOOKS_CONFIG" > "$SETTINGS_FILE"
  echo "Created settings.json with hook configuration."
fi

echo ""
echo "=== Setup complete! ==="
echo ""
echo "Available commands:"
echo "  /start  — Begin a session (sync, context, status)"
echo "  /wrap   — End a session (learnings, notes, push)"
if [ "$SKILL_COUNT" -gt 0 ]; then
  for SKILL_DIR in "$SCRIPT_DIR/skills"/*/; do
    SKILL_NAME=$(basename "$SKILL_DIR")
    echo "  /$SKILL_NAME"
  done
fi
echo ""
echo "Active hooks:"
echo "  enforce-branch        — Blocks commits/pushes on main/master"
echo "  enforce-branch-naming — Enforces type/ISSUE-description pattern"
echo ""
echo "Prerequisite: jq must be installed (brew install jq / apt install jq)"
