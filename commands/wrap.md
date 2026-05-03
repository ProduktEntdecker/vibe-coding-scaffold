# /wrap - Session Wrap Command

End every session by documenting learnings, creating a handover, and syncing to remote.

## Instructions

### 1. **Review what was accomplished** this session:
   - Summarize completed tasks
   - Note any bugs fixed or features added
   - List files changed

### 2. **Extract learnings** and save them:

```bash
# Ensure notes directory exists
mkdir -p sessions

# Append to project learnings file (create if needed)
cat >> LEARNINGS.md << 'EOF'

## YYYY-MM-DD | topic

### category
- **Title** - Description
EOF
```

Categories: `security` | `patterns` | `bugs` | `tools` | `testing` | `performance` | `workflow`

### 3. **Create session notes**:

```bash
# Create session file
# sessions/YYYY-MM-DD-{topic}.md
```

Template:
```markdown
# Session: {Topic}

**Date:** YYYY-MM-DD
**Project:** {project-name}
**Duration:** ~X min
**Topic:** {brief description}

---

## Summary
{What was accomplished}

## Tasks Completed
- [x] Task 1
- [x] Task 2

## Files Changed
- `path/to/file.ts` - Description

## Key Findings
1. Finding 1
2. Finding 2

## Open Items
- [ ] Item for next session

---

## Session Analysis
- Errors encountered: {count, categories}
- Were they avoidable? (Already documented in LEARNINGS.md?)
- Recommendation for next session

---

*Session wrapped at YYYY-MM-DD ~HH:MM*
```

### 4. **Commit and push** (if there are changes):

```bash
if [ -d .git ] || [ -L .git ]; then
  CHANGES=$(git status --porcelain 2>/dev/null)
  if [ -n "$CHANGES" ]; then
    echo "Committing changes..."
    git add -A
    git commit -m "Session wrap: $(date +%Y-%m-%d) - {topic}"
  fi

  if git remote get-url origin &>/dev/null; then
    echo "Pushing..."
    git push 2>/dev/null || echo "Push skipped (no upstream or conflicts)"
  fi
fi
```

### 5. **Summarize** for the user

## Output Format

```
**Session Wrapped - {project-name}**

## Accomplished
- {list of completed items}

## Learnings Captured
- {category}: {learning title}

## Open Items for Next Session
- [ ] Item 1
- [ ] Item 2

---

Session notes saved to: `sessions/{filename}`

**Git Sync:** {committed and pushed / no changes / push skipped}
```
