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
echo "== 2/4 Checking YAML syntax =="
for f in _config.yml _data/*.yml; do
  [ -f "$f" ] || continue
  if ruby -ryaml -e 'begin; YAML.load_file(ARGV[0]); rescue Psych::SyntaxError => e; warn e.message; exit 1; end' "$f" 2>/tmp/yaml_err.$$; then
    echo "ok    $f"
  else
    echo "FAIL  $f"; cat /tmp/yaml_err.$$; rm -f /tmp/yaml_err.$$
    echo "Aborting: fix the YAML error above, then re-run."; exit 1
  fi
done
rm -f /tmp/yaml_err.$$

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
