#!/usr/bin/env bash
# component-check.sh — quick §11 probe for a candidate component.
#
# Usage:
#   scripts/component-check.sh <git-url-or-local-path>
#
# Prints: HEAD commit + date, commit recency, top-level layout, license files,
# SPDX summary if `reuse` is available, and the detected license text head.
#
# This is a convenience aid, NOT a substitute for real license review.
set -euo pipefail

src="${1:?usage: component-check.sh <git-url-or-local-path>}"
tmp=""
cleanup() { [ -n "$tmp" ] && rm -rf "$tmp"; }
trap cleanup EXIT

if [ -d "$src" ]; then
    repo="$src"
else
    tmp="$(mktemp -d)"
    echo "== shallow-cloning $src =="
    git clone --quiet --depth 50 "$src" "$tmp/repo"
    repo="$tmp/repo"
fi

echo "== repo: $(git -C "$repo" remote get-url origin 2>/dev/null || echo "$repo") =="
echo "== HEAD =="
git -C "$repo" log -1 --format='%h  %ad  %an  %s' --date=short
echo "== last 5 commits =="
git -C "$repo" log -5 --format='%ad  %h  %s' --date=short 2>/dev/null || true
echo "== top-level =="
ls -A "$repo" | head -30

echo "== license files =="
find "$repo" -maxdepth 2 -iregex '.*\(license\|copying\|notice\|unlicense\)[^/]*' -type f 2>/dev/null | sed "s#^$repo/##" | head -20

lic="$(find "$repo" -maxdepth 2 -iregex '.*\(license\|copying\)[^/]*' -type f 2>/dev/null | head -1)"
if [ -n "$lic" ]; then
    echo "== license head: ${lic#$repo/} =="
    head -12 "$lic"
fi

if command -v reuse >/dev/null 2>&1; then
    echo "== reuse lint =="
    ( cd "$repo" && reuse lint 2>&1 | tail -20 ) || true
fi

echo "== SPDX tags in source (first 10) =="
grep -rIl --include='*.c' --include='*.h' --include='*.cpp' --include='*.py' \
     -m1 'SPDX-License-Identifier' "$repo" 2>/dev/null | head -10 | while read -r f; do
    printf '%s: %s\n' "${f#$repo/}" "$(grep -m1 'SPDX-License-Identifier' "$f")"
done

echo "== done =="
