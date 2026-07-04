# Develop Skill

End-to-end delivery of a single issue: issue → branch/worktree → implement → review → PR → merge.

## Usage
```
/develop #42                    GitHub issue number (the default)
/develop "add dark mode"        Feature description → creates a GitHub issue first
/develop --resume               Resume interrupted work
```

> The workflow below is GitHub-native (`gh issue`, `Closes #…`). Other trackers
> (Linear, Jira) work only if their MCP server is configured — otherwise stick to
> GitHub issue numbers.

---

## Workflow

### 1. Fetch & analyze the issue

```bash
# GitHub
gh issue view {number}
```

If you passed a feature description (no issue yet): create a GitHub issue with
acceptance criteria, confirm it with the user, then continue.

**Before implementing:**
- Extract or define **acceptance criteria** (MECE — mutually exclusive, collectively
  exhaustive). No implementation without testable criteria.
- Check the project's `LEARNINGS.md` for known pitfalls related to this area.
- If the issue involves a **new API/SDK**: read the docs first, identify the auth
  method, rate limits, and known quirks. Budget extra time — a new API typically
  costs a handful of avoidable errors in the first session.

### 2. Create an isolated branch (or worktree)

Every issue gets its own branch. **Sync your local main with the remote first** —
`origin/main` may have advanced since your last pull, and branching from a stale
base produces a "delete the world" diff at push time (see Anti-Pattern A7).

```bash
# Sync base before branching
git fetch origin --quiet
git checkout main && git pull --ff-only origin main

# Option A: simple branch
git checkout -b feat/{issue-id}-{short-slug}

# Option B: isolated worktree (lets you keep main checked out elsewhere)
git worktree add -b feat/{issue-id}-{short-slug} .worktrees/{issue-id} main
cd .worktrees/{issue-id}
```

If `pull --ff-only` fails (local main has diverged), stop and resolve before
branching — never rebase onto a non-fast-forward main without intent.

### 3. TDD (when applicable)

**Required for:** bug fixes, refactors, API changes, security fixes.
**Skip for:** UI/styling, docs, config, content, static sites without a test suite.

When required:
1. Write a failing test that covers an acceptance criterion.
2. Run it → confirm it fails (red).
3. Implement the minimum code to pass (green).
4. Refactor if needed.
5. Repeat per criterion.

### 4. Implement

Loop until done:
1. Implement changes (TDD green phase, or direct implementation).
2. Run the build (`npm run build`, `cargo build`, `pip install -e .`, etc.).
3. Run tests if the project has them.
4. Run the linter if the project has one.
5. Verify each acceptance criterion is met.
6. Fix failures, repeat.

Exit when: all acceptance criteria met, build passes, tests green, lint clean.
If stuck after ~5 iterations → ask the user.

**Smoke test:** After implementing, verify the feature actually works end-to-end
(not just "tests pass"). For web apps: does the page load? For APIs: does the
endpoint respond? *Code ≠ running system.*

### 5. Pre-commit review — BLOCKING

**This step is blocking. Do not skip it. Do not push without it.** Every issue
caught locally is one that doesn't come back as a review comment later.

**Skip only for:** static sites, docs-only changes, or changes that touch
exclusively Markdown/config/assets.

Run a focused review of your own diff before pushing. If the `/parallel-review`
skill is available, use it — it picks reviewers by stack and consolidates
findings. Otherwise, spawn 2–3 review agents in parallel (call the `Agent` tool
several times in one message so they run concurrently), using
`subagent_type: "general-purpose"`:

```text
Always (2):
  1. Simplicity / YAGNI / dead-code pass
  2. Security + edge-case pass (input validation, XSS, injection,
     prototype pollution, accessibility where relevant)

Add ONE if the matching language is touched:
  TypeScript → React/TS patterns + strict-mode review
  Python     → idioms + typing review
  Frontend   → races / focus-trap / hydration review
```

**Edge-case pass before pushing:** run every input through `""`, `" "`, `null`,
`undefined`, falsy, and whitespace-only. Guard lookup tables with
`Object.hasOwn()` + `Array.isArray()`.

Fix P1/P2 findings before committing. P3 = document; may skip with justification.

### 6. Commit & open the PR

```bash
# Stage specific files (never `git add -A` blindly — avoids committing secrets/.env)
git add {changed_files}

git commit -m "$(cat <<'EOF'
feat({scope}): {description}

{bullet points of changes}

Closes #{issue_number}

Co-Authored-By: Claude Code <noreply@anthropic.com>
EOF
)"

# Drift check before push: did origin/main advance during the session?
git fetch origin --quiet
if [ -n "$(git rev-list HEAD..origin/main --count 2>/dev/null | grep -v '^0$')" ]; then
  git rebase origin/main
  # Re-run typecheck/build after rebase: a new merge-base may surface conflicts
fi

git push -u origin feat/{issue-id}-{short-slug}

gh pr create \
  --title "feat({scope}): {description}" \
  --body "$(cat <<'EOF'
## Summary
- {changes}

## Test plan
- [ ] {verification steps}

Closes #{issue_number}

🤖 Generated with [Claude Code](https://claude.com/claude-code)
EOF
)"
```

**PRs must target `main`.** Most PR reviewers (including CodeRabbit) skip PRs
opened against a feature branch.

### 7. Code review — MANDATORY

**Do not merge without a review.** Which reviewer you use is up to you — see the
scaffold's `CLAUDE.md` → Code Review for the full list of GitHub PR reviewers
(CodeRabbit, Claude, OpenAI Codex, GitHub Copilot, Gemini Code Assist, or a
manual checklist). You can enable more than one. Whichever you pick:

1. Wait for the review to land on the PR.
2. Read every finding. Do not merge over unaddressed P0/P1 findings.
3. Fix findings as a **new commit** (never amend a pushed commit), push, and let
   the reviewer re-review.

**If your reviewer stalls** (no response after a few minutes): check its status
page / FAQ before assuming it is broken — a per-hour quota or an outage is the
most common cause, and re-pushing rarely helps. For a small, low-risk diff you
may decide to merge after a reasonable wait; document that you did.

**One PR at a time per account** where possible. Several PRs reviewed in parallel
from the same account can trip rate limits and make reviews collide. Finish PR #1
(review + merge), then open PR #2.

### 8. Fix review feedback

```bash
OWNER=$(gh repo view --json owner -q '.owner.login')
REPO=$(gh repo view --json name -q '.name')
gh api "repos/$OWNER/$REPO/pulls/{pr_number}/comments" \
  --jq '.[] | {path, line, body}'
```

Fix the issues, commit as a **new** commit (never amend), push, then go back to
Step 7.

### 9. Merge & clean up

```bash
gh pr merge {pr_number} --squash --delete-branch

# If you used a worktree, return to the main repo and remove it
cd {main_repo_path}
git worktree remove .worktrees/{issue-id}
git checkout main
git pull
```

**Always clean up worktrees.** Orphaned worktrees accumulate and waste disk space.

Done. Report the final status to the user.

---

## Anti-Patterns

Lessons from real sessions. Each one is the source of a concrete workflow cost
(wasted iterations, recovery time, dropped commits).

### A1 — Push fast, let the reviewer catch issues
**Symptom:** Push, address review findings, push, more findings, push… 4+ iterations per PR.
**Cost:** Reviewer quota burned, long stalls, workflow blocked.
**Fix:** Step 5 (pre-commit review) is blocking. A local review pass catches most findings before they cost a review cycle.

### A2 — Whitespace / falsy edge-case drift
**Symptom:** Code works with valid input, breaks on `""`, `" "`, `null`, `undefined`. The reviewer finds it.
**Cost:** A whole iteration for trivial edge cases.
**Fix:** Step 5 edge-case pass before pushing. Run every input through falsy/whitespace locally.

### A3 — Parallel PRs from the same account
**Symptom:** Open 2–3 PRs at once, all waiting on review, all getting findings, all re-pushed at once.
**Cost:** Rate limits trip, reviews collide.
**Fix:** Sequential merge (Step 7). Finish track 1 fully, then start track 2.

### A4 — Object lookup with a user-controlled key
**Symptom:** `LOOKUP[userInput]` with no guard → flagged as prototype pollution.
**Fix:** Initialize lookup tables without a prototype chain (`Object.create(null)` or `new Map()`), plus `Object.hasOwn(LOOKUP, key)` as a secondary guard.

```js
// Unsafe
const LOOKUP = { admin: 'role1' };
const r = LOOKUP[userInput]; // userInput="__proto__" → Object.prototype

// Safe: no prototype chain
const LOOKUP = new Map([['admin', 'role1']]);
if (LOOKUP.has(userInput)) return LOOKUP.get(userInput);
```

### A5 — Lookup-table regression on normalizer changes
**Symptom:** A normalizer (trim/lowercase) changes, existing keys break.
**Fix:** Property-test existing keys before changing any normalizer.

### A6 — Reading reviewer silence as "the bot is ignoring me"
**Symptom:** The reviewer is quiet for 5+ minutes. Assumption: it is down. Re-push or hack around it.
**Cost:** ~30 min recovery, re-push burns quota again.
**Fix:** Check the reviewer's status page / FAQ first. A per-hour quota is the most likely cause.

### A7 — Branch drift on a long session
**Symptom:** Long session (1h+). Someone merges to `origin/main` while you work. Before `git push`, `git diff origin/main` suddenly shows hundreds of deletions for files you never touched — your branch forked from a commit without those files.
**Cost:** A scare, then rebase + re-test. 10–30 min recovery.
**Fix:** Step 2 syncs local main with the remote before branching. On sessions > 2h, also `git fetch && git rebase origin/main` before every push.

---

## Shell gotchas

These cause repeated errors. Memorize them.

| Wrong | Right | Why |
|-------|-------|-----|
| `echo "$KEY" \| vercel env add` | `printf '%s' "$KEY" \| vercel env add` | `echo` adds a newline → invalid API keys |
| `PASSWORD="abc!def"` | `PASSWORD='abc!def'` | zsh interprets `!` inside double quotes |
| `git add -A` | `git add {specific files}` | Avoids committing secrets, .env, binaries |

---

## Quick reference

| Step | Action |
|------|--------|
| 1 | Fetch issue + acceptance criteria + check learnings |
| 2 | **Sync main with remote, then** branch/worktree |
| 3 | TDD (if applicable) |
| 4 | Implement + build + test + lint + smoke test |
| 5 | **Pre-commit review (parallel agents) — BLOCKING** |
| 6 | Commit & PR (must target main) |
| 7 | **Code review — mandatory, one PR at a time** |
| 8 | Fix review feedback |
| 9 | Merge + clean up worktree |
