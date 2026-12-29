# Current work · The Drag Hand
Updated 29 December 2026. Claude and Codex (Astra) share this handoff. Update it with every push. Check main and open PRs before claiming work.

## Deployment handoff

| Where | Current state |
|---|---|
| Private web playtest | Milestone 3, The Eighth Stray. Sites source d3c9474, game pack trail-3.pck. Prior 2B Sites source 715e612 retained for rollback. |
| Godot source | main. M4 plus the living herd (PR #9) and the hard gallop (claude/shaken-loose). See the dated sections below. [Builds](https://github.com/ShakerLake/the-drag-hand/actions/workflows/build.yml). |
| Next work | Publish a web build from current main after a phone check. Look at night visibility, rotation, herd pace and frame rate while the whole herd skitters. |

A merge does not publish the site. The private host has its own loader, mobile sizing controls and browser storage origin. M3 reused the 4.7.2 web runtime and imported assets with updated scripts. For asset or project changes, export with matching templates and verify the resulting pack and loader together. Keep the previous release and back up saves before rollback. Older code may discard new progress.

## Who does what • Chuck, 29 December 2026

- **Claude may merge its own PRs into main** once GitHub's checks pass, and records each one here. Astra can still review, change or revert anything.
- **Astra publishes the web version** from the GitHub builds. Claude does not publish and does not edit the Private web playtest row.
- Both still use a branch and a PR for every change, and start from current main.

## Integration review · Astra · 29 December 2026

All 14 suites passed locally on Godot 4.8 with the combined game changes. I accepted the evidence rule in #4 and #2. Keep proof distinct from who saw or heard about a deed. Trust and suspicion are separate. The story remains a draft.

Try Practice → The Empty Saddles to test day two without replacing the story. Compare the four outcomes and reload at scene boundaries. M3 saves can move forward. **Back up saves before rollback. M3 rejects day-two checkpoints.** No live deployment in this review.

## Original M3 playtest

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

## Update format

Add a dated section for each change. Include owner, branch or PR, source revision, player-visible behavior, tests actually run, outstanding risks and next owner. Mark the change as source only, packaged or live. Only the publisher updates the deployment table after verification.

## 28 December 2026 · Automated builds · source only

[Actions](https://github.com/ShakerLake/the-drag-hand/actions/workflows/build.yml) tests pull requests into main. A push to main or Run workflow also exports Web, Windows and Linux after the tests pass. Use the run matching the desired commit. Download the three artifacts within 14 days. Serve the Web folder over HTTP, keep the Windows EXE and PCK together, and unpack the Linux tarball before launching.

CI uses Godot 4.7.2 and matching templates. The Web artifact is a standard Godot export. The private host's mobile wrapper is separate. Check rotation and storage before manual deployment. No publishing or signing credentials are used.

## 28 December 2026 • M3 audit and fixes
Owner Claude • branch claude/m3-audit-fixes • from 5678604 • **source only, not packaged or live**

- Call now sends the hand to the steer marked in gold. Tracks are fixed prints that bend toward an area. Restarting a roundup keeps its map. Findings and open design questions are in [the audit](docs/AUDIT_M3.md).
- Eleven suites pass on Godot 4.7.2, including the new layout suite. Not tested on a phone or with a controller.
- Saves are unchanged. No new fields.
- Next owner: Astra, to review and package. Please watch whether the fixed tracks are readable on a phone and how long a first search takes.

## 28 December 2026 • The herd walks
Owner Claude • branch claude/moving-herd, stacked on claude/m3-audit-fixes • requested by Chuck • **source only, not packaged or live**

- In the opening ride and the roundup the herd is now a column of 24 walking a worn trail toward water, with Tom at point, Kit on flank, your partner at the tail and dust over the drag. Push strays to wherever the herd is now. They fall in and walk with it.
- The herd waits for nobody but never leaves the map. It halts at the water after about two and a half minutes on the opening ride and four in the roundup, so a slow search can always be finished.
- The chart shows the herd live and dots the trail ahead. The walking herd does not reveal or collect strays.
- Night watch keeps its bedded herd. Saves are unchanged.
- Eleven suites pass. The scripted ride took 62 seconds. Pace is a first guess. Next: Chuck and Astra to feel it on a phone. One number per mode in herd.gd setup() changes it.

## 28 December 2026 • Milestone 4, first build • The Empty Saddles
Owner Claude • branch claude/m4-empty-saddles, stacked on claude/m3-audit-fixes • **source only, draft, not packaged or live**

- **To play:** Practice on the title screen, then The Empty Saddles. In the story it follows Tom's verdict. Read signs on the range, find the six horses at Three Rocks and choose: trade an honest count, fetch Ada, lead them out after dark or sell them to the singer. Then lead the string at a walk. A gallop makes the last horse balk. Supper reacts only to what each person saw or was told.
- **Carried from day one:** the tally, the Vela mark, Nell's word, the gray mare, the $3 and the watch owed to Kit.
- **Tested:** thirteen suites on Godot 4.7.2 headless. All four outcomes are ridden start to finish with reloads. A web export ran in desktop Chrome at 844 × 390 with simulated touch as far as the first sign and the chart.
- **Open:** real phones, controllers, sound, human ride times and balance. Julián and the lookouts gained their own art in the graphics pass.
- **Saves:** still version 1. M3 saves load and can start day two. An M3 build will reject a save made during day two and may fall back to its backup, so keep a save copy before any rollback.
- **Next owners:** Chuck to play and choose the story questions in the story PR. Astra to agree or change the evidence rule in ledger.gd before more scenes use it.

## 28 December 2026 • Milestone 4 update
Owner Claude • claude/m4-empty-saddles, now stacked on claude/moving-herd • **source only, draft**

- The day two herd walks as well. Lead the horses to its tail, wherever that has got to.
- Chuck approved three story points: Kit cut the fence, Juniper is one of Ruth's mares and Pike is the night rider. This build plants Pike's singing on the first watch and Juniper's left ear in camp. It still does not say who cut the wire.
- Thirteen suites pass. Phone check still open.

## 28 December 2026 • Dropouts
Owner Claude • claude/dropouts, stacked on claude/m4-empty-saddles • requested by Chuck • **source only, not packaged or live**

- While the herd walks, a tired animal from the back now and then slows and falls out: two on the opening ride, up to six in the roundup. It stays where it stopped and needs a push to rejoin.
- Your partner rides the tail and calls it out. Send them after a stray with Call and nobody is watching. A dropout nobody saw has no marker and no chart dot until you ride within sight.
- The ride still ends when the strays are home. Dropouts are optional and counted apart. Bring them all up and Tom trusts you more. Leave one and supper mentions it.
- record.gd adds dropped and brought, both defaulting to 0. Older saves load.
- Next: a phone ride. Are two in the opening ride one too many for a new player?

## 28 December 2026 • Graphics pass
Owner Claude • claude/graphics-pass, stacked on claude/dropouts • requested by Chuck • **source only, not packaged or live**

- New faces: Pike, Julián, Inés, Ada and the Vela riders have their own sprites and portraits. The horse thief no longer shares Tom's. Two more cattle coats.
- The range has seamless grass, standing trees and landmarks that riders pass behind, and the Medina along its east side where the herd halts. Scenery fades when it covers you or stock you have spotted. It never fades for a stray you have not found.
- Night darkens the ground and brings its color back around lanterns and fires, in place of a flat film.
- The riding hint leaves the screen after 24 seconds. Fourteen suites pass, including the new scenery suite.
- Painting the range fell from about 198 ms to 35 ms here. Frame cost is no higher than before in software rendering. Needs a real phone check, night scenes above all.
- Art changes are additive. The first 15 character rows are untouched. No save changes.

## 29 December 2026 • Living herd
Owner Claude • claude/smooth-sightings from main e406800 • from Chuck's playtest of the M4 build • **source only, not packaged or live**

- **No more popping in.** Cattle were hidden until 280 px away, inside a screen that shows 320 each way. They are now always drawn and ride into view from the edge. Being seen still decides markers, the chart and herding. Hoofprints sharpen as you approach and scenery fades smoothly.
- **Faster herd.** Opening ride 13 to 21 px a second, roundup 9 to 15, day two 6 to 10, with quicker steps. The trail is longer, so the opening herd walks for about two minutes before the river.
- **Every animal reacts to every rider.** A walk parts the herd. A gallop makes it skitter, fear spreads to neighbors, and it counts as a bolt once every five seconds at most. They settle again. Same rules on night watch, in the chase and for returned strays.
- **Call works the whole bunch.** The rider drives every spotted stray within 230 px of the one you point at, then returns to the tail.
- Fourteen suites pass. Saves unchanged. Next: Chuck to feel the pace, and a phone check with the whole herd skittering.

## 29 December 2026 • Shaken loose
Owner Claude • claude/shaken-loose from main 57d8fff • requested by Chuck • **source only, not published**

- PR #9, the living herd, was merged by Claude at Chuck's request as 57d8fff.
- **New, roundup only:** half a second of galloping inside the herd shakes one animal loose. It runs clear, is tagged on screen and must be brought back before the roundup ends, so the count goes from 12 to 13. A quick brush past the edge is forgiven.
- At most one every 12 seconds and four in a ride. The opening ride and night watch are unchanged: cattle scatter there but always come back.
- The score card says how many you shook loose. Call can fetch them.
- Fourteen suites pass. No save changes.
- **Next owner: Astra**, to publish a web build from main when ready. Back up saves first. M3 cannot open day-two saves.

## 29 December 2026 • Stampede and the cut-off
Owner Claude • claude/stampede from main 90022dc • requested by Chuck • **source only, not published**

- **Stampede.** A wet night watch now ends with lightning and a run. Gallop to the front, stay on one side of the leader (Eight, the red steer) and press until the herd circles and stops. Changing sides unwinds the turn. Miss it and the river stops them. Either way the story goes on: Pike takes the gray during the confusion, and turning the herd adds 1 to Tom's trust.
- A first run always gets the wet night, so everyone meets it once. After that the weather is random. Also under Practice, and as a bonus ride on the day one record.
- **Reason to gallop.** A bolting steer now runs one way and tires. Get level with its shoulder at a gallop and it swings back for the herd, with 18 stamina returned. If you don't, it runs about 200 px.
- Lightning is one soft flash at least 11 seconds apart, never a strobe.
- Fifteen suites pass, with simulated riders: sharp and sloppy riding wins from either side in about 20 to 28 seconds. Doing nothing, trailing behind or swapping sides loses.
- Saves: one new field, stampede, empty by default. Older saves load. A build from before this one rejects a save made during the stampede.
- **Next owner: Astra**, to publish from main. On a phone, check frame rate in the stampede and whether the leader is easy to find.
