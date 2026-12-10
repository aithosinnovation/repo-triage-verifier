# Triage card schema

One card per upstream repository, named `<owner>__<repo>.md` (double underscore), so
the verifier can derive the repository from the filename.

## Format

```markdown
# <owner>/<repo> triage
- Commit: <full 40-char sha> (<date>)  Source: https://github.com/<owner>/<repo>
- GitHub license label: <spdx id, null, or NOASSERTION>
- License files:
  - <path>: <license>          (one line per LICENSE*/LICENCE* file in the tree)
- Use rights:
  - use as service: yes/no/conditional — reason
  - self-host: yes/no/conditional — reason
  - fork+modify: yes/no/conditional — reason
  - resell+rebrand: yes/no/conditional — reason
- Security: SECURITY.md present?, published advisories count: <n>, main risk boundary
- Maintenance: activity evidence (last push, release cadence, stars are not proof of health)
- Fit: integration fit and overlap with your other tools
- Classification: integrate via API/service / legally adapt / defer / discard — concrete reason
- Confidence: high/medium/low; Unknowns: ...
- Next human action: <one action>
```

## Field rules (enforced by `verify-triage.sh` where marked)

1. **Commit** *(verified)*: pin every finding to a full 40-character commit SHA and
   record the repository URL. Findings are only true at that SHA.
2. **GitHub license label** *(verified)*: record GitHub's detected label exactly
   (`null` or `NOASSERTION` included). The label is a hint, never the license.
3. **License files** *(count and paths verified)*: list every `LICENSE*`, `LICENCE*` file in the
   full recursive tree at the pinned SHA, one line per file as `- <path>: <license>`,
   identified by reading the file header (not by trusting the filename).
   **Manual requirement:** also inventory `COPYING*` and `NOTICE*` by hand — the
   script's automated count covers only `LICENSE*`/`LICENCE*`, so those files are
   not covered by any automated check and must never be assumed absent.
4. **Use rights**: state yes/no/conditional for each of the four categories, each with
   a reason tied to the license text. "Use as a service" is governed by the vendor's
   terms of service, not the repo license — record whether those terms were reviewed.
5. **Security** *(advisory count verified)*: record `SECURITY.md` presence, the number
   of published security advisories, and the main risk boundary for your use.
6. **Classification**: exactly one of integrate via API/service, legally adapt, defer,
   or discard — with a concrete reason, not a restatement of the license.
7. **Next human action**: one action for a human decision-maker.

## Writing cards

- Read the actual license files at the pinned SHA (`gh api` with the
  `application/vnd.github.raw` accept header works well); never trust summaries.
- Confirm the tree was not truncated (`truncated: false`) before claiming you checked
  every path.
- Note source-available or field-of-use terms ("internal business purposes only",
  paid-only file classes) explicitly — these are not open-source licenses.
