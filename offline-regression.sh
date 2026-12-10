#!/usr/bin/env bash
# Deterministic, fully offline regression tests for verify-triage.sh.
# Runs the real script (RTV_SCRIPT, default next to this file) against a
# fixture `gh` that serves canned GitHub API responses. No network access.
#
# Covers the re-review blockers on PR #2:
#   1. large valid path lists must not be falsely rejected under pipefail
#      (the old printf | grep -q pipeline hit SIGPIPE/141 when the first
#      requested path matched early in a >64KB list);
#   2. a license path beginning with '-' must be treated as data, not as a
#      grep option.
#   3. offline negative: a fabricated path with a matching count must be
#      rejected.
set -euo pipefail
cd "$(dirname "$0")"

RTV_SCRIPT="${RTV_SCRIPT:-./verify-triage.sh}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# --- fixture gh: deterministic canned responses, keyed by repository ---
mkdir -p "$tmp/bin"
cat > "$tmp/bin/gh" <<'GH'
#!/usr/bin/env bash
# Fixture gh for offline regression tests of verify-triage.sh.
set -euo pipefail
url=""
for a in "$@"; do
  case "$a" in repos/*) url="$a"; break ;; esac
done
case "$url" in
  repos/fixture/large-tree/git/trees/*)
    # First line matches the first card path (early match); >64KB total.
    printf '%s\n' '-leading/LICENSE'
    seq 0 9999 | sed 's/^/pkg-/; s/$/\/LICENSE/'
    ;;
  repos/fixture/hyphen-tree/git/trees/*)
    printf '%s\n' '-leading/LICENSE'
    printf '%s\n' 'LICENSE'
    ;;
  repos/*/commits/*) exit 0 ;;
  repos/*/security-advisories*) exit 0 ;;
  repos/*) echo "MIT" ;;
  *) echo "fixture gh: unexpected url: $url" >&2; exit 2 ;;
esac
GH
chmod +x "$tmp/bin/gh"

# --- scenario 1: large valid list (10,001 paths, first card path matches
# the first tree line, 169KB tree listing) must pass offline ---
{
  echo "# fixture/large-tree triage"
  echo "- Commit: 0000000000000000000000000000000000000000 (2026-12-10)  Source: https://github.com/fixture/large-tree"
  echo "- GitHub license label: MIT"
  echo "  - -leading/LICENSE: MIT"
  seq 0 9999 | sed 's/^/  - pkg-/; s/$/\/LICENSE: MIT/'
  echo "- Security: fixture; published advisories count: 0"
} > "$tmp/fixture__large-tree.md"
PATH="$tmp/bin:$PATH" bash "$RTV_SCRIPT" "$tmp/fixture__large-tree.md" >/dev/null

# --- scenario 2: literal leading-hyphen path must be treated as data ---
{
  echo "# fixture/hyphen-tree triage"
  echo "- Commit: 0000000000000000000000000000000000000000 (2026-12-10)  Source: https://github.com/fixture/hyphen-tree"
  echo "- GitHub license label: MIT"
  echo "  - -leading/LICENSE: MIT"
  echo "  - LICENSE: MIT"
  echo "- Security: fixture; published advisories count: 0"
} > "$tmp/fixture__hyphen-tree.md"
PATH="$tmp/bin:$PATH" bash "$RTV_SCRIPT" "$tmp/fixture__hyphen-tree.md" >/dev/null

# --- scenario 3 (negative): fabricated path with a matching count must
# be rejected, offline ---
sed 's/- LICENSE: MIT/- NOT-IN-TREE: MIT/' "$tmp/fixture__hyphen-tree.md" > "$tmp/fixture__neg.md"
if PATH="$tmp/bin:$PATH" bash "$RTV_SCRIPT" "$tmp/fixture__neg.md" >/dev/null; then
  echo "FAIL: fabricated license path was accepted (offline negative control)" >&2
  exit 1
fi

echo "offline-regression: PASS (large-list 10001 paths; leading-hyphen; offline rejection)"
