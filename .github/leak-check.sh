#!/usr/bin/env bash
# leak-check.sh — maintainer tooling for this repository (not part of the skillset).
#
# Flags text that ties a file to one private project: local paths, dates,
# issue/PR numbers, decision IDs, e-mail addresses, IP addresses, ruling codes,
# and, with --terms, any word from a private term list kept OUTSIDE the repo.
#
# Usage:  leak-check.sh [--terms FILE] [PATH...]      (default PATH: .)
# Exit:   0 no hits · 1 hits (printed as file:line: rule) · 2 term list unreadable or empty
# A line containing "leak-ok" is skipped (deliberate examples).
# CHANGELOG.md is exempt from the date rule.
set -u

terms=""
if [ "${1:-}" = "--terms" ]; then
  terms="${2:-}"
  shift 2 || { echo "leak-check: --terms needs a file" >&2; exit 2; }
  if [ ! -r "$terms" ] || ! grep -q '[^[:space:]]' "$terms"; then
    echo "leak-check: term list '$terms' is missing, unreadable or empty" >&2
    exit 2
  fi
fi
[ "$#" -eq 0 ] && set -- .

rules=(
  'home path|(/home/|/Users/|~/Projekte)'  # leak-ok
  'date|\b20[0-9]{2}-[01][0-9]-[0-3][0-9]\b'  # leak-ok
  'issue or PR number|#[0-9]{2,}'  # leak-ok
  'decision ID|\bADR-[0-9]+'  # leak-ok
  'e-mail address|[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'  # leak-ok
  'IP address|\b([0-9]{1,3}\.){3}[0-9]{1,3}\b'  # leak-ok
  'ruling code|\b[A-Z]{1,3}-[0-9]+\b'  # leak-ok
)

# Files to scan: explicit files as given; directories without VCS/scratch/fixtures.
files=()
for p in "$@"; do
  if [ -f "$p" ]; then
    files+=("$p")
  else
    while IFS= read -r -d '' f; do files+=("$f"); done < <(
      # The LICENSE (root and plugin copy) names the copyright holder by law: not scanned.
      find "$p" \( -name .git -o -name .superpowers -o -name leak-check-fixtures -o -path "${p%/}/LICENSE" -o -path "${p%/}/plugin/LICENSE" \) -prune \
        -o -type f -print0)
  fi
done

hits=$(mktemp)
trap 'rm -f "$hits"' EXIT

# Print "file:line: rule" for each line number on stdin. File names are data,
# never part of a program; control characters in them are shown as "?".
emit() {
  local shown=${1//[$'\n\r\t']/?} n
  while IFS= read -r n; do printf '%s:%s: %s\n' "$shown" "$n" "$2"; done
}

for f in "${files[@]}"; do
  grep -Iq . "$f" 2>/dev/null || continue            # skip binary and empty files
  for r in "${rules[@]}"; do
    name=${r%%|*}; re=${r#*|}
    [ "$name" = date ] && [ "$(basename "$f")" = CHANGELOG.md ] && continue
    # The repository's own address has to name its owner: blank it before matching
    # (here and for the private terms below).
    sed -E 's#tobias-rosenbaum/Meisterbrief##gI' -- "$f" | {  # leak-ok
      if [ "$name" = "IP address" ]; then
        # The loopback address names no one's machine: blank it too.
        sed -E 's/\b127\.0\.0\.1\b//g' | grep -nE "$re"
      else
        grep -nE "$re"
      fi
    } | grep -v 'leak-ok' | cut -d: -f1 | emit "$f" "$name" >> "$hits"
  done
  if [ -n "$terms" ]; then
    # Matched words are never printed: the log must not reveal the list.
    sed -E 's#tobias-rosenbaum/Meisterbrief##gI' -- "$f" \
      | grep -niF -f <(grep '[^[:space:]]' "$terms") | grep -v 'leak-ok' | cut -d: -f1 \
      | emit "$f" "private term" >> "$hits"
  fi
done

if [ -s "$hits" ]; then
  sort -t: -k1,1 -k2,2n "$hits"
  echo "$(cut -d: -f1,2 "$hits" | sort -u | wc -l) flagged lines"
  exit 1
fi
echo "0 hits"
