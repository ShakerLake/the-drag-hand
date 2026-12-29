# Milestone 3 audit
28 December 2026 • Claude • source 5678604 • Godot 4.7.2 on Linux ARM, headless and software rendering. No phone was tested.

## Verdict
The riding, the camp and the promise are worth building on. The search is the best part of M3. The weak spot is the bargain at the heart of the design: on the first night, kindness is free and pays for everything. M4 should make choices cost something and let news travel through people.

## Fixed in this branch
| ID | Severity | Problem | Evidence |
|---|---|---|---|
| A01 | High | Call sent the hand to the westernmost spotted steer, not the one marked in gold beside you. | With steers 0 and 8 spotted and the rider beside 8, the hand left for 0, 1,666 px away. |
| A02 | High | Tracks were drawn from the steer straight at the rider and swung round as you moved. They worked as an exact pointer, against the standing rule that tracks lead to areas. | 0° error from three sides. Prints are now laid once per layout, bend, and stop 96 px short. |
| A03 | High | check.sh passed suites that raised script errors, because Godot exits 0 after an error in _draw. A failed parse could hang it forever. | A test fixture raised script errors on every draw and still reported 0 failures. The runner now fails on them and stops a suite after 180 s. |
| A04 | Medium | Restart this scene in the roundup rolled a new map. | Compared layouts before and after. Restart now keeps the layout. Ride again still rolls. |
| A05 | Low | Two quick taps at the ford could spend a ration you did not have. | Rations reached −1. |
| A06 | Low | Script .uid files were missing for five game scripts and most tests, so every checkout created different ones. | Now committed. |
| A07 | Low | The north arrow on the chart showed as a broken box in browsers. The font lacks the character and only desktop can borrow it. | Seen in a web export. The arrow is now drawn, and the layout suite rejects missing characters. |

New suite: tests/layout.gd draws every card and menu across branching saves and fails if text leaves its card or the screen. It found no overflow in M3.

## Gameplay findings • for Chuck to decide
1. **Crediting Nell is always right.** It costs nothing and gives you a watch partner, a volunteer and a free rescue of the gray mare. Silence and boasting give nothing in return. Suggest that credit cost you Tom's good word or your flank claim for the day.
2. **Promising Kit and declining pay the same.** Both give +1 trust, so the promise is all risk. Suggest no trust for declining.
3. **Kit knows things he cannot know.** Taking the $3 lowers his trust at once, though nobody saw it. The design says a stranger cannot react to a secret. M4 needs witnesses.
4. **Kit loosens your cinch.** A slack cinch can kill a rider. It is a harsh act for your closest friend on day two, and the v0.2 draft gives sabotage to Nell, with a warning first. Suggest Kit leaves you to saddle alone, and you miss the loose strap yourself.
5. **The loose cinch only touches a bonus mode**, and it never wears off there.
6. **Money has one use**, an apple. Until wages or tack arrive, the dollar choices have no weight.
7. **The owed watch is never ridden.** Making amends promises Kit's next watch, and nothing collects it.
8. **The opening ride always uses the same three landmarks.** A second playthrough has little to find.

## Architecture findings
1. **trail.gd holds everything** (744 lines: input, phases, physics, HUD, story cards). Phase names are repeated in world(), cattle(), mounted(), ranging(), enter() and record.gd STEPS, and missing one fails quietly. Put new scenes in their own module, as loyalty.gd does, and keep only short hooks in trail.gd.
2. **Memory is scattered.** Reactions are inferred from score signs, activity names and, for old saves, the word "biscuit" in a journal line. That will not stretch to witnesses. Use one list of deeds with who saw each one.
3. **The save stays at version 1 and drops unknown fields.** Forward loading is safe. Going back to an older build erases newer progress, which STATUS already warns about.
4. **The map bakes in one step.** 198 ms on this desktop class machine, so a phone may freeze for a moment on the first ride. The texture is 3200 × 1920, about 25 MB. Measure on the oldest target phone before enlarging the range.
5. **Automatic checks arrived during this audit** (PR 3). They use the stricter runner from this branch once it is merged. They only run on pull requests into main, so a stacked pull request is not checked until it is retargeted.

## Not tested
Any real phone or controller. Sound. The browser was only checked briefly, in desktop Chrome at phone size, on the Milestone 4 branch. The Windows build. Human search times.
