#!/usr/bin/env bash
# Install personal defaults to ~/.claude/CLAUDE.md (once per machine).
# Usage: install.sh [--force]    (--force backs up an existing file to CLAUDE.md.bak)
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/CLAUDE.md"
DEST="${CLAUDE_HOME:-$HOME/.claude}/CLAUDE.md"

mkdir -p "$(dirname "$DEST")"

if [ -e "$DEST" ]; then
  if [ "${1:-}" != "--force" ]; then
    echo "$DEST already exists. Compare with: diff \"$DEST\" \"$SRC\""
    echo "Re-run with --force to replace it (a .bak copy is kept)."
    exit 1
  fi
  cp "$DEST" "$DEST.bak"
  echo "Backed up existing file to $DEST.bak"
fi

cp "$SRC" "$DEST"
echo "Installed $DEST"
