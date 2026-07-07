# Vibe Coding Scaffold

A template for production-ready "vibe coding" with [Claude Code](https://docs.anthropic.com/en/docs/claude-code).

## What is this?

Vibe coding — letting an AI agent drive most of the implementation — is great for
getting started, but without structure it goes sideways fast: code quality slips,
knowledge is lost between sessions, and projects turn into a mess.

This scaffold gives you a small system that Claude Code uses automatically:
**`CLAUDE.md` drives the workflow, session handover preserves your knowledge, and
two bundled skills (`/init-repo`, `/develop`) turn ideas into shipped features.**

The whole trick: **Claude forgets between sessions, but Markdown doesn't.**

---

## Prerequisites — set up your tools first (newbie-friendly)

You don't need everything below to start. The **required** tools get you running;
the **optional** ones are only needed if your project actually deploys to Vercel,
uses Supabase, etc. Commands are for **macOS**; Linux notes are inline, and on
**Windows** use [WSL2](https://learn.microsoft.com/windows/wsl/install) and follow
the Linux steps.

### 0. A package manager (macOS)

[Homebrew](https://brew.sh) is the easiest way to install the CLIs below:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```
*(Linux: use your distro's package manager — `apt`, `dnf`, `pacman` — or Homebrew on Linux.)*

### 1. Required

| Tool | What it's for | Install (macOS) | Then |
|------|---------------|-----------------|------|
| **git** | version control | `brew install git` | `git config --global user.name "You"` + `...user.email` |
| **GitHub CLI (`gh`)** | issues, PRs, repos from the terminal | `brew install gh` | **`gh auth login`** ← people forget this one |
| **Node.js + npm** | runtime for Claude Code + JS/TS projects (install this *before* Claude Code) | `brew install node` | `node --version` (Claude Code needs **≥ 22**) |
| **Claude Code (`claude`)** | the AI coding agent | `npm install -g @anthropic-ai/claude-code` | run `claude` and log in |
| **jq** | JSON parsing used by the `/develop` workflow | `brew install jq` | `jq --version` |

> **Python projects** also need Python 3: `brew install python` (adds `python3`, `pip3`, and `pytest` via `pip install pytest`).

### 2. Optional — only if your project uses them

| Tool | Install when… | Install | Then |
|------|---------------|---------|------|
| **Vercel CLI (`vercel`)** | you deploy a web app to Vercel | `npm install -g vercel` | `vercel login` |
| **Supabase CLI (`supabase`)** | you use Supabase (DB/auth) | `brew install supabase/tap/supabase` | `supabase login` |
| **An AI PR reviewer** | you want automated code review on PRs | *no install* — add a bot to your repo (CodeRabbit, Claude, Codex, Copilot, or Gemini) | see `CLAUDE.md` → Code Review |

### 3. Verify everything

```bash
git --version && gh --version && claude --version && node --version && jq --version
gh auth status        # should say "Logged in to github.com"
```

**Newbie tips & gotchas:**
- **`gh auth login` is the step most people skip** — without it, `gh issue`/`gh pr` fail.
- **Never commit secrets.** Put keys in a local `.env` (git-ignored). The bundled
  pre-commit hook blocks common API-key/secret patterns before they land.
- **Shell quoting bites:** use single quotes for values with `!` or `$`
  (`PASSWORD='a!b'`), and `printf '%s'` (not `echo`) when piping a key into a CLI —
  `echo` adds a newline that breaks many API keys.
- **Start small.** You don't need Vercel + Supabase + CodeRabbit on day one.
  `CLAUDE.md` + `ONE-THING.md` + `git` + `gh` are enough for your first session.

---

## Quick Start

```bash
# 1. Clone this template into your new project
git clone https://github.com/ProduktEntdecker/vibe-coding-scaffold my-project
cd my-project
rm -rf .git && git init          # start your own history

# 2. Personalize CLAUDE.md (project name, type, repo) and set ONE-THING.md
#    (or just run /init-repo below — it does this for you)

# 3. Pick a code-review option (see CLAUDE.md "Code Review")

# 4. Start Claude Code
claude
```

Then, inside Claude Code, use the two bundled skills:

```text
/init-repo          # interview → PRD → plan → issues → scaffolding (new projects)
/develop #1         # take issue #1 all the way to a merged PR
```

---

## The two bundled skills (`.claude/skills/`)

This scaffold ships two Claude Code skills so a fresh clone is a real harness, not
just docs:

- **`/init-repo`** — initializes a new project end to end: a short discovery
  interview, a PRD, an implementation plan (reviewed by parallel agents), issue
  creation (GitHub or Linear), and security scaffolding (a secret-scanning
  pre-commit hook). Templates live in `.claude/skills/init-repo/assets/`.
- **`/develop`** — delivers one issue at a time: issue → branch/worktree →
  implement (TDD when it matters) → **local review pass** → PR → code review →
  merge → cleanup. It encodes hard-won anti-patterns (branch drift, edge-case
  bugs, review-quota etiquette) so you don't rediscover them.

Both are reviewer-agnostic: they work with whichever code-review option you pick.

---

## Files

```text
├── CLAUDE.md              # Central control for Claude Code (read automatically on start)
├── ONE-THING.md           # Focus: the single most important goal right now
├── LEARNINGS.md           # Knowledge that survives across sessions
├── TOOLS.md               # Your tools, their cost, and commands
├── .coderabbit.yaml       # Code-review config (only used if you pick CodeRabbit)
├── .claude/skills/        # Bundled /init-repo and /develop skills
└── sessions/              # Session notes for handover between sessions
```

## How it works

**1. Start a session.** Claude reads `CLAUDE.md` automatically, so it knows your
workflow. Then point it at the last session note and your focus:

```text
"Read the latest note in sessions/ and ONE-THING.md.
 Where did we leave off, and what's the goal today?"
```

**2. Develop.** Claude follows the workflow in `CLAUDE.md`:
`code → tests → commit → PR → review → merge`. Never commit directly to `main` —
always Issue → Branch → PR → Review → Merge (the `/develop` skill does this for you).

**3. End the session.** Save the knowledge:

```text
"Write a session note in sessions/ and update LEARNINGS.md with what we learned."
```

## Why this setup?

| Problem | Solution |
|---------|----------|
| Claude forgets between sessions | `LEARNINGS.md` + session handover in `sessions/` |
| Code quality with no human reviewer | AI PR reviewers (CodeRabbit, Claude, Codex, Copilot, Gemini) or a manual checklist — see `CLAUDE.md` |
| No focus, too many half-finished things | `ONE-THING.md` per session |
| Secrets end up in the code | Pre-commit secret scanning + `.env` convention |
| Every project works differently | `CLAUDE.md` enforces one workflow; `/init-repo` + `/develop` standardize delivery |

## Further reading

- [Claude Code docs](https://docs.anthropic.com/en/docs/claude-code)
- [CLAUDE.md best practices](https://docs.anthropic.com/en/docs/claude-code/claude-md)
- [Setting up MCP servers](https://docs.anthropic.com/en/docs/claude-code/mcp)
- [CodeRabbit](https://coderabbit.ai) — free for open source, paid for private repos
