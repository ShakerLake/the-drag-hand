# Visual checks
Use the dusk title and Pecan Hollow as references. Draw at 640 × 360. Keep nearest-neighbor pixel edges, Eczar headings and Lato labels. Follow canvas.gd tokens for dark ink #291c29, tan #ffe8b2 and gold #ffbc4b.

Reserve the gold star for the player, arrow for target and white ring for approach. Pair color with shape or words. Compare day and firelight scenes at actual phone size. Check silhouettes against grass, camp labels against tents and the journal against the lower viewer bar. Regenerate art in a copy and inspect the sprite sheet before replacing assets.

## Graphics pass
- One face per named person. Never reuse a crew sprite for a stranger or an enemy. Rows 15 to 22 of folk.png: Pike mounted, Pike, Julián, Inés, Ada, Vela rider, roan steer, white steer.
- Tall things are props with a foot position and are sorted with riders. Flat things belong in the ground bake. Both live in range_land.gd.
- At night use gloom and lamps in canvas.gd. Tint with shade(position). Do not lay a flat color over the world.
- Rebuild with `python game/tools/frontierart.py`, after campart.py. It keeps rows 0 to 14.
- Still wanted: riding poses for Julián and Inés, supper as a scene instead of a card, and a hand-drawn title for each chapter.
