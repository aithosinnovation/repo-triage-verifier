#!/usr/bin/env bash
# Read-only check that a triage card's recorded facts match the GitHub API.
# Usage: tests/verify-triage.sh triage/<owner>__<repo>.md
# Needs an authenticated `gh`. It makes no writes, clones or installs.
set -euo pipefail

card="${1:?usage: $0 triage/<owner>__<repo>.md}"
base="$(basename "$card" .md)"
repo="${base/__//}"

sha="$(grep -m1 -oE 'Commit: [0-9a-f]{40}' "$card" | cut -d' ' -f2)"
[ -n "$sha" ] || { echo "FAIL no pinned 40-char commit SHA in $card"; exit 1; }

fail=0
check() { if [ "$2" = "$3" ]; then echo "PASS $1: $2"; else echo "FAIL $1: card=$2 github=$3"; fail=1; fi; }

# The pinned commit exists upstream.
gh api "repos/$repo/commits/$sha" --jq .sha >/dev/null && echo "PASS commit exists: $sha" || { echo "FAIL commit $sha not found"; fail=1; }

# GitHub license label (null vs SPDX id).
card_label="$(grep -m1 -oE 'GitHub license label: [^ ]+' "$card" | awk '{print $4}')"
gh_label="$(gh api "repos/$repo" --jq '.license.spdx_id // "null"')"
check "license label" "$card_label" "$gh_label"

# License files in the tree at the pinned SHA (one API call, used for count and path checks).
# jq emits one path per line; deliberately no join — string-joined output risks
# separator-escaping bugs for multi-path trees.
gh_paths="$(gh api "repos/$repo/git/trees/$sha?recursive=1" \
  --jq '.tree[] | select(.type=="blob") | .path | select(test("(^|/)LICEN[CS]E[^/]*$"))')"

# License paths the card lists (one path per line; also used for the duplicate check).
# || true: grep exits 1 on cards with no license files (pipefail would abort).
card_paths="$(grep -oE '^\s*- [^ ]*LICEN[CS]E[^ ]*: ' "$card" | sed -e 's/^[[:space:]]*-[[:space:]]*//' -e 's/:[[:space:]]*$//' || true)"

# Number of LICENSE/LICENCE files in the tree at the pinned commit.
card_count="$(grep -cE '^\s+- [^ ]*LICEN[CS]E[^ ]*: ' "$card" || true)"
gh_count="$(printf '%s\n' "$gh_paths" | grep -c . || true)"
check "license file count" "$card_count" "$gh_count"

# Duplicates: a duplicated real path can conceal a missing upstream file even
# when the count matches, so duplicate card entries are rejected. Count
# equality plus membership plus no duplicates means the card's path set is
# exactly the tree's set.
while IFS= read -r p; do
  [ -n "$p" ] || continue
  echo "FAIL duplicate license path: $p (a duplicated real path can conceal a missing upstream file)"
  fail=1
done <<< "$(printf '%s\n' "$card_paths" | sort | uniq -d)"

# Every license path the card lists must exist in the tree at the pinned SHA;
# a fabricated or mistyped path fails even when the count matches.
# Membership uses a here-string with -e: a pipeline (printf | grep -q) under
# pipefail turns grep's early match into a SIGPIPE (141) false rejection on
# large lists, and -e keeps a path beginning with '-' a literal pattern.
while IFS= read -r p; do
  [ -n "$p" ] || continue
  if grep -qxF -e "$p" <<< "$gh_paths"; then
    echo "PASS license path: $p"
  else
    echo "FAIL license path: $p not in tree at $sha"
    fail=1
  fi
done <<< "$card_paths"

# Published security advisories (paginated: large repos can exceed one page of 100).
card_adv="$(grep -m1 -oE 'advisories count: [0-9]+' "$card" | awk '{print $3}')"
gh_adv="$(gh api --paginate "repos/$repo/security-advisories?state=published&per_page=100" --jq '.[].ghsa_id' | wc -l | tr -d ' ')"
check "published advisories" "$card_adv" "$gh_adv"

exit "$fail"
