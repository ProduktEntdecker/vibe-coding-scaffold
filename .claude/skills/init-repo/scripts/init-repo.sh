#!/bin/bash
# init-repo.sh - Initialize a new repository with security scaffolding
#
# Usage: init-repo.sh [project-type] [project-name] [target-dir]
#   project-type: python, nodejs, nextjs, generic (default: auto-detect)
#   project-name: Name of the project (default: directory name)
#   target-dir:   Directory to initialize (default: current directory)
#
# Created by init-repo skill

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Get script directory (where assets are stored)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ASSETS_DIR="$(cd "$SCRIPT_DIR/../assets" && pwd)"

# Arguments
PROJECT_TYPE="${1:-auto}"
PROJECT_NAME="${2:-}"
TARGET_DIR="${3:-.}"

# Resolve target directory
TARGET_DIR="$(cd "$TARGET_DIR" 2>/dev/null && pwd || echo "$TARGET_DIR")"

# Auto-detect project name from directory
if [ -z "$PROJECT_NAME" ]; then
    PROJECT_NAME="$(basename "$TARGET_DIR")"
fi

# Derive a valid identifier (dir/module name) from the display name.
# Project names may contain spaces/uppercase/hyphens; those are invalid in a
# Python module path, so keep PROJECT_NAME for display and MODULE_NAME for code.
MODULE_NAME="$(printf '%s' "$PROJECT_NAME" | tr '[:upper:] ' '[:lower:]_' | tr -cd '[:alnum:]_-')"
[ -z "$MODULE_NAME" ] && MODULE_NAME="app"

# Escape sed-replacement metacharacters (\ / &) so a display name containing them
# does not break the template substitutions below.
PROJECT_NAME_SED="$(printf '%s' "$PROJECT_NAME" | sed -e 's/[\\/&]/\\&/g')"

# Auto-detect project type
detect_project_type() {
    if [ -f "$TARGET_DIR/pyproject.toml" ] || [ -f "$TARGET_DIR/setup.py" ] || [ -f "$TARGET_DIR/requirements.txt" ]; then
        echo "python"
    elif [ -f "$TARGET_DIR/next.config.js" ] || [ -f "$TARGET_DIR/next.config.mjs" ]; then
        echo "nextjs"
    elif [ -f "$TARGET_DIR/package.json" ]; then
        echo "nodejs"
    else
        echo "generic"
    fi
}

if [ "$PROJECT_TYPE" = "auto" ]; then
    PROJECT_TYPE=$(detect_project_type)
fi

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}INIT-REPO: Repository Initialization${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "Project Name: ${GREEN}$PROJECT_NAME${NC}"
echo -e "Project Type: ${GREEN}$PROJECT_TYPE${NC}"
echo -e "Target Dir:   ${GREEN}$TARGET_DIR${NC}"
echo ""

# Create target directory if it doesn't exist
mkdir -p "$TARGET_DIR"
cd "$TARGET_DIR"

# ============================================
# 1. Initialize Git (if needed)
# ============================================
echo -e "${YELLOW}[1/5] Checking Git repository...${NC}"

if [ ! -d ".git" ]; then
    echo "Initializing git repository..."
    git init
    echo -e "${GREEN}Git repository initialized${NC}"
else
    echo -e "${GREEN}Git repository already exists${NC}"
fi

# ============================================
# 2. Create directory structure
# ============================================
echo ""
echo -e "${YELLOW}[2/6] Creating directory structure...${NC}"

mkdir -p scripts/hooks
mkdir -p docs

case "$PROJECT_TYPE" in
    python)
        mkdir -p "src/$MODULE_NAME"
        mkdir -p tests
        touch "src/$MODULE_NAME/__init__.py"
        touch tests/conftest.py
        echo -e "${GREEN}Python structure created${NC}"
        ;;
    nodejs|nextjs)
        mkdir -p __tests__
        echo -e "${GREEN}Node.js structure created${NC}"
        ;;
    generic)
        echo -e "${GREEN}Generic structure created${NC}"
        ;;
esac

# ============================================
# 3. Copy templates
# ============================================
echo ""
echo -e "${YELLOW}[3/6] Copying templates...${NC}"

# Pre-commit hook
if [ -f "$ASSETS_DIR/pre-commit" ]; then
    cp "$ASSETS_DIR/pre-commit" scripts/hooks/pre-commit
    chmod +x scripts/hooks/pre-commit
    echo -e "${GREEN}Pre-commit hook template copied${NC}"
fi

# .gitignore
if [ ! -f ".gitignore" ]; then
    if [ -f "$ASSETS_DIR/gitignore-template" ]; then
        cp "$ASSETS_DIR/gitignore-template" .gitignore
        echo -e "${GREEN}.gitignore created${NC}"
    fi
else
    echo -e "${YELLOW}.gitignore already exists (skipped)${NC}"
fi

# .env.example
if [ ! -f ".env.example" ]; then
    if [ -f "$ASSETS_DIR/env.example.template" ]; then
        cp "$ASSETS_DIR/env.example.template" .env.example
        echo -e "${GREEN}.env.example created${NC}"
    fi
else
    echo -e "${YELLOW}.env.example already exists (skipped)${NC}"
fi

# CLAUDE.md (only if doesn't exist)
if [ ! -f "CLAUDE.md" ]; then
    if [ -f "$ASSETS_DIR/CLAUDE.md.template" ]; then
        # Copy and substitute placeholders
        sed -e "s/{{PROJECT_NAME}}/$PROJECT_NAME_SED/g" \
            -e "s/{{PROJECT_TYPE}}/$PROJECT_TYPE/g" \
            "$ASSETS_DIR/CLAUDE.md.template" > CLAUDE.md

        # Add project-specific commands
        case "$PROJECT_TYPE" in
            python)
                sed -i '' -e 's/{{DEV_COMMAND}}/python -m src.'"$MODULE_NAME"'/g' CLAUDE.md 2>/dev/null || \
                sed -i -e 's/{{DEV_COMMAND}}/python -m src.'"$MODULE_NAME"'/g' CLAUDE.md
                sed -i '' -e 's/{{TEST_COMMAND}}/pytest tests\/ -v/g' CLAUDE.md 2>/dev/null || \
                sed -i -e 's/{{TEST_COMMAND}}/pytest tests\/ -v/g' CLAUDE.md
                sed -i '' -e 's/{{BUILD_COMMAND}}/pip install -e ./g' CLAUDE.md 2>/dev/null || \
                sed -i -e 's/{{BUILD_COMMAND}}/pip install -e ./g' CLAUDE.md
                ;;
            nodejs)
                sed -i '' -e 's/{{DEV_COMMAND}}/npm run dev/g' CLAUDE.md 2>/dev/null || \
                sed -i -e 's/{{DEV_COMMAND}}/npm run dev/g' CLAUDE.md
                sed -i '' -e 's/{{TEST_COMMAND}}/npm test/g' CLAUDE.md 2>/dev/null || \
                sed -i -e 's/{{TEST_COMMAND}}/npm test/g' CLAUDE.md
                sed -i '' -e 's/{{BUILD_COMMAND}}/npm run build/g' CLAUDE.md 2>/dev/null || \
                sed -i -e 's/{{BUILD_COMMAND}}/npm run build/g' CLAUDE.md
                ;;
            nextjs)
                sed -i '' -e 's/{{DEV_COMMAND}}/npm run dev/g' CLAUDE.md 2>/dev/null || \
                sed -i -e 's/{{DEV_COMMAND}}/npm run dev/g' CLAUDE.md
                sed -i '' -e 's/{{TEST_COMMAND}}/npm test/g' CLAUDE.md 2>/dev/null || \
                sed -i -e 's/{{TEST_COMMAND}}/npm test/g' CLAUDE.md
                sed -i '' -e 's/{{BUILD_COMMAND}}/npm run build/g' CLAUDE.md 2>/dev/null || \
                sed -i -e 's/{{BUILD_COMMAND}}/npm run build/g' CLAUDE.md
                ;;
            generic)
                sed -i '' -e 's/{{DEV_COMMAND}}/# Add your dev command/g' CLAUDE.md 2>/dev/null || \
                sed -i -e 's/{{DEV_COMMAND}}/# Add your dev command/g' CLAUDE.md
                sed -i '' -e 's/{{TEST_COMMAND}}/# Add your test command/g' CLAUDE.md 2>/dev/null || \
                sed -i -e 's/{{TEST_COMMAND}}/# Add your test command/g' CLAUDE.md
                sed -i '' -e 's/{{BUILD_COMMAND}}/# Add your build command/g' CLAUDE.md 2>/dev/null || \
                sed -i -e 's/{{BUILD_COMMAND}}/# Add your build command/g' CLAUDE.md
                ;;
        esac

        # Replace structure placeholder
        sed -i '' -e 's/{{PROJECT_STRUCTURE}}/# TODO: Document project structure/g' CLAUDE.md 2>/dev/null || \
        sed -i -e 's/{{PROJECT_STRUCTURE}}/# TODO: Document project structure/g' CLAUDE.md

        echo -e "${GREEN}CLAUDE.md created${NC}"
    fi
else
    echo -e "${YELLOW}CLAUDE.md already exists (skipped)${NC}"
fi

# PRD template (only if doesn't exist)
if [ ! -f "docs/PRD.md" ]; then
    if [ -f "$ASSETS_DIR/PRD.md.template" ]; then
        DATE=$(date +%Y-%m-%d)
        sed -e "s/{{PROJECT_NAME}}/$PROJECT_NAME_SED/g" \
            -e "s/{{PROJECT_TYPE}}/$PROJECT_TYPE/g" \
            -e "s/{{DATE}}/$DATE/g" \
            "$ASSETS_DIR/PRD.md.template" > docs/PRD.md
        echo -e "${GREEN}docs/PRD.md template created${NC}"
        echo -e "${YELLOW}  Note: Run discovery interview to complete PRD${NC}"
    fi
else
    echo -e "${YELLOW}docs/PRD.md already exists (skipped)${NC}"
fi

# ============================================
# 4. Install pre-commit hook
# ============================================
echo ""
echo -e "${YELLOW}[4/6] Installing pre-commit hook...${NC}"

if [ -d ".git/hooks" ]; then
    if [ -f "scripts/hooks/pre-commit" ]; then
        cp scripts/hooks/pre-commit .git/hooks/pre-commit
        chmod +x .git/hooks/pre-commit
        echo -e "${GREEN}Pre-commit hook installed to .git/hooks/${NC}"
    fi
else
    echo -e "${YELLOW}No .git/hooks directory found (skipped)${NC}"
fi

# ============================================
# 5. Create install-hooks.sh helper
# ============================================
echo ""
echo -e "${YELLOW}[5/6] Creating helper scripts...${NC}"

cat > scripts/install-hooks.sh << 'EOF'
#!/bin/bash
# Install git hooks for this project
#
# Usage: bash scripts/install-hooks.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
HOOKS_DIR="$REPO_ROOT/.git/hooks"

echo "Installing git hooks..."

if [ -f "$SCRIPT_DIR/hooks/pre-commit" ]; then
    cp "$SCRIPT_DIR/hooks/pre-commit" "$HOOKS_DIR/pre-commit"
    chmod +x "$HOOKS_DIR/pre-commit"
    echo "Pre-commit hook installed"
fi

echo ""
echo "Hooks installed to: $HOOKS_DIR"
echo "To test: echo 'sk-ant-api03-test123456789012345' | git diff --cached"
EOF

chmod +x scripts/install-hooks.sh
echo -e "${GREEN}install-hooks.sh created${NC}"

# ============================================
# 6. Verification
# ============================================
echo ""
echo -e "${YELLOW}[6/6] Verifying installation...${NC}"

VERIFY_OK=true
[ ! -x ".git/hooks/pre-commit" ] && echo -e "${RED}  Missing: .git/hooks/pre-commit${NC}" && VERIFY_OK=false
[ ! -f "CLAUDE.md" ] && echo -e "${RED}  Missing: CLAUDE.md${NC}" && VERIFY_OK=false
[ ! -f ".gitignore" ] && echo -e "${RED}  Missing: .gitignore${NC}" && VERIFY_OK=false
[ ! -f "docs/PRD.md" ] && echo -e "${YELLOW}  Note: docs/PRD.md needs discovery interview${NC}"

if [ "$VERIFY_OK" = true ]; then
    echo -e "${GREEN}All core files verified${NC}"
fi

# ============================================
# Summary
# ============================================
echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}Repository initialized successfully!${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo "Created files:"
echo "  - docs/PRD.md                (Product Requirements - needs interview)"
echo "  - scripts/hooks/pre-commit   (Security scanning hook)"
echo "  - scripts/install-hooks.sh   (Hook installer)"
echo "  - .gitignore                 (Comprehensive patterns)"
echo "  - .env.example               (Environment template)"
echo "  - CLAUDE.md                  (Claude instructions)"
echo ""
echo "Pre-commit hook will block:"
echo "  - API keys (Anthropic, OpenAI, AWS, GitHub)"
echo "  - PII (German IBAN, phone numbers, emails)"
echo "  - Sensitive files (.env, private keys)"
echo ""
echo "Next steps:"
echo "  1. Complete discovery interview to fill docs/PRD.md"
echo "  2. (Optional) Review PRD with ChatPRD MCP"
echo "  3. Review and customize CLAUDE.md"
echo "  4. Start developing!"
echo ""
