#!/bin/bash
# Install uSpec skills to Claude Code's skills directory

SKILLS_DIR="$HOME/.claude/skills"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

SKILLS=(
  uspec-api
  uspec-anatomy
  uspec-color
  uspec-structure
  uspec-screen-reader
  uspec-motion
  uspec-changelog-create
  uspec-changelog-update
  uspec-changelog-convert
  uspec-property
)

for skill in "${SKILLS[@]}"; do
  src="$SCRIPT_DIR/$skill"
  dest="$SKILLS_DIR/$skill"

  if [ -d "$dest" ]; then
    echo "Updating: $skill"
    rm -rf "$dest"
  else
    echo "Installing: $skill"
  fi

  cp -r "$src" "$dest"
done

echo ""
echo "Done! Installed ${#SKILLS[@]} uSpec skills to $SKILLS_DIR"
echo ""
echo "Available skills:"
for skill in "${SKILLS[@]}"; do
  echo "  - $skill"
done
