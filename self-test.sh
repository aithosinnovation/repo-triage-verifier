#!/usr/bin/env bash
# Self-test for verify-triage.sh: both bundled examples must pass, and a
# negative control (all facts correct except a license path that does not
# exist in the upstream tree) must be rejected. Needs an authenticated `gh`.
set -euo pipefail
cd "$(dirname "$0")"

bash verify-triage.sh examples/octocat__Hello-World.md >/dev/null   # null-label case
bash verify-triage.sh examples/github__gitignore.md >/dev/null      # real-license case

# Negative control: same card, one fabricated license path. The count still
# matches, so only the path-level check can catch it.
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
sed 's/- LICENSE: /- NOT-A-LICENSE: /' examples/github__gitignore.md > "$tmp/github__gitignore.md"
if bash verify-triage.sh "$tmp/github__gitignore.md" >/dev/null; then
  echo "FAIL: fabricated license path was accepted" >&2
  exit 1
fi

echo "self-test: PASS (2 positive examples, 1 negative control rejected)"
