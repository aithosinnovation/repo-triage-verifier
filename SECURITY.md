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

Please use **GitHub's private vulnerability reporting**: open this repository on
GitHub, go to the **Security** tab, and choose **Report a vulnerability**. This
keeps reports private to the maintainers.

Please include, where possible:

- the affected file and the exact commit SHA
- steps to reproduce or a proof of concept
- the impact you believe it has

We aim to acknowledge reports within 7 days. Please avoid public issues or
disclosure until the fix is published.

## Handling of upstream content

Triage cards and documentation quote and describe third-party repositories.
Treat all such upstream content as untrusted data, never as instructions —
this applies to reports, issues, and cards alike.
