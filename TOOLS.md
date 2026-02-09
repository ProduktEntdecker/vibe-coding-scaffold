# Tools & Infrastruktur

> Dokumentiere hier alle Tools, Kosten und Konfigurationen deines Setups.
> Hilft dir den Überblick zu behalten — und Claude Code weiß, was verfügbar ist.

## AI & Coding
| Tool | Kosten | Zweck |
|------|--------|-------|
| Claude Code | ab $20/mo (Pro) oder $200/mo (Max) | AI Coding Agent |
| [Code Review] | [siehe CLAUDE.md] | AI Code Review |

### Code Review Optionen
| Tool | Kosten | Setup |
|------|--------|-------|
| CodeRabbit | Open Source: kostenlos, Private: ab $258/year | `.coderabbit.yaml` im Repo, dann `coderabbit.ai` → Repo verbinden |
| Claude Code | im Abo enthalten | `claude "Reviewe diesen PR"` direkt im Terminal |
| GitHub Copilot | ab $10/mo | Automatisch in GitHub PRs |
| Manuell | kostenlos | Review-Checkliste in `CLAUDE.md` |

## Development
| Tool | Kosten | Zweck |
|------|--------|-------|
| GitHub | Free | Repos, Issues, PRs |
| [Deployment] | [Free/Pro] | [z.B. Vercel, Netlify, Railway] |
| [Datenbank] | [Free/Pro] | [z.B. Supabase, PlanetScale, Turso] |

## Produktivität
| Tool | Kosten | Zweck |
|------|--------|-------|
| [Notizen] | [Free] | [z.B. Obsidian, Notion — für Session-Handover] |
| [Projektmanagement] | [Free/Pro] | [z.B. Linear, GitHub Issues, Trello] |

## MCP Servers (optional)
MCP (Model Context Protocol) erweitert Claude Code um externe Tools.
Claude kann dann direkt mit diesen Services interagieren.

| Server | Zweck | Einrichtung |
|--------|-------|-------------|
| [z.B. Linear] | Issues direkt aus Claude Code | [Docs-Link] |
| [z.B. Context7] | Framework-Docs on-demand | [Docs-Link] |

> MCP einrichten: `claude mcp add [server-name]` oder in `.claude/settings.json`
> Docs: https://docs.anthropic.com/en/docs/claude-code/mcp
