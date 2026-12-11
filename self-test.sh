#!/usr/bin/env bash
# Self-test for verify-triage.sh: both bundled examples must pass, and a
# negative control (all facts correct except a license path that does not
# exist in the upstream tree) must be rejected. Needs an authenticated `gh`.
set -euo pipefail
cd "$(dirname "$0")"

bash verify-triage.sh examples/octocat__Hello-World.md >/dev/null      # 0 license paths (null-label case)
bash verify-triage.sh examples/github__gitignore.md >/dev/null       # 1 license path (CC0-1.0)
bash verify-triage.sh examples/anthropics__skills.md >/dev/null     # 18 license paths (multi-path case)

# Negative control 1: one-path card with the license path fabricated. The count
# still matches, so only the path-membership check can catch it.
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
sed 's/- LICENSE: /- NOT-A-LICENSE: /' examples/github__gitignore.md > "$tmp/github__gitignore.md"
if bash verify-triage.sh "$tmp/github__gitignore.md" >/dev/null; then
  echo "FAIL: fabricated license path was accepted (1-path negative control)" >&2
  exit 1
fi

# Negative control 2: multi-path card (18 paths) with one path fabricated and
# the same path count — again only the path-membership check can catch it.
sed 's#- skills/academy-guide/LICENSE.txt:#- skills/academy-guide/NOT-A-LICENSE.txt:#' \
  examples/anthropics__skills.md > "$tmp/anthropics__skills.md"
if bash verify-triage.sh "$tmp/anthropics__skills.md" >/dev/null; then
  echo "FAIL: fabricated license path was accepted (18-path negative control)" >&2
  exit 1
fi

# Negative control 3: multi-path card with one real path replaced by a
# duplicate of another real path. Count still matches (18=18) and every listed
# path exists upstream; only duplicate rejection can catch the concealed entry.
sed 's#- skills/xlsx/LICENSE.txt: Apache-2.0#- skills/academy-guide/LICENSE.txt: Apache-2.0#' \
  examples/anthropics__skills.md > "$tmp/anthropics__skills.md"
if bash verify-triage.sh "$tmp/anthropics__skills.md" >/dev/null; then
  echo "FAIL: duplicate license path concealing a missing file was accepted (18-path duplicate control)" >&2
  exit 1
fi

echo "self-test: PASS (3 positive examples: 0/1/18 paths; 3 negative controls rejected)"
