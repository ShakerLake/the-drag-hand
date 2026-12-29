# The Drag Hand · The Eighth Stray
See [current work and deployment](STATUS.md), [team agreement](AGENTS.md) and [Claude onboarding](CLAUDE.md). GitHub changes do not automatically deploy.

A single-player Godot 4 slice of the first day on the Bell drive. Milestone 3 includes the 3200 × 1920 Medina Range, a camp, a short hunt, a watch, a possible chase, breakfast, the first promotion and a repeatable 12-head roundup. The rest of the northbound campaign is still in design.

## Play

Import project.godot in Godot 4.7.2 and press F5. Use the Compatibility renderer. For Windows, extract both the EXE and its PCK into the same folder and run TheDragHand.exe. On Linux x86-64, run chmod +x TheDragHand.x86_64 if needed, then launch it. The single-file web edition requires a current WebGL 2 browser with gzip DecompressionStream support. On phones use the private web link in landscape.

| Action | Keyboard | Gamepad | Touch |
| --- | --- | --- | --- |
| Move | WASD or arrows | Left stick or D-pad | Drag the left side |
| Speed up | Hold Shift | RT or RB | Hold Ride or Run |
| Call, talk, inspect | Space or E | A | Labeled action button |
| Choose | Arrows then Enter, number or click | D-pad then A | Tap the line |
| Pause or back | P or Esc | Start or B | Pause in play, back in menus |
| Range chart | Tab | Y | Tap the minimap |
| Sound or guide | M or H | Pause menu | Pause menu |

The gold star is you. Check the highlighted landmarks for tracks. The guide only marks a nearby steer. The white ring is a good place to approach from. Keep moving into that gap and let the animal turn away. Sweep behind a stray to change its heading. If a steer doubles back, loop around outside its flight zone. Ease the strays toward the green cluster on your chart. When they see their herd they will drift in on their own. Get close to a stray before calling a hand. To earn Flank, personally pressure at least two steers from behind and never fully drain your mare. The HUD tracks the head you have worked. You can retry after breakfast without replaying your choices.

At camp, walk close to a hand or tap a label. Spend up to four turns. Journal (J) shows your crew, horse, supplies and completed visits. Use the fire or journal to begin watch. For the hunt, follow the three sets of tracks northwest. On watch, bring the two strays back. If you choose to ride after the thief, gallop left immediately and close with the gray horse. You can decline this timed event. The game continues if you lose her.

## Pecan Hollow

Visit camp on the title screen gives you an isolated practice run with $2 and a sample cuff tally. You can play through the watch and crossing here without replacing your story. Use Continue for the original campaign. Existing saves at breakfast or later can use Visit camp to explore the new content.

- Kit helps with the ferry. Nell can become a witness. Tom teaches calmer handling. Check the roster for a second chance if you made an enemy.
- Play Twenty-one for one fictional dollar or play free. Hit draws, Stand resolves. Win to earn Kit’s trust. Escape stands during a hand.
- Try the creek timing challenge, cook for the crew, sing a four-note melody, or look after Juniper. Her bond improves starting stamina on watch.
- At the day’s verdict, Cross the Medina is a five-decision route challenge. Choose the calmer channel or spend a ration to guarantee passage. Your best group count persists in story mode.
- src/evening.gd contains the new camp, the minigames and the crossing. When regenerating art, run campart.py to create the camp and extended sprite sheet.

## Checkpoints

There is one local story slot, user://bell_1.json. The campaign checkpoints at scene boundaries. Continue restarts the saved scene. A new ride replaces the old checkpoint after confirmation. Practice and roundup runs have no mid-run saves. Browser storage is local to the browser and origin. Private browsing, file previews or clearing website data can prevent retention. The web, Windows and Linux versions do not share progress.

## Build and test

The project has no third-party plug-ins. Install matching Godot export templates. From this folder, for example:

```sh
mkdir -p ../build/web ../build/windows
godot --headless --import
godot --headless --export-release Web
godot --headless --export-release Windows
godot --headless --export-release Linux
TRAIL_TEST=1 XDG_DATA_HOME="$(mktemp -d)" godot --headless --script tests/smoke.gd
```

Run the test on Linux with isolated data as shown. It writes a test checkpoint. The Web preset produces conventional static web files. Serve those files together. The included optional Python script in tools folds them into the standalone HTML from the package parent directory.

## Project map

- src/herd.gd owns steering, short-range separation, stamina, assistance and the herd count.
- src/record.gd owns the save schema and supported story checkpoints.
- src/trail.gd runs input, story transitions, the simulation loop, scene staging and dialogue.
- src/canvas.gd supplies drawing helpers for sprites, labels, menus and touch controls.
- art, sound and fonts contain ready-to-import assets. No generation step is required.
- tests/smoke.gd covers both trial outcomes, delegation, a retry, relationship choices, checkpoint restoration, hunting, pursuit and the full roundup.

The current small herd uses pairwise avoidance. Before scaling to hundreds, use a spatial index and keep distant animals in counted groups. Camp has a separate map. The hunt reuses the pasture. Scenery such as shrubs is decorative. The pasture rails, camp bounds and gate constrain movement. No native mobile or Steam integration is included.

## Credits

Original game art, story and synthesized audio for this project. Engine and typeface notices are included in LICENSE.txt and fonts. The source uses Eczar Bold for headings and Lato Bold for text.

## Optional asset rebuild

The tools folder is ignored by Godot. Run the Python scripts from the directory containing game. The art and sound files are included for normal development. The generators overwrite them. Back up hand edits before using these commands. Python dependencies for regeneration are Pillow, NumPy and SciPy, plus the ffmpeg command.

```sh
python game/tools/campart.py
python game/tools/audio.py
ffmpeg -y -i game/sound/trail.wav -c:a libvorbis -q:a 4 game/sound/trail.ogg
rm game/sound/trail.wav
# After exporting Web as described above
python game/tools/bundle.py
```

## Development
Start with [AGENTS.md](AGENTS.md) and the [current assignments](docs/BACKLOG.md). Run `bash tools/check.sh` on Linux for an isolated baseline check. The deployment wrapper lives separately from this Godot archive.

## 2B • Last light
Camp starts at 5 PM. Each activity advances the clock one hour. Walking and reading cost nothing. The weather changes at 7 PM. New story rides roll one of two forecasts. Visit camp and older saves start clear with rain due at seven.

Hunt before rain or wait for it to pass. Stand closer to wet prints. Walk near the rabbit or follow it southwest if it bolts. Trim the lantern at the fire to extend your glow and reveal distant strays on the map. Rain makes watch cattle more sensitive to a galloping horse. Your partner remembers lantern duty at breakfast.
