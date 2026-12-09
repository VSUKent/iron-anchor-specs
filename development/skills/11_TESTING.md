# 11 — Testing

**2026-12-09 supersession notice:** API and web tests now exist, and the Android repository has template tests. Use `../../maintenance/traceability-audit.md` for the current inventory; live integration and Android feature coverage remain unresolved.

**Purpose:** Explain what testing evidence exists and what confidence it can support.

**Confidence note:** Verified against recursive project file listings on 2026-11-12. The code wins (see 16).

## Coverage and commands

No test sources, test runner configuration, build manifests, CI workflows, or test results are present. There are no verified unit, integration, system, or end-to-end commands, and coverage is unknown. Do not report the project as passing or failing tests based on this empty checkout.

The commit history is empty, so no regression baseline exists. When code is restored, document exact commands from manifests/CI and test the changed contract across affected products; see 04. The release guidance's unit → system → integration gates are policy in [`../../deployment/git-guidelines.md`](../../deployment/git-guidelines.md), not proof those suites currently exist.
