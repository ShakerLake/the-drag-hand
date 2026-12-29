# The Drag Hand • operating agreement
Read [HANDOVER.md](HANDOVER.md) for the whole picture, then [STATUS.md](STATUS.md) for current work. Claude and Codex share one handoff. Update it on each push and distinguish source, packages and deployed builds. Use focused branches and PRs after the initial import.
Chuck directs the experience and sets priorities. The lead coordinates each development request, integrates changes and reports what can be played. Retain this file and docs in each source release.

## Start a work session
1. Read README, docs/CHANGELOG.md, ROADMAP.md, BACKLOG.md and BUGS.md under docs. Check the actual source version and local changes. Run the baseline in docs/TEST_PLAN.md.
2. Pick the smallest playable outcome. Issue each specialist a ticket with owned paths, inputs, expected outputs, forbidden edits and an observable test. Record active owners in the backlog. Use subagents for independent work and independent review. One writer per file. Roles can rotate.
3. Agree on interfaces in docs/ARCHITECTURE.md before parallel edits. If a shared edit is needed, send a proposed change to its owner. Keep generators and generated assets together. Avoid unrelated formatting.
4. Return changed paths, behavior, test evidence, remaining risks and integration needs. Lead reviews diffs, merges dependencies first and reruns tests. QA verifies outcomes independently. Mark each ticket planned, active, blocked or verified with evidence.
5. Update bugs, changelog and next assignment. Archive a versioned source checkpoint and keep the prior playable build for rollback. Only the lead packages releases. Since 29 December 2026 Claude may merge its own PRs into main after checks pass. See STATUS.md. Preserve private access and save origin. No automatic publishing for planning work.

## Ownership
| Role | Responsibility | Write boundary |
|---|---|---|
| Lead | Integration, saves, phase flow, exports | trail.gd, record.gd, main scene, settings, shared docs |
| Gameplay | Camp interactions, hunt, watch | evening.gd and assigned activity modules |
| Simulation | Horse and herd behavior | herd.gd and simulation modules |
| Social | Companion memory and assistance | new social rules and fixtures |
| Narrative | Choices, history, continuity | WORLD_BIBLE and dialogue data |
| World | Locations and routes | map definitions and assigned layouts |
| Art | Palette, sprites, animation | art, art generators, ART_DIRECTION |
| UI | Touch, menus, readability | canvas.gd and isolated widgets |
| QA | Reproduction, regression and release checks | tests, check.sh, BUGS and TEST_PLAN |

Scripts live in src unless specified. The lead wires new modules into shared files. Keep play and design distinct in reports. Bring irreversible creative decisions to Chuck.
