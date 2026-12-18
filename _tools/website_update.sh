#!/usr/bin/env bash
# One-step site update: apply nav settings, check YAML, git add/commit/push.
# Usage (from anywhere):
#   _tools/website_update.sh -m "Your commit message"
#   _tools/website_update.sh "Your commit message"
#   M="Your commit message" _tools/website_update.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

# --- commit message (input variable M) ---
M="${M:-}"
while [ $# -gt 0 ]; do
  case "$1" in
    -m|-M) M="${2:-}"; shift 2 ;;
    *)     M="$1"; shift ;;
  esac
done
M="${M:-Website update}"

echo "== 1/4 Applying nav order and visibility (_tools/nav.yml) =="
ruby _tools/apply_nav.rb

echo
echo "== 2/4 Checking YAML (syntax + duplicate keys) =="
FILES=(_config.yml)
for f in _data/*.yml; do [ -f "$f" ] && FILES+=("$f"); done
if ! ruby _tools/check_yaml.rb "${FILES[@]}"; then
  echo "Aborting: fix the YAML problem above, then re-run."; exit 1
fi

echo
echo "== 3/4 git add . && git commit =="
git add .
if git diff --cached --quiet; then
  echo "Nothing to commit. Working tree is clean."
  exit 0
fi
git commit -m "$M"

echo
echo "== 4/4 git push =="
git push
echo
echo "Done. Pushed: \"$M\""
