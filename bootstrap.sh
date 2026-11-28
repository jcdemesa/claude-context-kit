#!/usr/bin/env bash
# Copy the Claude context template into a project and fill in placeholders.
#
# Usage: bootstrap.sh [target-dir] [--stack python] [--name NAME]
#                     [--description TEXT] [--force] [--yes]
#
# Existing files are skipped unless --force is given.
set -euo pipefail

KIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION="$(tr -d '[:space:]' < "$KIT_DIR/VERSION")"

TARGET="."
STACK=""
NAME=""
DESC=""
FORCE=0
YES=0

usage() { sed -n '2,7p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; }

while [ $# -gt 0 ]; do
  case "$1" in
    --stack)       STACK="${2:?--stack needs a value}"; shift 2 ;;
    --name)        NAME="${2:?--name needs a value}"; shift 2 ;;
    --description) DESC="${2:?--description needs a value}"; shift 2 ;;
    --force)       FORCE=1; shift ;;
    --yes|-y)      YES=1; shift ;;
    -h|--help)     usage; exit 0 ;;
    -*)            echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
    *)             TARGET="$1"; shift ;;
  esac
done

mkdir -p "$TARGET"
TARGET="$(cd "$TARGET" && pwd)"

available_stacks() { (cd "$KIT_DIR/stacks" 2>/dev/null && ls -d */ 2>/dev/null | tr -d '/' | tr '\n' ' '); }

interactive=0
if [ -t 0 ] && [ "$YES" -eq 0 ]; then interactive=1; fi

ask() { # ask "prompt" "default" -> echoes answer
  local reply
  read -r -p "$1 [$2]: " reply || true
  echo "${reply:-$2}"
}

if [ -z "$NAME" ]; then
  NAME="$(basename "$TARGET")"
  [ "$interactive" -eq 1 ] && NAME="$(ask "Project name" "$NAME")"
fi
if [ -z "$DESC" ]; then
  DESC="TODO: one sentence on what this is and who it's for."
  [ "$interactive" -eq 1 ] && DESC="$(ask "One-line description" "$DESC")"
fi
if [ -z "$STACK" ] && [ "$interactive" -eq 1 ]; then
  STACK="$(ask "Stack ($(available_stacks)or none)" "none")"
fi
[ "$STACK" = "none" ] && STACK=""

if [ -n "$STACK" ] && [ ! -d "$KIT_DIR/stacks/$STACK" ]; then
  echo "Unknown stack '$STACK'. Available: $(available_stacks)" >&2
  exit 2
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# Stack snippets that fill the {{STACK_*}} blocks.
fill_block() { # fill_block <stack-file> <fallback-line> <out>
  if [ -n "$STACK" ] && [ -f "$KIT_DIR/stacks/$STACK/$1" ]; then
    cp "$KIT_DIR/stacks/$STACK/$1" "$3"
  else
    echo "$2" > "$3"
  fi
}
fill_block commands.md "- TODO: setup / run / test / lint commands" "$TMP/commands"
fill_block gotchas.md  "- TODO" "$TMP/gotchas"

render() { # render <src> <dest>; no escaping issues because values come via ENVIRON
  K_NAME="$NAME" K_DESC="$DESC" K_VER="$VERSION" K_CMDS="$TMP/commands" K_GOT="$TMP/gotchas" \
  awk '
    function rep(s, key, val,   i) {
      while ((i = index(s, key)) > 0) s = substr(s, 1, i - 1) val substr(s, i + length(key))
      return s
    }
    function dump(f,   l) { while ((getline l < f) > 0) print l; close(f) }
    $0 == "{{STACK_COMMANDS}}" { dump(ENVIRON["K_CMDS"]); next }
    $0 == "{{STACK_GOTCHAS}}"  { dump(ENVIRON["K_GOT"]);  next }
    {
      s = $0
      s = rep(s, "{{NAME}}", ENVIRON["K_NAME"])
      s = rep(s, "{{DESCRIPTION}}", ENVIRON["K_DESC"])
      s = rep(s, "{{KIT_VERSION}}", ENVIRON["K_VER"])
      print s
    }' "$1" > "$2"
}

created=0; skipped=0; overwritten=0

while IFS= read -r -d '' src; do
  rel="${src#"$KIT_DIR/template/"}"
  # A stack may supply its own settings.json instead of the generic one.
  if [ "$rel" = ".claude/settings.json" ] && [ -n "$STACK" ] && [ -f "$KIT_DIR/stacks/$STACK/settings.json" ]; then
    src="$KIT_DIR/stacks/$STACK/settings.json"
  fi
  dest="$TARGET/$rel"
  if [ -e "$dest" ] && [ "$FORCE" -eq 0 ]; then
    echo "  skip     $rel (exists)"
    skipped=$((skipped + 1))
    continue
  fi
  existed=0; [ -e "$dest" ] && existed=1
  mkdir -p "$(dirname "$dest")"
  render "$src" "$dest"
  if [ "$existed" -eq 1 ]; then
    echo "  overwrite $rel"; overwritten=$((overwritten + 1))
  else
    echo "  create   $rel"; created=$((created + 1))
  fi
done < <(find "$KIT_DIR/template" -type f -print0 | sort -z)

# Keep personal notes out of git.
gi="$TARGET/.gitignore"
if ! grep -qxF "CLAUDE.local.md" "$gi" 2>/dev/null; then
  echo "CLAUDE.local.md" >> "$gi"
  echo "  update   .gitignore (+CLAUDE.local.md)"
fi

echo
echo "Done: $created created, $skipped skipped, $overwritten overwritten (kit v$VERSION, stack: ${STACK:-none})"
echo "Next: fill the TODOs in CLAUDE.md, then run: $KIT_DIR/check-context.sh \"$TARGET\""
