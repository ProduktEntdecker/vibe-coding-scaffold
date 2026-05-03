# Init-Repo Skill

Initialize new projects: from discovery interview through PRD, implementation plan, and issue tracking setup.

**Related Skill**: After init, use `/develop` to build features and issues.

## When to Use

- Starting a new project from scratch
- Setting up project documentation (PRD, Implementation Plan)
- Creating GitHub/Linear project with issues
- Setting up security infrastructure (pre-commit hooks)

---

# PHASE 1: DISCOVERY

## 1.1 Discovery Interview

**ALWAYS start by interviewing the user.** Use AskUserQuestion tool:

### Question Set 1: Project Basics
```
1. What is the project name?
2. What problem does it solve? (one sentence)
3. Who is the target user?
```

### Question Set 2: Technical Scope
```
4. What type of project? (python, nodejs, nextjs, generic)
5. Will it need a database? Which one?
6. Will it need external APIs? Which ones?
7. What's the deployment target? (local, cloud, both)
```

### Question Set 3: Requirements
```
8. What are the 3 most important features for v1?
9. What's explicitly OUT of scope for v1?
10. Any existing systems it needs to integrate with?
```

### Question Set 4: Constraints
```
11. What's the timeline? (prototype, MVP, production)
12. Any regulatory requirements? (GDPR, GoBD, etc.)
13. Solo developer or team?
```

---

# PHASE 2: PRD

## 2.1 Write PRD

Create `docs/PRD.md` from interview answers:

```markdown
# Product Requirements Document: {Project Name}

## Overview
**Problem Statement**: {one sentence}
**Target User**: {from interview}
**Timeline**: {prototype/MVP/production}

## Goals
### In Scope (v1)
- {feature 1}
- {feature 2}
- {feature 3}

### Out of Scope (v1)
- {explicitly excluded items}

## Technical Architecture
**Project Type**: {python/nodejs/nextjs}
**Database**: {if any}
**External APIs**: {list}
**Deployment**: {target}

## Constraints
- {regulatory requirements}
- {integration requirements}

## Success Criteria
- [ ] {measurable criterion 1}
- [ ] {measurable criterion 2}
- [ ] {measurable criterion 3}
```

## 2.2 Optional: ChatPRD Review

If ChatPRD MCP available:
```
Review PRD for:
- Completeness check
- Ambiguity detection
- Missing edge cases
- Scope creep warnings
```

---

# PHASE 3: IMPLEMENTATION PLAN

## 3.1 Create Implementation Plan

Create `docs/IMPLEMENTATION-PLAN.md` using template from assets.

Key sections:
- Architecture Overview (diagram)
- Technology Stack with rationale
- Implementation Phases (Foundation → Core → Integration)
- Dependencies & Blockers (critical path)
- Risk Assessment
- Estimated Effort

## 3.2 Review with Stakeholders

Use Task tool to spawn **parallel review agents**:

```
Launch 3 agents in parallel:

1. compound-engineering:review:architecture-strategist
   → Review for architectural soundness
   → Identify scalability issues

2. compound-engineering:review:security-sentinel
   → Security audit of proposed architecture
   → OWASP compliance check
   → Data protection assessment

3. compound-engineering:review:performance-oracle
   → Performance bottleneck identification
   → Scalability concerns
```

**Consolidate feedback** into `docs/PLAN-REVIEW.md`:
- CTO concerns (architecture)
- Architect concerns (design patterns)
- Security Officer concerns (vulnerabilities)

**Address ALL concerns** before proceeding.

---

# PHASE 4: PROJECT TRACKING

## 4.1 Ask: GitHub or Linear?

```
AskUserQuestion:
"Where should I create the project tracking?"
Options:
- GitHub Projects (Issues + Project Board)
- Linear (with MCP integration)
```

## 4.2 Create Project & Issues

### If GitHub:
```bash
gh project create "{Project Name}" --owner @me
gh issue create --title "{Feature 1}" --body "{spec}"
```

### If Linear:
```
mcp__linear__create_project
mcp__linear__create_issue for each feature
```

### Issue Template (MECE Acceptance Criteria)

Use `assets/ISSUE.md.template`:

```markdown
## Description
{What this issue accomplishes}

## Acceptance Criteria (MECE)
- [ ] {Mutually Exclusive criterion 1}
- [ ] {Mutually Exclusive criterion 2}
- [ ] {Collectively Exhaustive - covers all cases}

## Technical Notes
- Files to modify: {list}
- Dependencies: {other issues}
- Estimated scope: {small/medium/large}

## Out of Scope
- {What this issue explicitly does NOT include}
```

## 4.3 CodeRabbit Issue Improvement

For each issue, review for:
- Clarity of acceptance criteria
- Completeness of technical spec
- Appropriate scope (achievable in 1 agent session)
- Missing edge cases

Update issues with improvements.

---

# PHASE 5: SCAFFOLDING

## 5.1 Create Directory Structure

Run `scripts/init-repo.sh` or create manually:

```
project/
├── CLAUDE.md              # Project instructions
├── .gitignore             # Ignore patterns
├── .env.example           # Environment template
├── docs/
│   ├── PRD.md             # Product Requirements
│   └── IMPLEMENTATION-PLAN.md
├── scripts/
│   └── hooks/
│       └── pre-commit     # Security hook
└── src/                   # Source code (project-type specific)
```

## 5.2 Install Pre-Commit Hook

```bash
cp scripts/hooks/pre-commit .git/hooks/pre-commit
chmod +x .git/hooks/pre-commit
```

## 5.3 Verify Installation

- [ ] `docs/PRD.md` exists
- [ ] `docs/IMPLEMENTATION-PLAN.md` exists
- [ ] `.git/hooks/pre-commit` executable
- [ ] CLAUDE.md configured
- [ ] All issues created in GitHub/Linear

---

# OUTPUT

After running init-repo, you have:

```
✓ docs/PRD.md                    - Requirements documented
✓ docs/IMPLEMENTATION-PLAN.md    - Technical plan reviewed
✓ docs/PLAN-REVIEW.md            - Stakeholder sign-off
✓ GitHub/Linear Project          - Tracking setup
✓ N issues with MECE criteria    - Ready to develop
✓ Pre-commit hooks               - Security enabled
✓ CLAUDE.md                      - Agent instructions
```

**Next step**: Use `/develop` skill to build features and issues.

---

# TEMPLATES

```
~/.claude/skills/init-repo/assets/
├── pre-commit              # Security hook
├── gitignore-template      # .gitignore
├── CLAUDE.md.template      # Project instructions
├── PRD.md.template         # Product Requirements
├── IMPL-PLAN.md.template   # Implementation Plan
├── ISSUE.md.template       # Issue template
└── env.example.template    # Environment template
```

---

# QUICK REFERENCE

| Phase | Output | Tools |
|-------|--------|-------|
| 1. Discovery | Interview answers | AskUserQuestion |
| 2. PRD | docs/PRD.md | Write, ChatPRD MCP |
| 3. Plan | docs/IMPLEMENTATION-PLAN.md | Task (review agents) |
| 4. Tracking | GitHub/Linear issues | gh CLI, Linear MCP |
| 5. Scaffold | Project structure | init-repo.sh |

---

# EXAMPLE

```
User: Initialize a new Python API for invoice processing

Claude: Starting project initialization...

[Phase 1: Discovery]
→ 13 interview questions answered

[Phase 2: PRD]
→ docs/PRD.md created
→ ChatPRD review: 2 suggestions incorporated

[Phase 3: Implementation Plan]
→ docs/IMPLEMENTATION-PLAN.md created
→ Architecture review: PASSED
→ Security review: 1 concern addressed
→ Performance review: PASSED

[Phase 4: Project Tracking]
→ Linear project created
→ 8 issues with MECE criteria

[Phase 5: Scaffolding]
→ Directory structure created
→ Pre-commit hooks installed

Project initialized!
Run `/develop SCA-101` to start building.
```

---

# REFERENCES

- Infrastructure Docs: `~/Documents/GitHub/infrastructure-docs/`
- Security: `~/Documents/GitHub/infrastructure-docs/SECURITY.md`
- Related: `/develop` skill for building features
