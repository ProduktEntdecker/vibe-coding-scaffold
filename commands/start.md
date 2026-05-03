# /start - Session Start Command

Begin every session by syncing repos and reading project context.

## Instructions

### 1. **Sync repository** (Git Pull)

```bash
# Pull current project repo (if git repo)
if [ -d .git ] || [ -L .git ]; then
  echo "Pulling project repo..."
  git pull --rebase --autostash 2>/dev/null || echo "Git pull skipped (not on tracked branch or no remote)"
fi
```

Report sync status to user.

### 2. **Read project context**

Look for project documentation files that provide context:

```bash
# Check for common project docs
for f in CLAUDE.md README.md CONTRIBUTING.md TODO.md; do
  [ -f "$f" ] && echo "Found: $f"
done

# Check for notes/session files
ls -1t sessions/*.md 2>/dev/null | head -1 | xargs cat 2>/dev/null
ls -1t notes/*.md 2>/dev/null | head -1 | xargs cat 2>/dev/null
```

### 3. **Check git status**

```bash
# Show current branch and recent work
git branch --show-current
git log --oneline -5
git status --short
```

### 4. **Check if weekly retro is due** (on Friday):

```bash
# Get day of week (5=Friday)
DAY=$(date +%u)
if [ "$DAY" = "5" ]; then
  echo "It's Friday — consider doing a weekly retrospective."
fi
```

### 5. **Summarize** the session context:
- Git sync status
- Current branch and recent commits
- Open items from last session (if session notes exist)
- Ask what the user wants to work on

## Output Format

```
**Session Start - {project-name}**

**Git Sync:** {up to date / pulled N commits}
**Branch:** {current branch}

**Last Session:** {date} - {topic} (if session notes found)
{brief summary and open items}

---

What would you like to work on today?
```
