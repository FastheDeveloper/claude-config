#!/bin/bash
# Haliso Claude Config Installer — Mac / Linux
set -e

CLAUDE_DIR="$HOME/.claude"
SKILLS_SRC="$(cd "$(dirname "$0")/skills" && pwd)"
SKILLS_DEST="$CLAUDE_DIR/skills"

echo "Installing Claude skills to $SKILLS_DEST ..."

mkdir -p "$SKILLS_DEST"

for skill_dir in "$SKILLS_SRC"/*/; do
  skill_name=$(basename "$skill_dir")
  dest="$SKILLS_DEST/$skill_name"
  if [ -d "$dest" ]; then
    echo "  ↻  Updating: $skill_name"
    rm -rf "$dest"
  else
    echo "  +  Installing: $skill_name"
  fi
  cp -r "$skill_dir" "$dest"
done

# Bootstrap settings.json if it doesn't exist yet
SETTINGS="$CLAUDE_DIR/settings.json"
TEMPLATE="$(dirname "$0")/settings.template.json"
if [ ! -f "$SETTINGS" ] && [ -f "$TEMPLATE" ]; then
  echo "  +  Creating settings.json from template"
  cp "$TEMPLATE" "$SETTINGS"
fi

echo ""
echo "Done! $(ls "$SKILLS_DEST" | wc -l | tr -d ' ') skills installed."
echo "Restart Claude Code to pick up the changes."
