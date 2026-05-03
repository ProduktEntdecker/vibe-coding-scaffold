# Infrastructure Docs Reference

This skill follows patterns from the infrastructure-docs repository.

## Location
`~/Documents/GitHub/infrastructure-docs/`

## Key Documents

### Security
`SECURITY.md` - Security guidelines for all projects
- Never commit secrets, API keys, credentials
- Use .env.example templates
- Pre-commit hooks for scanning

### Project Initialization
`PROJECT-INITIALIZATION.md` - Full initialization system documentation
- Template structure
- Auto-detection
- Environment variables

### Workflow
`WORKFLOW.md` - Development workflow patterns
- Test-first development
- Pre-commit security
- Session management

## Templates Directory (planned)
`~/.claude/templates/` - Reusable templates
- `.coderabbit.yaml`
- `.pre-commit-config.yaml`
- Project-specific configs

## Integration

This skill implements the patterns described in infrastructure-docs:
1. Security hooks (pre-commit with secret/PII detection)
2. Standard directory structure
3. CLAUDE.md templates
4. .gitignore patterns

## Updates

When infrastructure-docs is updated, this skill should be reviewed to ensure alignment.
