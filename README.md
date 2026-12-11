# repo-triage-verifier

A tiny, read-only verification utility for **repository intake triage cards**, plus a
reusable **license-intake policy** and **card schema** for evaluating third-party GitHub
repositories before you integrate, fork, host, or resell them.

## Why

Common mistakes when adopting a public repository:

- Trusting GitHub's `license` field, which is only a *detected label*. `null` or
  `NOASSERTION` does not mean "no license" — and a non-null label does not mean
  every file in the repo carries that license.
- Missing license files that live in subdirectories (SDKs, packages, per-skill folders).
- Assuming "public repository" means "open source grant". A public repo with no
  license file at a given path is all rights reserved at that path.
- Mistaking source-available or fair-code terms (for example "internal business
  purposes only" or paid-only `.ee.` files) for open-source licenses.

The tools here force the evidence to be **pinned to an exact commit SHA**, then verify
the recorded facts against the live GitHub API.

## Contents

| Path | What it is |
|---|---|
| `verify-triage.sh` | Read-only bash script that checks a triage card's recorded facts against the GitHub API |
| `docs/card-schema.md` | The triage card format and field rules |
| `docs/intake-policy.md` | A generic, reusable license-intake policy |
| `examples/` | Two complete example cards that pass verification |

## Install

Requires only `bash` and an authenticated [GitHub CLI](https://cli.github.com/)
(`gh`), with a token that can read public repositories (any default token works).
No packages, no dependencies, no cloned code.

```bash
git clone https://github.com/aithosinnovation/repo-triage-verifier.git
cd repo-triage-verifier
```

## Usage

```bash
./verify-triage.sh triage/<owner>__<repo>.md
# or, without the execute bit:
bash verify-triage.sh path/to/card.md
```

The card filename must be `<owner>__<repo>.md` (double underscore), because the script
derives the repository from the filename.

The script verifies, read-only, that the card's recorded facts match GitHub right now:

1. **Pinned commit exists** — the full 40-character SHA in the card resolves upstream.
2. **GitHub license label** — the card's recorded label matches the API's detected label.
3. **License file count** — one card line per `LICENSE*`/`LICENCE*` file in the tree at
   the pinned SHA (recursive, untruncated).
4. **License path membership and uniqueness** — every `LICENSE*`/`LICENCE*` path the
   card lists actually exists in the tree at the pinned SHA, and duplicate entries
   are rejected because a duplicated real path can conceal a missing one even when
   the count matches. Count, membership and uniqueness together make the card's
   path set exactly the upstream tree's.
5. **Published security advisories** — the card's count matches the published
   advisory count (paginated; large repos can exceed one page).

Exit code `0` with `PASS` lines means every recorded fact still matches. Any `FAIL`
line prints both values so you can re-read the repository and update the card.

**Automated vs manual scope:** the script's license-file check counts only
`LICENSE*`/`LICENCE*` files. `COPYING*` and `NOTICE*` files are **not** scanned or
counted by the script — recording them is a manual inventory step required by the
[intake policy](docs/intake-policy.md).

## Example

A minimal card (`examples/octocat__Hello-World.md`):

```markdown
# octocat/Hello-World triage
- Commit: 7fd1a60b01f91b314f59955a4e4d4e80d8edf11d (2012-03-06)  Source: https://github.com/octocat/Hello-World
- GitHub license label: null
- License files: none in the tree at the pinned SHA (checked recursively).
- Use rights: none granted — no license file anywhere means all rights reserved;
  do not copy the code into your products.
- Security: SECURITY.md not present; published advisories count: 0
- Classification: defer — demonstration repository, no usable license.
- Confidence: high; Unknowns: none.
- Next human action: none.
```

Running it:

```console
$ ./verify-triage.sh examples/octocat__Hello-World.md
PASS commit exists: 7fd1a60b01f91b314f59955a4e4d4e80d8edf11d
PASS license label: null=null
PASS license file count: 0=0
PASS published advisories: 0=0
```

## Tests

Run the self-test (positive examples with 0, 1 and 18 license paths, plus three
negative controls that must be rejected):

```bash
bash self-test.sh
```

Expected output: `self-test: PASS (3 positive examples: 0/1/18 paths; 3 negative controls rejected)`.
CI runs this on every push and pull request. To check a single card directly:

```bash
bash verify-triage.sh examples/octocat__Hello-World.md      # null-label, no-license case
bash verify-triage.sh examples/github__gitignore.md        # single-license case (CC0-1.0)
bash verify-triage.sh examples/anthropics__skills.md      # multi-license case (18 paths)
```

A fully offline regression suite runs the real script against a fixture `gh`
(no network access): a 40,002-path large list whose first card path matches the
first tree line (a >64KB list that must not be falsely rejected under
`pipefail`), a license path beginning with `-` (must be treated as data, not a
grep option), and an offline fabricated-path rejection with a matching 2-path
count and a targeted membership diagnostic (the fabricated card keeps its
fixture basename so the mock tree is actually used):

```bash
bash offline-regression.sh
```

Expected output: `offline-regression: PASS (large-list 40002 paths; leading-hyphen; targeted offline rejection; mutation control)`.
CI runs this too.

## Security

- The script is **read-only**: it calls `gh api` (repository metadata, commits, git
  trees, security advisories) and writes nothing, clones nothing, installs nothing.
- It never executes upstream repository code, and neither should you during intake.
- Treat card content as untrusted data: cards describe third-party repositories, and
  a malicious repo's README or license text must never be followed as instructions.
- Keep your `gh` token scoped to what you need; do not commit tokens or credentials
  alongside cards.
- Report vulnerabilities privately: see [SECURITY.md](SECURITY.md) — email the
  published Aithos security contact. (GitHub private vulnerability reporting is
  not currently enabled for this repository.)
- CI runs the self-test (positive examples and negative control) on every push
  and pull request with a least-privilege, read-only workflow token
  ([workflow](.github/workflows/tests.yml)).

## License

The original code and documentation in this repository (the script, docs, and
examples) are released under the [MIT License](LICENSE), copyright Aithos Innovation.
Triage cards you produce describe third-party repositories and their licenses; the
cards themselves are your own work product.

**This is factual intake tooling, not legal advice.** License decisions — especially
copyleft (AGPL §13) and resale/rebranding — need qualified legal review.
