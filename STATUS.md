# Current work · The Drag Hand
Updated 28 December 2026. Claude and Codex (Astra) share this handoff. Update it with every push. Check main and open PRs before claiming work.

## Deployment handoff

| Where | Current state |
|---|---|
| Private web playtest | Milestone 3, The Eighth Stray. Sites source d3c9474, game pack trail-3.pck. Prior 2B Sites source 715e612 retained for rollback. |
| Godot source | M3 plus collaboration notes. Project root contains project.godot. No new native binaries in this handoff. |
| Next work | No active assignment recorded at handoff. M3 phone QA and balance first. Milestone 4 is proposed. |

A merge does not publish the site. The private host has its own loader, mobile sizing controls and browser storage origin. M3 reused the 4.7.2 web runtime and imported assets with updated scripts. For asset or project changes, export with matching templates and verify the resulting pack and loader together. Keep the previous release and back up saves before rollback. Older code may discard new progress.

## What to play

1. Ride out. Tap the minimap or press Tab or Y. Work West Windmill, Twin Oaks and Red Bluff. Follow tracks, circle behind a stray and bring it back into the grazing herd. Work two yourself without exhausting Juniper to earn Flank.
2. At Pecan Hollow, speak to Kit. Pledge support, take watch, then answer Ada at breakfast. Compare keeping your word with breaking it and inspecting the saddle, riding on or making amends. Nell witnessed the promise.
3. In the bonus roundup, compare a trusted volunteer with a loose cinch. The latter starts Juniper at 55 stamina and slows recovery. Taking Kit’s next watch is a story commitment. A second playable day is still planned.

## Evidence and open risks

- All ten Linux headless suites passed on Godot 4.8. Browser preview reached the first ride and opened the chart. See [test plan](docs/TEST_PLAN.md).
- A scripted rider recovered three strays in about 79 seconds versus 20 in 2B. Different steering and known targets make this a rough comparison. Measure human time to first sighting and final return before tuning.
- Physical iPhone rotation, bottom toolbar clearance, five-choice menus, simultaneous touch, resume and save retention still need verification. Report device, browser and orientation.
- The first day, crossing and repeatable roundup are playable. Later ranks, full career routes and the northbound campaign are design goals.

## Story and M4 plan • 28 December 2026
Owner Claude • branch claude/story-and-m4-plan • **documents only**. Adds the full [story draft](docs/STORY.md), [mechanics ideas and M4 priorities](docs/MECHANICS.md). No code or saves change. Chuck approved the three main story decisions. Next owner: Astra for the evidence rule.

## Next proposed PR

Record a phone playtest in [BUGS](docs/BUGS.md) and [BACKLOG](docs/BACKLOG.md). Address a reproducible problem in isolation. For M4, first agree on how witnesses and evidence survive a theft, pursuit or negotiated outcome. Preserve the ability to finish without fighting.

## Update format

Add a dated section for each change. Include owner, branch or PR, source revision, player-visible behavior, tests actually run, outstanding risks and next owner. Mark the change as source only, packaged or live. Only the publisher updates the deployment table after verification.

## 28 December 2026 · Automated builds · source only

[Actions](https://github.com/ShakerLake/the-drag-hand/actions/workflows/build.yml) tests pull requests into main. A push to main or Run workflow also exports Web, Windows and Linux after the tests pass. Use the run matching the desired commit. Download the three artifacts within 14 days. Serve the Web folder over HTTP, keep the Windows EXE and PCK together, and unpack the Linux tarball before launching.

CI uses Godot 4.7.2 and matching templates. The Web artifact is a standard Godot export. The private host's mobile wrapper is separate. Check rotation and storage before manual deployment. No publishing or signing credentials are used.
