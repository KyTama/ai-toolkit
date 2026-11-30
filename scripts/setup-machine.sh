#!/bin/bash
set -e

KIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
AGENTS_SKILLS="$HOME/.agents/skills"
CLAUDE_SKILLS="$HOME/.claude/skills"
GEMINI_SKILLS="$HOME/.gemini/skills"
GEMINI_HOOKS="$HOME/.gemini/hooks"

echo "=== AI Toolkit New Machine Setup ==="
echo "Kit dir: $KIT_DIR"
echo ""

# 1. Build global GEMINI.md / AGENTS.md / CLAUDE.md / CODEX.md
if [ -f "$KIT_DIR/_personal.md" ]; then
  echo "→ Building global instruction files..."
  "$KIT_DIR/scripts/rebuild-global.sh"
else
  echo "⚠️  _personal.md not found. Copy _personal.md.example -> _personal.md and run ./scripts/rebuild-global.sh"
fi

# 2. Install global Addy Osmani skills into ~/.gemini/skills (for Antigravity)
echo ""
echo "→ Installing Addy Osmani agent-skills into $GEMINI_SKILLS..."
mkdir -p "$GEMINI_SKILLS"
rm -rf /tmp/agent-skills-setup
git clone --depth=1 https://github.com/addyosmani/agent-skills.git /tmp/agent-skills-setup
for skill_path in /tmp/agent-skills-setup/skills/*/; do
  [ -d "$skill_path" ] || continue
  [ -f "$skill_path/SKILL.md" ] || continue
  skill=$(basename "$skill_path")
  rm -rf "$GEMINI_SKILLS/$skill"
  cp -r "$skill_path" "$GEMINI_SKILLS/"
done
rm -rf /tmp/agent-skills-setup

# 3. Install shared global skills into ~/.agents/skills via npx skills (if npx available)
echo ""
echo "→ Installing shared global skills (~/.agents/skills)..."
mkdir -p "$AGENTS_SKILLS"
if command -v npx >/dev/null 2>&1; then
  npx --yes skills add -g pbakaus/impeccable --yes 2>/dev/null || echo "⚠️  Skipped pbakaus/impeccable (install manually via npx skills add)"
  npx --yes skills add -g vercel-labs/skills --skill find-skills --yes 2>/dev/null || echo "⚠️  Skipped vercel-labs/skills"
  npx --yes skills add -g emilkowalski/skills --yes 2>/dev/null || echo "⚠️  Skipped emilkowalski/skills"
  npx --yes skills add -g cloudflare/security-audit-skill --yes 2>/dev/null || echo "⚠️  Skipped cloudflare/security-audit-skill"
else
  echo "⚠️  npx not found; install Node/fnm and re-run to install ~/.agents/skills packages."
fi

# 4. Link portable custom skills from ai-toolkit
echo ""
echo "→ Linking custom skills (ui-polish, flow, graphify)..."
mkdir -p "$CLAUDE_SKILLS"
ln -sfn "$KIT_DIR/.agent/skills/ui-polish" "$AGENTS_SKILLS/ui-polish"
ln -sfn "$KIT_DIR/custom-skills/flow" "$AGENTS_SKILLS/flow"
ln -sfn "$KIT_DIR/custom-skills/graphify" "$CLAUDE_SKILLS/graphify"

# Symlink all shared ~/.agents/skills/* into ~/.claude/skills/
for skill_dir in "$AGENTS_SKILLS"/*; do
  [ -d "$skill_dir" ] || [ -L "$skill_dir" ] || continue
  skill=$(basename "$skill_dir")
  ln -sfn "$skill_dir" "$CLAUDE_SKILLS/$skill"
done

# 5. Restore custom statusline hook
echo ""
echo "→ Restoring custom-statusline.js into $GEMINI_HOOKS..."
mkdir -p "$GEMINI_HOOKS"
cp "$KIT_DIR/hooks/custom-statusline.js" "$GEMINI_HOOKS/custom-statusline.js"

# 6. Summary for manual plugin / credential steps
echo ""
echo "=== Setup Complete ==="
echo "Remaining manual steps on a fresh machine:"
echo "  1. Antigravity plugins: install plugins listed in manifests/agy-plugins.json"
echo "  2. Claude Code plugins: add marketplaces & enable plugins from manifests/claude-plugins.json"
echo "  3. MCP secrets (Figma API key, etc.): configure locally, never commit to git"
echo "  4. Office/private skills: restore separately from your private/work backup"
