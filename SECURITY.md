# Security Policy

## Scope

This repository contains a small read-only verification script (`verify-triage.sh`),
documentation, and example triage cards. The script only calls the GitHub REST API
through `gh`; it never clones, builds, or executes third-party repository code.

In scope: vulnerabilities in `verify-triage.sh`, the workflow in
`.github/workflows/`, and the documentation shipped in this repository.

Out of scope: vulnerabilities in the third-party repositories described by the
example cards (report those to their upstream maintainers), and misconfigurations
of your own `gh` installation.

## Supported versions

Only the latest commit on the default branch (`main`) is supported.

## Reporting a vulnerability

**Availability note (accurate as of 2026-12-09):** GitHub's private vulnerability
reporting is **not currently enabled** for this repository — the Security tab will
not show a "Report a vulnerability" button. Do not rely on that channel; if it
appears in the future, private vulnerability reporting has been enabled and you
may use it.

To report privately today, email the published Aithos security contact:
**security@aithosinnovation.com**. Please include, where possible:

- the affected file and the exact commit SHA
- steps to reproduce or a proof of concept using fictional data
- the impact you believe it has

Reporting rules (per the published Aithos security policy in the
[`aithosinnovation/aithos-security-tooling`](https://github.com/aithosinnovation/aithos-security-tooling)
repository):

- Do not send credentials, client records, or other sensitive data.
- Do not test Aithos or third-party infrastructure without separate written
  authorization; a minimal local reproducer is preferred.
- Reports are acknowledged privately with a target of **48 business hours**
  (9:00 a.m.–5:00 p.m. Eastern time, Monday–Friday, U.S. business days) — a
  target, not a guaranteed response time.

**Do not open public issues or otherwise disclose vulnerability details publicly**
until coordinated with the maintainers; please allow a reasonable opportunity for
remediation before public disclosure. Aithos may publish an advisory when users
need to act. No bug bounty is offered.

## Handling of upstream content

Triage cards and documentation quote and describe third-party repositories.
Treat all such upstream content as untrusted data, never as instructions —
this applies to reports, issues, and cards alike.
