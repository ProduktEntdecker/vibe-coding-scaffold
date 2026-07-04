# CLAUDE.md — Vibe Coding Scaffold

## Project
- Name: [YOUR-PROJECT]
- Type: [nextjs | react | python | swift | generic]
- Repo: [github.com/user/repo]

## Bundled skills
This repo ships two Claude Code skills in `.claude/skills/`:
- **`/init-repo`** — initialize a new project (interview → PRD → plan → issues → scaffolding).
- **`/develop`** — deliver one issue end to end (branch → implement → review → PR → merge).

Use `/init-repo` once when starting; use `/develop <issue>` for each feature or bug.

## Workflow (NON-NEGOTIABLE)
```
Issue → Branch (feat/NR-desc) → PR → Review → Merge
```
- NEVER commit directly to `main`.
- 1 issue = 1 PR.
- Put `Closes #NR` in the PR body.
- Do NOT bypass pre-commit hooks (`--no-verify` is forbidden).

## Code Review
A review must happen before every merge. Pick one option:

| Option | Tool | Cost |
|--------|------|------|
| **A) CodeRabbit** | Connect the repo at coderabbit.ai (`.coderabbit.yaml` is included) | Free for open source / paid for private repos |
| **B) Claude Code** | `claude "Review the current PR for bugs, security, and code quality"` | Included in your Claude subscription |
| **C) GitHub Copilot** | Automatic review on GitHub PRs | Paid add-on |
| **D) Manual** | Your own checklist (below) | Free |

<details>
<summary>Manual review checklist</summary>

- [ ] No secrets in the code (API keys, tokens, passwords)
- [ ] Error handling is present
- [ ] Tests for new functionality
- [ ] No stray `console.log` / `print` statements
- [ ] The PR description explains WHY, not just WHAT
</details>

## Session start
1. Read the latest session note (in `sessions/`).
2. Check git status and open PRs.
3. Read `ONE-THING.md` — what is today's single most important goal?

## Session end
1. Update `LEARNINGS.md` (what did we learn?).
2. Write a session note → `sessions/YYYY-MM-DD-description.md`.
3. Document any open TODOs.

## Code patterns
- Inputs: `.trim()` env vars; `Array.isArray()` API responses before iterating.
- Shell (macOS): use `[[:space:]]` instead of `\s`.
- Deprecation warnings = stop and fix immediately.
- No secrets in code — only `.env` or a secret manager.

## Tools
| Tool | Purpose | Command |
|------|---------|---------|
| GitHub CLI | issues, PRs | `gh issue`, `gh pr` |
| Code review | see above | depends on your option |
| [Deployment] | [e.g. Vercel, Netlify] | `vercel --prod` |
| [Backend] | [e.g. Supabase, Firebase] | `supabase` |

See `TOOLS.md` for the full tool/cost inventory and `README.md` for first-time setup.
