#!/usr/bin/env bash
# Lint a project's Claude context files.
# Usage: check-context.sh [project-dir]     (exit 1 if any check fails)
set -uo pipefail

DIR="${1:-.}"
MAX_LINES=100
WARN_LINES=80
errors=0

fail() { echo "FAIL  $*"; errors=$((errors + 1)); }
warn() { echo "warn  $*"; }
ok()   { echo "ok    $*"; }

CLAUDE="$DIR/CLAUDE.md"
if [ ! -f "$CLAUDE" ]; then
  fail "CLAUDE.md not found in $DIR"
  exit 1
fi

# 1. Length
lines=$(wc -l < "$CLAUDE" | tr -d ' ')
if [ "$lines" -gt "$MAX_LINES" ]; then
  fail "CLAUDE.md is $lines lines (max $MAX_LINES). Prune or move detail into docs/ or .claude/rules/"
elif [ "$lines" -gt "$WARN_LINES" ]; then
  warn "CLAUDE.md is $lines lines (limit $MAX_LINES)"
else
  ok "CLAUDE.md length ($lines lines)"
fi

# 2. Required headings
for h in "## Commands" "## Gotchas" "## Don't"; do
  if grep -qxF "$h" "$CLAUDE"; then ok "heading: $h"; else fail "missing heading: $h"; fi
done

# 3. Unfilled template placeholders
if grep -n '{{' "$CLAUDE" >/dev/null; then
  fail "unfilled placeholders in CLAUDE.md: $(grep -n '{{' "$CLAUDE" | head -3 | tr '\n' ' ')"
else
  ok "no unfilled placeholders"
fi

# 4. @imports point to real files
bad=0
while IFS= read -r ref; do
  [ -z "$ref" ] && continue
  if [ ! -e "$DIR/$ref" ]; then fail "broken import: @$ref"; bad=1; fi
done < <(grep -oE '(^|[[:space:]])@[A-Za-z0-9_./-]+\.[A-Za-z0-9]+' "$CLAUDE" | sed -E 's/^[[:space:]]*@//')
[ "$bad" -eq 0 ] && ok "@imports resolve"

# 5. Leftover TODOs (nudge, not failure)
todos=$(grep -c 'TODO' "$CLAUDE" || true)
[ "$todos" -gt 0 ] && warn "$todos TODO line(s) left in CLAUDE.md"

# 6. decisions.md entry format
DEC="$DIR/docs/decisions.md"
if [ -f "$DEC" ]; then
  out=$(awk '
    function flush() {
      if (!have) return
      if (!c) printf "FAIL  decisions.md: \"%s\" missing \"- Context:\"\n", head
      if (!d) printf "FAIL  decisions.md: \"%s\" missing \"- Decision:\"\n", head
      if (!r) printf "FAIL  decisions.md: \"%s\" missing \"- Rejected:\"\n", head
      if (!v) printf "FAIL  decisions.md: \"%s\" missing \"- Revisit if:\"\n", head
    }
    inc { if (index($0, "-->")) inc = 0; next }
    /<!--/ { if (!index($0, "-->")) inc = 1; next }
    /^## / {
      flush(); have = 1; head = $0; c = d = r = v = 0; n++
      if ($0 !~ /^## [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9] (—|–|-) ./)
        printf "FAIL  decisions.md: heading must be \"## YYYY-MM-DD — Title\": %s\n", $0
      next
    }
    /^- Context:/    { c = 1 }
    /^- Decision:/   { d = 1 }
    /^- Rejected:/   { r = 1 }
    /^- Revisit if:/ { v = 1 }
    END { flush(); printf "COUNT %d\n", n + 0 }
  ' "$DEC")
  count=$(echo "$out" | sed -n 's/^COUNT //p')
  problems=$(echo "$out" | grep -v '^COUNT' || true)
  if [ -n "$problems" ]; then
    echo "$problems"
    errors=$((errors + $(echo "$problems" | wc -l)))
  else
    ok "decisions.md format ($count entries)"
  fi
else
  warn "docs/decisions.md not found"
fi

echo
if [ "$errors" -gt 0 ]; then echo "$errors problem(s) found"; exit 1; fi
echo "All checks passed"
