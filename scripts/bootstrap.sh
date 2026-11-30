#!/bin/bash
set -e

KIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT_DIR="${1:-}"

echo "=== AI Toolkit Bootstrap ==="
echo "Kit dir: $KIT_DIR"
echo ""

# Build global GEMINI.md
echo "→ Building ~/.gemini/GEMINI.md..."
mkdir -p "$HOME/.gemini"
cat "$KIT_DIR/_shared.md" "$KIT_DIR/_personal.md" "$KIT_DIR/_gemini_specific.md" > "$HOME/.gemini/GEMINI.md"

# Build global AGENTS.md for agy cli
echo "→ Building ~/.gemini/config/AGENTS.md..."
mkdir -p "$HOME/.gemini/config"
cat "$KIT_DIR/_shared.md" "$KIT_DIR/_personal.md" "$KIT_DIR/_gemini_specific.md" > "$HOME/.gemini/config/AGENTS.md"

# Build global CLAUDE.md
echo "→ Building ~/.claude/CLAUDE.md..."
mkdir -p "$HOME/.claude"
cat "$KIT_DIR/_shared.md" "$KIT_DIR/_personal.md" "$KIT_DIR/_claude_specific.md" > "$HOME/.claude/CLAUDE.md"

# Build global CODEX.md
echo "→ Building ~/.codex/AGENTS.md..."
mkdir -p "$HOME/.codex"
cat "$KIT_DIR/_shared.md" "$KIT_DIR/_personal.md" "$KIT_DIR/_codex_specific.md" > "$HOME/.codex/AGENTS.md"

# Project-level setup (only if path provided)
if [ -n "$PROJECT_DIR" ]; then
  # Resolve to absolute path
  PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd)"
  echo ""
  echo "→ Setting up project at: $PROJECT_DIR"

  # Check if private/office project
  IS_PRIVATE_PROJECT=false
  for arg in "$@"; do
    if [ "$arg" = "--private" ] || [ "$arg" = "--office" ] || [ "$arg" = "--local-only" ]; then
      IS_PRIVATE_PROJECT=true
    fi
  done

  # If not flagged, prompt the user interactively (if stdin is a tty)
  if [ "$IS_PRIVATE_PROJECT" = false ] && [ -t 0 ]; then
    echo -n "Apakah proyek ini proyek KANTOR / PRIVAT? (Semua berkas AI akan disembunyikan secara lokal) [y/N]: "
    read -r response
    if [[ "$response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
      IS_PRIVATE_PROJECT=true
    fi
  fi

  cp -r "$KIT_DIR/.agent" "$PROJECT_DIR/.agent"

  if [ ! -f "$PROJECT_DIR/GEMINI.md" ]; then
    cp "$KIT_DIR/templates/GEMINI.project.md" "$PROJECT_DIR/GEMINI.md"
    echo "→ Created $PROJECT_DIR/GEMINI.md"
  else
    echo "→ GEMINI.md exists, skipping"
  fi

  if [ ! -f "$PROJECT_DIR/CLAUDE.md" ]; then
    cp "$KIT_DIR/templates/CLAUDE.project.md" "$PROJECT_DIR/CLAUDE.md"
    echo "→ Created $PROJECT_DIR/CLAUDE.md"
  else
    echo "→ CLAUDE.md exists, skipping"
  fi

  # Setup agy cli project rules Workspace Customizations Root
  mkdir -p "$PROJECT_DIR/.agents"
  if [ ! -f "$PROJECT_DIR/.agents/AGENTS.md" ]; then
    ln -sf ../GEMINI.md "$PROJECT_DIR/.agents/AGENTS.md"
    echo "→ Created .agents/AGENTS.md symlink pointing to GEMINI.md"
  fi

  # Setup other AI client rules symlinks (Cursor, Cline, Aider, Copilot)
  if [ ! -f "$PROJECT_DIR/.cursorrules" ]; then
    ln -sf GEMINI.md "$PROJECT_DIR/.cursorrules"
    echo "→ Created .cursorrules symlink pointing to GEMINI.md"
  fi
  if [ ! -f "$PROJECT_DIR/.clinerules" ]; then
    ln -sf GEMINI.md "$PROJECT_DIR/.clinerules"
    echo "→ Created .clinerules symlink pointing to GEMINI.md"
  fi
  if [ ! -f "$PROJECT_DIR/CONVENTIONS.md" ]; then
    ln -sf GEMINI.md "$PROJECT_DIR/CONVENTIONS.md"
    echo "→ Created CONVENTIONS.md symlink pointing to GEMINI.md"
  fi
  mkdir -p "$PROJECT_DIR/.github"
  if [ ! -f "$PROJECT_DIR/.github/copilot-instructions.md" ]; then
    ln -sf ../GEMINI.md "$PROJECT_DIR/.github/copilot-instructions.md"
    echo "→ Created .github/copilot-instructions.md symlink pointing to GEMINI.md"
  fi

  # Setup Soul Learning Loop (.docs/)
  echo "→ Setting up claude-soul learning logs (.docs/)..."
  mkdir -p "$PROJECT_DIR/.docs/principles"
  mkdir -p "$PROJECT_DIR/.docs/common-issues"
  mkdir -p "$PROJECT_DIR/.docs/recent-updates"

  cp "$KIT_DIR/templates/soul/how-to-learn.md" "$PROJECT_DIR/.docs/principles/how-to-learn.md"
  cp "$KIT_DIR/templates/soul/explore-before-acting.md" "$PROJECT_DIR/.docs/principles/explore-before-acting.md"
  cp "$KIT_DIR/templates/soul/catalog-lookup-first.md" "$PROJECT_DIR/.docs/principles/catalog-lookup-first.md"
  cp "$KIT_DIR/templates/soul/learnings-before-commit.md" "$PROJECT_DIR/.docs/principles/learnings-before-commit.md"
  cp "$KIT_DIR/templates/soul/lessons-to-catalog.md" "$PROJECT_DIR/.docs/principles/lessons-to-catalog.md"
  cp "$KIT_DIR/templates/soul/frontend-reference-before-reinvention.md" "$PROJECT_DIR/.docs/principles/frontend-reference-before-reinvention.md"
  
  cp "$KIT_DIR/templates/soul/principles-README.md" "$PROJECT_DIR/.docs/principles/README.md"
  cp "$KIT_DIR/templates/soul/common-issues-README.md" "$PROJECT_DIR/.docs/common-issues/README.md"
  cp "$KIT_DIR/templates/soul/recent-updates-README.md" "$PROJECT_DIR/.docs/recent-updates/README.md"

  # Setup Git Hook and Excludes
  if [ -d "$PROJECT_DIR/.git" ]; then
    if [ "$IS_PRIVATE_PROJECT" = true ]; then
      echo "🔒 Mode Lokal/Privat Aktif: Mendaftarkan berkas AI ke .git/info/exclude..."
      EXCLUDE_FILE="$PROJECT_DIR/.git/info/exclude"
      mkdir -p "$(dirname "$EXCLUDE_FILE")"
      for pattern in ".agent/" ".agents/" ".docs/" "GEMINI.md" "CLAUDE.md" ".cursorrules" ".clinerules" "CONVENTIONS.md" ".github/copilot-instructions.md"; do
        if ! grep -qxF "$pattern" "$EXCLUDE_FILE" 2>/dev/null; then
          echo "$pattern" >> "$EXCLUDE_FILE"
        fi
      done
      echo "→ Berkas AI berhasil disembunyikan dari Git commit."
      echo "→ Melewati instalasi git pre-commit hook (agar tidak memblokir commit lokal)."
    else
      echo "🌍 Mode Publik/Tim Aktif: Memasang git pre-commit hook..."
      cp "$KIT_DIR/templates/soul/pre-commit" "$PROJECT_DIR/.git/hooks/pre-commit"
      chmod +x "$PROJECT_DIR/.git/hooks/pre-commit"
    fi
  else
    echo "⚠️  Bukan repositori Git, melewati konfigurasi hook/excludes."
  fi

  echo "→ Edit the Project Context section in GEMINI.md / CLAUDE.md before starting"
fi

echo ""
echo "=== Done ==="
