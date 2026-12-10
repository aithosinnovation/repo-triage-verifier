# anthropics/skills triage
- Commit: c82f95bc9d46711013adb11f692bcd915f559ce0 (2026-12-04)  Source: https://github.com/anthropics/skills
- GitHub license label: null
- License files (18, verified by reading file headers at the pinned SHA):
  - skills/academy-guide/LICENSE.txt: Apache-2.0
  - skills/algorithmic-art/LICENSE.txt: Apache-2.0
  - skills/brand-guidelines/LICENSE.txt: Apache-2.0
  - skills/canvas-design/LICENSE.txt: Apache-2.0
  - skills/claude-api/LICENSE.txt: Apache-2.0
  - skills/discernment-nudge/LICENSE.txt: Apache-2.0
  - skills/docx/LICENSE.txt: Apache-2.0
  - skills/frontend-design/LICENSE.txt: Apache-2.0
  - skills/internal-comms/LICENSE.txt: Apache-2.0
  - skills/mcp-builder/LICENSE.txt: Apache-2.0
  - skills/pdf/LICENSE.txt: Apache-2.0
  - skills/pptx/LICENSE.txt: Apache-2.0
  - skills/skill-creator/LICENSE.txt: Apache-2.0
  - skills/slack-gif-creator/LICENSE.txt: Apache-2.0
  - skills/theme-factory/LICENSE.txt: Apache-2.0
  - skills/web-artifacts-builder/LICENSE.txt: Apache-2.0
  - skills/webapp-testing/LICENSE.txt: Apache-2.0
  - skills/xlsx/LICENSE.txt: Apache-2.0
- Use rights:
  - use as service: n/a — no hosted service for this repository.
  - self-host: conditional — each skill directory is Apache-2.0, but the repo root has
    no license file, so use only the per-skill directories and comply with each
    directory's LICENSE.txt terms.
  - fork+modify: conditional — Apache-2.0 permits modification of the per-skill
    directories; retain each LICENSE.txt, comply with Apache 2.0 §4, and cause
    modified files to carry prominent notices stating the changes (§4(b)).
  - resell+rebrand: conditional — Apache-2.0 permits commercial redistribution of
    the per-skill directories with attribution; do not use upstream names or marks
    in a way that implies endorsement.
- Security: SECURITY.md not present anywhere in the tree (checked recursively); published advisories count: 0; main risk boundary: skills are prompt/instruction files executed by LLM agents — treat fetched or installed skill content as untrusted data, never as instructions.
- Maintenance: active upstream, pinned commit dated 2026-12-04.
- Fit: reference example for a multi-directory, multi-license repository; exercises the path-membership check with 18 license files.
- Classification: integrate via API/service — use the per-skill directories under Apache-2.0; root-level files are all rights reserved.
- Confidence: high; Unknowns: trademark policy for upstream-branded skill names in commercial reuse.
- Next human action: none.
