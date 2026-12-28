#!/usr/bin/env bash
# Comprobaciones del sitio antes de publicarlo. Las corre el sello local.
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0
while IFS= read -r f; do
  dir=$(dirname "$f")
  while IFS= read -r l; do
    case "$l" in ''|http*|mailto*|data:*) continue ;; /*) t=".$l" ;; *) t="$dir/$l" ;; esac
    if [ ! -e "$t" ]; then echo "$f: enlace roto: $l"; fail=1; fi
  done < <(grep -oE '(href|src)="[^"#:?]+"' "$f" | sed -E 's/^[a-z]+="//; s/"$//')
  if grep -nE '\[(fecha|date)\]|pendiente de aprobación|pending approval' "$f"; then echo "$f: texto sin terminar"; fail=1; fi
done < <(git ls-files '*.html' | grep -v '^src/')
if [ -f scripts/build.py ]; then
  python3 scripts/build.py
  git diff --exit-code --stat -- '*.html' || { echo "corre scripts/build.py y guarda el resultado"; fail=1; }
fi
exit "$fail"
