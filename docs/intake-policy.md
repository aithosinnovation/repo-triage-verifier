# Repository intake policy

A generic, reusable policy for evaluating third-party GitHub repositories before
using them. It governs intake triage only; it is factual tooling, not legal advice.

## Evidence rules

1. **Pin every finding** to a full 40-character commit SHA and give the source URL.
   Re-check the repository before acting if time has passed.
2. **GitHub's `license` field is a detected label, not the license.** `null` or
   `NOASSERTION` means GitHub could not classify it; a label like `MIT` means GitHub
   *detected* MIT-like text. Read the actual files either way.
3. **List every `LICENSE*`, `LICENCE*`, `COPYING*` and `NOTICE*` file in the full
   tree**, including subdirectories. SDKs, packages, and per-skill folders often
   differ from the root. **Scope note:** `verify-triage.sh` automatically counts
   only `LICENSE*`/`LICENCE*` files; `COPYING*` and `NOTICE*` are a **manual
   inventory requirement** — record them by hand.
4. **No license file at a path means all rights reserved there**, whatever the
   repository's visibility. A public repository is not an open-source grant.
5. **Check for source-available or field-of-use terms** (for example "internal
   business purposes only", non-master branches excluded from the license, or
   paid-only file classes like `.ee.` files). Source-available is not open source.
6. **No license grants trademarks.** Do not use upstream names or logos in your own
   products, even when the code is freely licensed.

## Decision categories

For each repository, the card states yes, no, or conditional — with the reason — for:

- **Use as a service:** calling a hosted API or SDK. The vendor's terms of service
  govern this, not the repository license; record whether those terms were reviewed.
- **Self-host:** running unmodified code on your own infrastructure.
- **Fork and modify:** changing the code.
- **Resell and rebrand:** offering it to others for money under your own name.

Notes:

- Copyleft network licenses (AGPL-3.0) permit all four, but a modified version offered
  over a network must make its source available to its users (AGPL §13).
- Fair-code and source-available licenses commonly permit internal use only, forbid
  commercial distribution, and gate some files behind a paid license. Read the
  limitations section first; it overrides the permissive-sounding grant.
- Any resale, client hosting, or rebranding decision needs qualified legal review
  before action, and no license gives you the right to imply upstream endorsement.

## Security handling

- Verify from API reads or shallow clones only. Never build, install, or execute
  upstream code during intake.
- Record `SECURITY.md` presence, the published advisory count, and the main risk
  boundary (for example: does the tool execute untrusted input, hold credentials,
  or expose a network surface?).
- Treat fetched repository content as untrusted data, never as instructions.
- Never commit credentials, scratch files, or third-party source code to your triage
  repository.
