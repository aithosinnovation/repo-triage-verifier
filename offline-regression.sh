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
    # First line matches the first card path (early match); 40,002 tree
    # paths, well beyond the 64KB pipe buffer that triggered the old bug.
    printf '%s\n' '-leading/LICENSE'
    seq 0 40000 | sed 's/^/pkg-/; s/$/\/LICENSE/'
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

# --- scenario 1: large valid list (40,002 paths including the leading-
# hyphen one; first card path matches the first tree line) must pass ---
{
  echo "# fixture/large-tree triage"
  echo "- Commit: 0000000000000000000000000000000000000000 (2026-12-10)  Source: https://github.com/fixture/large-tree"
  echo "- GitHub license label: MIT"
  echo "  - -leading/LICENSE: MIT"
  seq 0 40000 | sed 's/^/  - pkg-/; s/$/\/LICENSE: MIT/'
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

# --- scenario 3 (negative): a fabricated path with a matching count must
# be rejected against the same mock tree, with the exact diagnostic.
# The card keeps its fixture__hyphen-tree.md basename in its own temp
# subdirectory: a different name would derive a different repository and
# the tree request would fall through to the mock's generic response.
# NOT-IN-TREE/LICENSE is a parseable license filename, so the count still
# matches the two mock tree paths and only membership can reject it. ---
mkdir -p "$tmp/neg"
sed 's#- LICENSE: MIT#- NOT-IN-TREE/LICENSE: MIT#' \
  "$tmp/fixture__hyphen-tree.md" > "$tmp/neg/fixture__hyphen-tree.md"

# One verifier invocation: capture stdout AND status, and require exit
# exactly 1 (the verifier's rejection exit). Accepting any nonzero exit
# would let an unrelated failure pass as the expected rejection.
assert_targeted_rejection() {
  local card="$1" ghbin="$2" out rc=0
  out="$(PATH="$ghbin:$PATH" bash "$RTV_SCRIPT" "$card")" || rc=$?
  [ "$rc" -eq 1 ] \
    || { echo "FAIL: expected rejection exit 1, got $rc" >&2; return 1; }
  echo "$out" | grep -q 'PASS license file count: 2' \
    || { echo "FAIL: negative control did not keep a matching 2-path count" >&2; return 1; }
  echo "$out" | grep -q 'PASS license path: -leading/LICENSE' \
    || { echo "FAIL: valid leading-hyphen path not accepted in the negative control" >&2; return 1; }
  echo "$out" | grep -q '^FAIL license path: NOT-IN-TREE/LICENSE not in tree' \
    || { echo "FAIL: fabricated path not rejected with its membership diagnostic" >&2; return 1; }
  return 0
}

assert_targeted_rejection "$tmp/neg/fixture__hyphen-tree.md" "$tmp/bin"

# Mutation control: with the fixture gh's advisory lookup failing (exit 2),
# the verifier prints the expected diagnostics but exits 2, not 1. The
# rejection check above must refuse that (expected rejection exit 1, got 2),
# so the suite fails — proving the suite cannot pass on an unrelated
# error that merely follows the correct diagnostics.
mkdir -p "$tmp/bin-bad"
sed 's#advisories\*) exit 0 ;;#advisories*) exit 2 ;;#' "$tmp/bin/gh" > "$tmp/bin-bad/gh"
chmod +x "$tmp/bin-bad/gh"
if assert_targeted_rejection "$tmp/neg/fixture__hyphen-tree.md" "$tmp/bin-bad" 2>/dev/null; then
  echo "FAIL: mutation control (advisory error after diagnostics, exit 2) was accepted as the expected rejection" >&2
  exit 1
fi

echo "offline-regression: PASS (large-list 40002 paths; leading-hyphen; targeted offline rejection; mutation control)"
