#!/usr/bin/env bash
# install.sh — Install all skills from this repo
#
# Usage:
#   ./install.sh           # Install to current project (.claude/skills/)
#   ./install.sh --global  # Install to global (~/.claude/skills/)

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_SRC="$SCRIPT_DIR/skills"

if [[ "$1" == "--global" ]]; then
  DEST="$HOME/.claude/skills"
  echo "Installing skills globally to $DEST"
else
  DEST="$(pwd)/.claude/skills"
  echo "Installing skills to project: $DEST"
fi

mkdir -p "$DEST"

for skill_dir in "$SKILLS_SRC"/*/; do
  skill_name="$(basename "$skill_dir")"
  target="$DEST/$skill_name"
  mkdir -p "$target"
  cp "$skill_dir/SKILL.md" "$target/SKILL.md"
  echo "  ✓ $skill_name"
done

echo ""
echo "Done. Skills installed:"
ls "$DEST"
