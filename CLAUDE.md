# CLAUDE.md — Vibe Coding Scaffold

## Projekt
- Name: [DEIN-PROJEKT]
- Typ: [nextjs | react | python | swift | generic]
- Repo: [github.com/user/repo]

## Workflow (NICHT VERHANDELBAR)
```
Issue → Branch (feat/NR-desc) → PR → Review → Merge
```
- NIE direkt auf `main` committen
- 1 Issue = 1 PR
- `Closes #NR` im PR-Body
- Pre-commit hooks NICHT umgehen (`--no-verify` ist verboten)

## Code Review
Vor jedem Merge muss ein Review stattfinden. Wähle eine Option:

| Option | Tool | Kosten |
|--------|------|--------|
| **A) CodeRabbit** | `coderabbit review --plain` | Open Source: kostenlos / Private: ab $258/year |
| **B) Claude Code** | `claude "Reviewe den aktuellen PR auf Bugs, Security und Code-Qualität"` | im Abo enthalten |
| **C) GitHub Copilot** | Auto-Review in GitHub PRs | ab $10/mo |
| **D) Manuell** | Eigene Review-Checkliste (siehe unten) | kostenlos |

<details>
<summary>Manuelle Review-Checkliste</summary>

- [ ] Keine Secrets im Code (API Keys, Tokens, Passwörter)
- [ ] Error Handling vorhanden
- [ ] Tests für neue Funktionen
- [ ] Keine console.log/print Statements
- [ ] PR-Beschreibung erklärt WARUM, nicht nur WAS
</details>

## Session Start
1. Letzte Session-Notiz lesen (im `sessions/` Ordner)
2. Git Status prüfen, offene PRs checken
3. `ONE-THING.md` lesen — was ist heute das wichtigste Ziel?

## Session Ende
1. `LEARNINGS.md` aktualisieren (was wurde gelernt?)
2. Session-Notiz schreiben → `sessions/YYYY-MM-DD-beschreibung.md`
3. Offene TODOs dokumentieren

## Code Patterns
- Inputs: `.trim()` bei env vars, `Array.isArray()` bei API responses
- Shell (macOS): `[[:space:]]` statt `\s`
- Deprecated Warnings = Stopp, sofort fixen
- Keine Secrets in Code — nur `.env` oder Secret Manager

## Tools
| Tool | Zweck | Command |
|------|-------|---------|
| GitHub CLI | Issues, PRs | `gh issue`, `gh pr` |
| Code Review | siehe oben | je nach Option |
| [Deployment] | [z.B. Vercel, Netlify] | `vercel --prod` |
| [Backend] | [z.B. Supabase, Firebase] | `supabase` |
