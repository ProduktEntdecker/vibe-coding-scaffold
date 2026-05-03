# Develop Skill

Build features, issues, or epics using multi-agent orchestration with worktrees, reviews, and automated PR workflows.

**Related Skill**: Use `/init-repo` first to set up a new project.

## When to Use

- Building a specific issue: `/develop SCA-123`
- Building a feature: `/develop "user authentication"`
- Building an epic (multiple issues): `/develop epic:SCA-100`
- Building all open issues: `/develop all`
- Continuing interrupted work: `/develop --resume`

---

# INPUT MODES

## Mode 1: Single Issue
```
/develop SCA-123
/develop #42            (GitHub issue)
```
→ Fetches issue, creates worktree, builds, reviews, merges

## Mode 2: Feature Description
```
/develop "Add dark mode toggle"
/develop "Implement user authentication with JWT"
```
→ Creates issue first (if tracking configured), then builds

## Mode 3: Epic (Multiple Issues)
```
/develop epic:SCA-100
/develop epic:"User Management"
```
→ Analyzes dependencies, builds in optimal order

## Mode 4: All Open Issues
```
/develop all
/develop all --parallel 3
```
→ Builds all open issues assigned to current project

## Mode 5: Resume
```
/develop --resume
/develop --resume SCA-123
```
→ Continues from last checkpoint

---

# WORKFLOW

## Step 1: Fetch & Analyze

### For Issues (Linear/GitHub)
```
1. Fetch issue details (title, description, acceptance criteria)
2. Check dependencies (blocked by other issues?)
3. Estimate scope (fits in 50% context window?)
4. If too large → suggest splitting
```

### For Features (no issue)
```
1. Create issue with MECE acceptance criteria
2. Confirm with user before proceeding
3. Continue as issue workflow
```

## Step 2: Agent Selection

| Task Type | Primary Agent | Fallback | Reason |
|-----------|--------------|----------|--------|
| Complex backend | Claude Code | - | Needs deep reasoning |
| Complex frontend | Claude Code | - | Needs deep reasoning |
| Simple CRUD | Codex CLI | Claude Code | Fast, cost-effective |
| Boilerplate | Codex CLI | Mistral CLI | Repetitive tasks |
| Documentation | Claude Code | - | Quality matters |
| Bug fixes | Claude Code | Codex CLI | Needs investigation |

**Decision prompt:**
```
Analyze this issue:
- Complexity: {low/medium/high}
- Files affected: {count}
- New patterns needed: {yes/no}
- Risk level: {low/medium/high}

Recommendation: {agent}
```

## Step 3: Dependency Check

```
1. Parse issue for "blocked by", "depends on"
2. Check Linear/GitHub for linked issues
3. Build dependency graph
4. If blocked:
   → Show blocker
   → Offer to build blocker first
   → Or skip and queue
```

Output: `docs/DEPENDENCY-GRAPH.md` (if multiple issues)

## Step 4: Create Worktree

**EVERY issue gets isolated worktree:**

```bash
# Create branch and worktree
git worktree add -b feature/{issue-id} .worktrees/{issue-id} main

# Navigate to worktree
cd .worktrees/{issue-id}

# Agent works here in isolation
```

**Benefits:**
- No conflicts during parallel development
- Easy to abandon failed attempts
- Clean main branch
- Multiple agents can work simultaneously

## Step 4.5: TDD Decision (Hybrid Approach)

**TDD is required for:**
| Task Type | Reason |
|-----------|--------|
| Bug fixes | Test must reproduce bug first |
| Refactoring | Tests protect existing behavior |
| API changes | Contract tests prevent breakage |
| Security fixes | Verify vulnerability is closed |

**TDD is optional for:**
| Task Type | Reason |
|-----------|--------|
| Prototypes/spikes | Exploration speed matters |
| UI/styling changes | Visual verification preferred |
| Documentation | No code to test |
| Config changes | Simple validation sufficient |

**TDD Workflow (when required):**
```python
# 1. Write failing test first
def test_user_can_login_with_valid_credentials():
    result = login("user@test.com", "password123")
    assert result.success is True
    assert result.user.email == "user@test.com"

# 2. Run test → FAILS (red)
# 3. Implement minimum code to pass
# 4. Run test → PASSES (green)
# 5. Refactor if needed
# 6. Repeat for next criterion
```

**Decision prompt:**
```
Is TDD required for this issue?
- Bug fix? → YES
- Refactor? → YES
- API change? → YES
- Security? → YES
- Prototype? → NO (optional)
- UI only? → NO (optional)
```

---

## Step 5: Build (Ralph Wiggum Loop)

For issues with clear MECE acceptance criteria:

```python
iteration = 0
max_iterations = 10

while not all_criteria_met(issue) and iteration < max_iterations:
    iteration += 1

    # Agent implements
    changes = agent.implement(issue, current_state)

    # Run tests
    test_result = run_tests()
    if not test_result.passed:
        agent.fix_tests(test_result.failures)
        continue

    # Run linter
    lint_result = run_linter()
    if not lint_result.clean:
        agent.fix_lint(lint_result.issues)
        continue

    # Check each acceptance criterion
    for criterion in issue.acceptance_criteria:
        if not criterion.is_met():
            agent.address_criterion(criterion)

    # Context management
    if context_usage() > 0.8:
        trigger_autocompact()

if iteration >= max_iterations:
    escalate_to_human("Max iterations reached")
```

**Exit conditions:**
- ✅ All acceptance criteria met
- ✅ Tests pass
- ✅ Linter clean
- ❌ Max iterations → escalate

## Step 6: Pre-Commit Review

**BEFORE committing**, run compound-engineering reviews:

```
Launch in parallel (Task tool):

1. compound-engineering:review:code-simplicity-reviewer
   → YAGNI violations
   → Unnecessary complexity

2. compound-engineering:review:security-sentinel
   → Security vulnerabilities
   → Data exposure risks

3. compound-engineering:review:pattern-recognition-specialist
   → Anti-patterns
   → Naming consistency
```

**Language-specific reviewers:**
```
Python:     compound-engineering:review:kieran-python-reviewer
Rails:      compound-engineering:review:kieran-rails-reviewer
TypeScript: compound-engineering:review:kieran-typescript-reviewer
Frontend:   compound-engineering:review:julik-frontend-races-reviewer
```

### Security Hardening Checklist

**Evaluate EVERY PR against these criteria:**

| Category | Check | Required For |
|----------|-------|--------------|
| **Rate Limiting** | API endpoints have rate limits | All API routes |
| **RLS** | Row Level Security enabled | All database tables |
| **Secrets** | Keys in Secrets Manager (not env) | Production deployments |
| **CAPTCHA** | Bot protection on forms | Auth, signup, contact forms |
| **HTTPS** | TLS enforced, no HTTP fallback | All environments |
| **Input Sanitization** | All inputs validated & escaped | User-facing endpoints |
| **Dependencies** | No known vulnerabilities | Monthly audit |

**Quick verification commands:**
```bash
# Check for hardcoded secrets
git secrets --scan

# Audit dependencies
npm audit                    # Node.js
pip-audit                    # Python
bundle audit                 # Ruby

# Check RLS status (Supabase)
supabase db lint --level warning
```

**If any check fails → P1 blocker, do not merge.**

### CI/CD Security Gates (GitHub Actions)

**Required workflows in `.github/workflows/`:**

```yaml
# security.yml - SAST (Static Analysis)
name: Security Scan
on: [push, pull_request]
jobs:
  sast:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      # CodeQL for code scanning
      - uses: github/codeql-action/init@v3
        with:
          languages: javascript, python  # adjust per project
      - uses: github/codeql-action/analyze@v3

      # Semgrep for pattern matching
      - uses: returntocorp/semgrep-action@v1
        with:
          config: p/security-audit p/secrets

      # Dependency audit
      - run: npm audit --audit-level=high

      # Secret scanning
      - uses: trufflesecurity/trufflehog@main
        with:
          path: ./

  dast:
    runs-on: ubuntu-latest
    needs: deploy-preview  # Run against preview deployment
    steps:
      # OWASP ZAP for dynamic scanning
      - uses: zaproxy/action-baseline@v0.12.0
        with:
          target: ${{ env.PREVIEW_URL }}
          rules_file_name: '.zap/rules.tsv'
          allow_issue_writing: false
```

**Monthly dependency updates:**
```yaml
# dependabot.yml
version: 2
updates:
  - package-ecosystem: "npm"
    directory: "/"
    schedule:
      interval: "monthly"
    open-pull-requests-limit: 10

  - package-ecosystem: "pip"
    directory: "/"
    schedule:
      interval: "monthly"
```

**Security gate summary:**
| Gate | Tool | Blocks PR? |
|------|------|------------|
| SAST | CodeQL, Semgrep | Yes (high/critical) |
| DAST | OWASP ZAP | Yes (high/critical) |
| Secrets | TruffleHog | Yes (any finding) |
| Dependencies | npm/pip audit | Yes (high/critical) |
| RLS | Supabase lint | Yes (missing RLS) |

## Step 7: Fix Review Issues

| Priority | Action |
|----------|--------|
| P1 (Critical) | Fix immediately, no exceptions |
| P2 (Important) | Fix before commit |
| P3 (Nice-to-have) | Document, may skip with justification |

```
for finding in review_findings:
    if finding.priority in ['P1', 'P2']:
        agent.fix(finding)
        verify_fix(finding)
```

## Step 8: Commit & PR

```bash
# Stage all changes
git add -A

# Commit with conventional format
git commit -m "$(cat <<'EOF'
feat({scope}): {description}

- {change 1}
- {change 2}
- {change 3}

Closes #{issue_number}

Co-Authored-By: Claude Code <noreply@anthropic.com>
EOF
)"

# Push branch
git push -u origin feature/{issue-id}

# Create PR
gh pr create \
  --title "feat({scope}): {description}" \
  --body "## Summary
- {bullet points}

## Test plan
- [ ] {test 1}
- [ ] {test 2}

Closes #{issue_number}

🤖 Generated with Claude Code"
```

## Step 9: Wait for CodeRabbit (Background Check)

After creating the PR, launch a **non-blocking** background check:

### Implementation

Use Bash with `run_in_background: true`:
```bash
# Background task — returns immediately, notifies when done
OWNER=$(gh repo view --json owner -q '.owner.login')
REPO=$(gh repo view --json name -q '.name')
sleep 300 && echo "=== CodeRabbit Review Check (Attempt 1/3) ===" && gh api "repos/$OWNER/$REPO/pulls/{pr_number}/reviews" --jq '.[] | select(.user.login | test("coderabbit"; "i")) | {state, body}' 2>/dev/null; gh api "repos/$OWNER/$REPO/pulls/{pr_number}/comments" --jq '[.[] | select(.user.login | test("coderabbit"; "i"))] | length' 2>/dev/null | xargs -I{} echo "CodeRabbit comments: {}"
```

### Behavior

1. Launch background task immediately after PR push
2. Inform user: "CodeRabbit Background-Check läuft (5 Min)"
3. Continue with other work if available
4. When notified (task completes): parse output
   - If review found → proceed to Step 10 (address feedback)
   - If no review → launch second background check (5 more min)
5. Max 3 attempts (15 min total), then warn and ask user

### Key Rules

- **NEVER** use blocking `sleep` in foreground
- **ALWAYS** use `run_in_background: true` for the wait
- Between checks: ask user if they want to continue waiting or proceed

## Step 10: Address CodeRabbit Feedback

```
while has_unresolved_coderabbit_comments():
    comments = fetch_coderabbit_comments(pr_number)

    for comment in comments:
        if comment.type == 'must_fix':
            agent.fix(comment)
        elif comment.type == 'suggestion':
            if worth_implementing(comment):
                agent.fix(comment)
            else:
                reply_with_justification(comment)

    # Push fixes
    git add -A
    git commit --amend --no-edit
    git push -f

    # Wait for re-review
    sleep 180
```

## Step 11: Merge & Cleanup

```bash
# Merge PR (squash preferred for clean history)
gh pr merge {pr_number} --squash --delete-branch

# Return to main repo
cd ..

# Remove worktree
git worktree remove .worktrees/{issue-id}

# Update main
git checkout main
git pull

# Update issue status
# Linear: mcp__linear__update_issue --state "Done"
# GitHub: gh issue close {issue_number}
```

## Step 12: CodeRabbit Test Generation (Post-Merge)

**After merge**, request CodeRabbit to generate additional unit tests:

```bash
# Create test generation issue
gh issue create \
  --title "test: Add unit tests for #{issue_number}" \
  --body "## Context
Merged #{issue_number} - {description}

## Request
@coderabbitai Please analyze the merged code and generate unit tests for:
- Uncovered code paths
- Edge cases not yet tested
- Error handling scenarios

## Files to analyze
{list of changed files from PR}

## Acceptance Criteria
- [ ] New tests added for uncovered paths
- [ ] Edge cases documented and tested
- [ ] Test coverage improved

---
*Auto-generated by /develop workflow*"
```

**Alternative: PR comment approach**
```bash
# Comment on merged PR to trigger CodeRabbit
gh pr comment {pr_number} --body "@coderabbitai Please generate unit tests for the code in this PR. Focus on:
1. Uncovered code paths
2. Edge cases
3. Error handling

Create a follow-up PR with the tests."
```

**Benefits:**
- Doesn't block feature delivery
- CodeRabbit sees final merged code (not WIP)
- Builds test coverage incrementally
- Tests written with full context of implementation

**When to skip:**
- TDD was used (tests already comprehensive)
- Trivial changes (config, docs)
- Test coverage already >90% for changed files

---

# PARALLEL EXECUTION (Epic Mode)

For epics or multiple issues:

```
1. Fetch all issues in epic
2. Build dependency graph
3. Identify independent tracks
4. Spawn parallel agents (max 3-5)

Track 1: [Issue A] → [Issue D] → [Issue G]
Track 2: [Issue B] → [Issue E]
Track 3: [Issue C] → [Issue F]

Each track in separate worktree.
Orchestrator monitors and coordinates.
```

**Orchestrator responsibilities:**
- Monitor agent progress
- Handle blockers (pause dependent tracks)
- Autocompact at 80% context
- Aggregate results
- Report status

---

# CONTEXT MANAGEMENT

## Scoping Rule
Each issue must be completable in **50% of context window**.

**If too large:**
```
1. Identify logical split points
2. Propose sub-issues to user
3. Create sub-issues
4. Build in sequence
```

## Autocompact Trigger
At **80% context usage**:
```
1. Save current state
2. Trigger /compact
3. Resume with fresh context
4. Load saved state
```

---

# QUICK REFERENCE

| Step | Action | Tools |
|------|--------|-------|
| 1. Fetch | Get issue details | Linear MCP, gh CLI |
| 2. Select | Choose agent | Decision matrix |
| 3. Deps | Check blockers | Dependency analysis |
| 4. Worktree | Isolate work | git worktree |
| 4.5. TDD | Write tests first (if required) | pytest, jest |
| 5. Build | Implement | Ralph Wiggum loop |
| 6. Review | Pre-commit + security checklist | compound-engineering:review |
| 6.5. SAST | Static security scan (CI) | CodeQL, Semgrep, TruffleHog |
| 7. Fix | Address findings | Agent iteration |
| 8. PR | Commit and push | git, gh CLI |
| 9. Wait | CodeRabbit + DAST review | OWASP ZAP, CodeRabbit |
| 10. Iterate | Fix CR comments | Loop until approved |
| 11. Merge | Squash and clean | gh pr merge |
| 12. Tests | CodeRabbit test generation | gh issue/comment |

---

# EXAMPLES

## Single Issue
```
User: /develop SCA-123

Claude: Fetching SCA-123 from Linear...
→ Title: Add user authentication
→ Acceptance criteria: 3 items
→ Dependencies: None
→ Scope: Medium (fits in context)

Creating worktree: .worktrees/SCA-123
Agent: Claude Code (complex backend)

[TDD Check]
→ API change detected → TDD REQUIRED
→ Writing tests first...

[Building...]
→ Iteration 1: Tests written (red)
→ Iteration 2: Basic auth implemented (green)
→ Iteration 3: Refactor + lint fixes

[Review...]
→ Security: PASSED
→ Simplicity: 1 P2 finding → Fixed
→ Patterns: PASSED

[PR Created]
→ Waiting for CodeRabbit...
→ 2 comments → Fixed
→ CodeRabbit approved ✓

[Merged]
→ PR #47 merged to main
→ Worktree cleaned up
→ SCA-123 marked Done

[Post-Merge]
→ Requesting CodeRabbit test generation...
→ Follow-up issue created: #48

Complete! 🎉
```

## Feature (No Issue)
```
User: /develop "Add dark mode support"

Claude: No existing issue found. Creating...

[Creating Issue]
→ Title: Add dark mode support
→ Acceptance Criteria:
  - [ ] Theme toggle in settings
  - [ ] Persists across sessions
  - [ ] All components support both themes
  - [ ] No flash on initial load

Confirm and proceed? (y/n)

User: y

Claude: Issue SCA-456 created.
[Continues with standard workflow...]
```

## Epic
```
User: /develop epic:SCA-100

Claude: Fetching epic SCA-100...
→ 5 issues found
→ Building dependency graph...

Independent tracks identified:
Track 1: SCA-101 → SCA-104
Track 2: SCA-102 → SCA-105
Track 3: SCA-103

Spawning 3 parallel agents...

[Track 1] SCA-101: Building... ✓ Merged
[Track 2] SCA-102: Building... ✓ Merged
[Track 3] SCA-103: Building... ✓ Merged
[Track 1] SCA-104: Building... ✓ Merged
[Track 2] SCA-105: Building... ✓ Merged

Epic complete!
→ 5/5 issues merged
→ All CodeRabbit approved
→ All worktrees cleaned
```

---

# REFERENCES

- Related: `/init-repo` for project setup
- Worktree guide: `git worktree --help`
- Linear MCP: `mcp__linear__*`
- Review agents: `compound-engineering:review:*`
- Ralph Wiggum: Agent-native autonomous loop
