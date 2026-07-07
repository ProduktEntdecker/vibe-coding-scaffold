# CLAUDE.md — Vibe Coding Scaffold

## Project
- Name: [YOUR-PROJECT]
- Type: [nextjs | react | python | swift | generic]
- Repo: [github.com/user/repo]

## Bundled skills
This repo ships two Claude Code skills in `.claude/skills/`:
- **`/init-repo`** — initialize a new project (interview → PRD → plan → issues → scaffolding).
- **`/develop`** — deliver one issue end to end (branch → implement → review → PR → merge).

Use `/init-repo` once when starting a new project; use `/develop <issue>` for each feature or bug.

## Workflow (NON-NEGOTIABLE)
```
Issue → Branch (feat/<issue>-<short-desc>) → PR → Review → Merge
```
(The `/develop` skill uses this exact branch convention.)
- NEVER commit directly to `main`.
- 1 issue = 1 PR.
- Put `Closes #NR` in the PR body.
- Do NOT bypass pre-commit hooks (`--no-verify` is forbidden).

## Code Review
A review must happen before every merge. Add one or more **AI PR reviewers** to
your GitHub repo — each one comments independently on every PR, so you can run
several at once. For open-source repos, CodeRabbit and Gemini are free.

| Reviewer | How to add | Trigger | Cost |
|----------|-----------|---------|------|
| **CodeRabbit** | Connect the repo at [coderabbit.ai](https://coderabbit.ai) (`.coderabbit.yaml` is included) | Auto on PR, or comment `@coderabbitai review` | Free for OSS / paid for private |
| **Claude** | Install the [Claude GitHub app](https://docs.anthropic.com/en/docs/claude-code/github-actions) (`claude-code-action`) | Comment `@claude`, or an auto-review workflow | Claude subscription / API |
| **OpenAI Codex** | Enable code review in [Codex settings](https://developers.openai.com/codex/integrations/github) for the repo | Comment `@codex review`, or auto | ChatGPT plan / API |
| **GitHub Copilot** | Add Copilot as a reviewer on the PR (GitHub-native) | Reviewers → Copilot, or auto | Copilot subscription |
| **Gemini Code Assist** | Install the free [Gemini GitHub app](https://github.com/apps/gemini-code-assist) | Auto on PR, or comment `/gemini review` | Free |
| **Manual** | Use the checklist below | — | Free |

Customize a reviewer's behavior with its config: `.coderabbit.yaml` (CodeRabbit),
`AGENTS.md` (Codex), or this `CLAUDE.md` (Claude). You can also review locally
without any bot: `claude "Review the current PR for bugs, security, and code quality"`.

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
