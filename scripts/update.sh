#!/bin/bash
set -e

KIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GLOBAL_GEMINI_SKILLS="$HOME/.gemini/skills"

# Explicit allowlist for cherry-picked skills from antigravity-awesome-skills.
# Leave empty or list only skill folder names you intentionally want per-project.
AWESOME_ALLOWLIST=()

echo "=== Updating antigravity-kit ==="
rm -rf /tmp/antigravity-kit-update
git clone --depth=1 https://github.com/vudovn/antigravity-kit.git /tmp/antigravity-kit-update
cp -r /tmp/antigravity-kit-update/.agent/agents "$KIT_DIR/.agent/"
cp -r /tmp/antigravity-kit-update/.agent/workflows "$KIT_DIR/.agent/"

# Copy only valid skill directories (containing SKILL.md) to prevent loose file clutter
mkdir -p "$KIT_DIR/.agent/skills"
for skill_path in /tmp/antigravity-kit-update/.agent/skills/*/; do
  [ -d "$skill_path" ] || continue
  [ -f "$skill_path/SKILL.md" ] || continue
  skill=$(basename "$skill_path")
  rm -rf "$KIT_DIR/.agent/skills/$skill"
  cp -r "$skill_path" "$KIT_DIR/.agent/skills/"
done
rm -rf /tmp/antigravity-kit-update
echo "Agents, workflows, and base skills updated."

echo ""
echo "=== Updating cherry-picked awesome-skills ==="
if [ ${#AWESOME_ALLOWLIST[@]} -gt 0 ]; then
  rm -rf /tmp/awesome-skills-update
  git clone --depth=1 https://github.com/sickn33/antigravity-awesome-skills.git /tmp/awesome-skills-update
  for skill in "${AWESOME_ALLOWLIST[@]}"; do
    skill_path="/tmp/awesome-skills-update/skills/$skill"
    if [ -d "$skill_path" ] && [ -f "$skill_path/SKILL.md" ]; then
      echo "→ Updating $skill..."
      rm -rf "$KIT_DIR/.agent/skills/$skill"
      cp -r "$skill_path" "$KIT_DIR/.agent/skills/"
    else
      echo "⚠️  Skipped missing/invalid skill: $skill"
    fi
  done
  rm -rf /tmp/awesome-skills-update
  echo "Allowlisted awesome skills updated."
else
  echo "AWESOME_ALLOWLIST is empty; skipping antigravity-awesome-skills."
fi

echo ""
echo "=== Updating agent-skills (Addy Osmani) -> global ~/.gemini/skills ==="
rm -rf /tmp/agent-skills-update
git clone --depth=1 https://github.com/addyosmani/agent-skills.git /tmp/agent-skills-update
mkdir -p "$GLOBAL_GEMINI_SKILLS"
for skill_path in /tmp/agent-skills-update/skills/*/; do
  [ -d "$skill_path" ] || continue
  [ -f "$skill_path/SKILL.md" ] || continue
  skill=$(basename "$skill_path")
  rm -rf "$GLOBAL_GEMINI_SKILLS/$skill"
  cp -r "$skill_path" "$GLOBAL_GEMINI_SKILLS/"
done
rm -rf /tmp/agent-skills-update
echo "Global Addy Osmani agent-skills updated in $GLOBAL_GEMINI_SKILLS."

echo ""
echo "=== Done ==="
