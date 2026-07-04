# Tools & Infrastructure

> Document every tool, cost, and config in your setup here.
> It keeps *you* oriented — and tells Claude Code what's available.
>
> New here? See the **Prerequisites** section in `README.md` for how to install
> and authenticate each CLI (`gh auth login`, `vercel login`, etc.).

## AI & coding
| Tool | Cost | Purpose |
|------|------|---------|
| Claude Code | Pro or Max subscription | AI coding agent |
| [Code review] | [see CLAUDE.md] | AI code review |

### Code-review options
| Tool | Cost | Setup |
|------|------|-------|
| CodeRabbit | Free for open source, paid for private repos | `.coderabbit.yaml` in the repo, then connect it at coderabbit.ai |
| Claude Code | Included in your subscription | `claude "Review this PR"` in the terminal |
| GitHub Copilot | Paid add-on | Automatic on GitHub PRs |
| Manual | Free | Review checklist in `CLAUDE.md` |

## Development
| Tool | Cost | Purpose |
|------|------|---------|
| GitHub | Free | Repos, issues, PRs |
| GitHub CLI (`gh`) | Free | Issues/PRs from the terminal |
| [Deployment] | [Free/Pro] | [e.g. Vercel, Netlify, Railway] |
| [Database] | [Free/Pro] | [e.g. Supabase, PlanetScale, Turso] |

## Productivity
| Tool | Cost | Purpose |
|------|------|---------|
| [Notes] | [Free] | [e.g. Obsidian, Notion — for session handover] |
| [Project management] | [Free/Pro] | [e.g. Linear, GitHub Issues, Trello] |

## MCP servers (optional)
MCP (Model Context Protocol) extends Claude Code with external tools, so Claude can
interact with these services directly.

| Server | Purpose | Setup |
|--------|---------|-------|
| [e.g. Linear] | Manage issues from inside Claude Code | [docs link] |
| [e.g. Context7] | Framework docs on demand | [docs link] |

> Add an MCP server: `claude mcp add [server-name]` or configure it in `.claude/settings.json`.
> Docs: https://docs.anthropic.com/en/docs/claude-code/mcp
