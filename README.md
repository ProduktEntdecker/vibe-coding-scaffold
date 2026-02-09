# Vibe Coding Scaffold

Ein Template für produktionsreifes Vibe Coding mit Claude Code.

## Was ist das?

Vibe Coding ist toll zum Starten, aber ohne Struktur entstehen schnell Probleme:
Code-Qualität leidet, Wissen geht zwischen Sessions verloren, Projekte werden chaotisch.

Dieses Scaffold gibt dir ein einfaches System, das Claude Code automatisch nutzt:
**CLAUDE.md steuert den Workflow, Session-Handover sichert dein Wissen.**

## Quick Start

```bash
# 1. Repo klonen
git clone https://github.com/ProduktEntdecker/vibe-coding-scaffold mein-projekt
cd mein-projekt

# 2. CLAUDE.md anpassen
# → Projektname, Typ und Repo eintragen

# 3. ONE-THING.md setzen
# → Was willst du in der ersten Session erreichen?

# 4. Code Review einrichten (wähle eine Option)
# → Option A: CodeRabbit — coderabbit.ai → Repo verbinden
#   (Open Source: kostenlos / Private Repos: limitiert oder $258/year)
# → Option B: Claude Code selbst als Reviewer nutzen (im Abo enthalten)
# → Option C: GitHub Copilot Code Review (ab $10/mo)
# → Option D: Manuelle Checkliste (in CLAUDE.md enthalten)

# 5. Los geht's
claude
```

## Dateien

```
├── CLAUDE.md              # Zentrale Steuerung für Claude Code
│                          # (Claude liest das automatisch beim Start)
├── ONE-THING.md           # Fokus: Was ist das wichtigste Ziel?
├── LEARNINGS.md           # Wissen das über Sessions erhalten bleibt
├── TOOLS.md               # Welche Tools nutzt du? (Kosten, Commands)
├── .coderabbit.yaml       # Code Review Config (optional, nur für CodeRabbit)
└── sessions/              # Session-Notizen für Handover
    └── 2026-01-15-auth-eingebaut.md  (Beispiel)
```

## Wie funktioniert das?

### 1. Session starten
Claude liest automatisch `CLAUDE.md` und kennt damit deinen Workflow.
Dann liest du (oder Claude) die letzte Session-Notiz und `ONE-THING.md`.

```
"Hey Claude, lies die letzte Session-Notiz und ONE-THING.md.
 Was war der Stand und was ist heute dran?"
```

### 2. Entwickeln
Claude folgt dem Workflow aus `CLAUDE.md`:
```
Code schreiben → Tests schreiben → Review → Commit
```
Wichtig: Nie direkt auf `main`. Immer Issue → Branch → PR → Review → Merge.

### 3. Session beenden
Am Ende jeder Session: Wissen sichern.

```
"Hey Claude, schreib eine Session-Notiz in sessions/ und
 update LEARNINGS.md mit dem was wir heute gelernt haben."
```

Das ist der ganze Trick: **Claude vergisst zwischen Sessions, aber Markdown nicht.**

## Warum dieses Setup?

| Problem | Lösung |
|---------|--------|
| Claude vergisst zwischen Sessions | `LEARNINGS.md` + Session-Handover |
| Code-Qualität ohne menschlichen Reviewer | AI Code Review (CodeRabbit, Claude, Copilot) |
| Kein Fokus, zu viele Baustellen | `ONE-THING.md` pro Session |
| Secrets landen im Code | Review-Checks + `.env` Konvention |
| Jedes Projekt funktioniert anders | `CLAUDE.md` erzwingt einheitlichen Workflow |

## Tipps für den Einstieg

1. **Fang klein an.** Du brauchst nicht alle Tools sofort. `CLAUDE.md` + `ONE-THING.md` reichen für den Start.
2. **Session-Notizen sind Gold.** Auch wenn es sich umständlich anfühlt — nach 2 Wochen wirst du froh sein.
3. **Code Review ist Pflicht.** Egal welches Tool: Nie ohne Review mergen. Claude macht Fehler.
4. **LEARNINGS.md pflegen.** Wenn Claude den gleichen Fehler zweimal macht, schreib es rein.

## Weiterführend

- [Claude Code Docs](https://docs.anthropic.com/en/docs/claude-code)
- [CLAUDE.md Best Practices](https://docs.anthropic.com/en/docs/claude-code/claude-md)
- [CodeRabbit](https://coderabbit.ai) — Open Source: kostenlos, Private Repos: Pro-Plan
- [MCP Server einrichten](https://docs.anthropic.com/en/docs/claude-code/mcp)
