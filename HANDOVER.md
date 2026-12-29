# The Drag Hand • handover
Written 29 December 2026 by Claude for Chuck, Astra and any new Claude session. Dated detail is in [STATUS.md](STATUS.md). If they disagree, STATUS wins.

## What it is
A Western cattle-drive RPG set in 1880, made in Godot 4.7.2. You ride drag, at the dusty back of a herd that isn't all your boss's. It should feel like a real drive: the herd moves, cattle react to everyone on horseback, and the people remember what they saw.

## Who does what
- **Chuck** directs. He decides story, feel and priorities.
- **Claude** builds in branches and PRs, and may merge its own PRs once GitHub's checks pass.
- **Astra (Codex)** reviews, and publishes the web version. A merge does not publish anything.

## Where things stand
- **Live web version:** see the deployment table in STATUS. At the time of writing it lists Milestone 3.
- **main:** far ahead of that. GitHub makes a web, Windows and Linux build from every push to main.
- **Never tested on a real phone.** This is the most important open item.

## What you can play in main
1. **Opening ride.** Three strays, a walking herd, tired cattle that fall out behind.
2. **Camp and the first night.** Promises, supper, the watch, and a stampede if it rains. The first run always rains.
3. **Breakfast and Tom's verdict.**
4. **Day two, The Empty Saddles.** Read signs, face Julián, choose one of four ways out, lead six horses home.
5. **Extra rides.** Open roundup, stampede and the river crossing. Practice on the title screen opens the stampede, camp and day two without touching the save.

## Decided by Chuck
- Kit cut the Vela fence, on Ada's word.
- Juniper, the player's mare, was taken from Ruth's family.
- Pike is the first night's rider. He sings.
- The herd walks by day. It stands still only at water, on the bed ground or at night.
- Every animal reacts to every rider. A called hand works the whole bunch.
- Cattle ride into view from the screen edge. They never pop in.
- A hard gallop shakes one loose in the roundup only.

Do not reveal the first two early. The full story is in [docs/STORY.md](docs/STORY.md).

## Rules that keep the game itself
- Tracks lead to areas. Never point at a stray the player hasn't found.
- Nobody reacts to something they didn't see or hear about. Use `ledger.gd`.
- No scene needs a killing to resolve.
- One face per named person. Never reuse a crew sprite for a stranger.
- Ruth, Eli and the Velas need the collaborators named in the design draft before their scripts are final.

## Where the code lives
| File | Owns |
|---|---|
| `src/trail.gd` | Phases, input, camera, HUD and story cards. Keep additions small. |
| `src/herd.gd` | Strays, bolting, cut-offs, dropouts, called hands |
| `src/column.gd`, `src/nerves.gd` | The walking herd, and how animals react |
| `src/stampede.gd` | The night run |
| `src/rustle.gd`, `src/ledger.gd` | Day two, and who saw what |
| `src/range_land.gd`, `src/canvas.gd` | The range, depth, light and sprites |
| `src/record.gd` | The save. New fields need a default and a check. |

## Working on it
1. Start from current main. Check STATUS and open PRs.
2. Run `bash tools/check.sh` before and after. It needs Godot 4.7.2 on the path as `godot`. `SUITES="stampede" bash tools/check.sh` runs one suite.
3. Add a test, update STATUS, open a PR, wait for the checks.
4. Say what you could not test.

## Easy numbers to tune
| Feel | Where |
|---|---|
| Herd walking speed | `herd.gd` setup(), one number per mode |
| How strongly cattle react | `nerves.gd` rider() |
| Stampede length and difficulty | `stampede.gd` NEED, FAST and REACH |
| Bolting and the stamina reward | `herd.gd` BOLT and CUT_BONUS |

## Next, in order
1. Astra publishes main after a phone check. Back up saves first. Milestone 3 can't open day-two saves.
2. Chuck plays the stampede and says whether it is too easy, too hard or too short.
3. Pick one: cattle with habits, wages and tack, or fresh goals for repeat rides.
4. Chapter 2 continues at Fort Griffin: the count, Inés's offer and Kit's confession.
