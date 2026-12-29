# Integration boundaries
main.tscn runs trail.gd, which inherits drawing helpers from canvas.gd. Trail dispatches input, advances phases and drives physics and UI. Herd handles livestock. Evening handles camp and crossing and calls back into Trail. The active dictionary s aliases run.data. Record writes version 1 to user://bell_1.json.

## 2A interfaces
- Camp request takes an activity ID, choice and current state. Validate availability, resources and remaining turns before any reward. Return a rejection or a complete change set. Commit once through the owner. Keep done and logbook aligned. Normalize alternate outcomes to one activity ID.
- Watch rules take a read-only snapshot and return eligible helpers, reasons and modifiers. No scene access or file writes. watch_rules.gd returns the plan, offer and breakfast recap. Record migrates legacy meal receipts.
- Lead owns save migration and checkpoint policy. Decode into defaults, validate, then swap. Preserve known good data on write failure. Practice never touches the story file.
- UI receives labels and action IDs. Keep gameplay independent of input device. The hosted mobile sizing wrapper is separate. Preserve Fit and Larger on web updates.

## 2B
sky.gd derives camp time from completed activities. The save stores early or late rain and lamp in the activity ledger. The forecast persists through scene restarts. The hunt restarts at the first print. Trail applies spotting distance and herd response at midnight. Watch rules handle the companion recap.

## M3
Keep herd.gd SEARCH and range_land.gd NAMES in the same order. The drive uses the first three districts with seeded offsets up to 70 pixels per axis. The roundup rerolls all twelve. Sight is 280 pixels. field_map.gd draws the chart. Watch uses separate smaller bounds.

record.gd defaults missing v1 fields for layout, promise, verdict and cinch. Continue restores a scene and its layout. Live positions and chart exploration reset. loyalty.gd selects roundup volunteers separately from watch_rules.gd. Keep practice and bonus runs isolated from story writes.

## The walking herd
column.gd holds the route, the pace and each animal's place in the line. herd.gd uses it for drive and roundup and leaves it null on watch. Ask herd.goal(position) for the nearest part of the herd. Do not aim at CENTER, which is only the night bed ground. The route also shapes the painted trail in range_land.gd, so keep it 200 pixels from the opening strays.

## M4 • day two
ledger.gd holds deeds: act, saw, told, proof. One entry per act. Reactions must ask knows(). It has no scene access. first_day() converts M3 answers when day two starts.

rustle.gd owns phases empty, signs, parley, string, supper and second. Trail keeps only hooks for movement, actors, HUD and cards. settle() is the single commit for a ride. Signs save as they are read. Horses restart with the scene.

record.gd adds deeds, signs, deal, string, owed, vela, suspicion and dawn, all with defaults. dawn keeps trust and money from the morning so day two can be ridden again without stacking rewards.

## Dropouts
A dropout is a lot entry with drop set, moved out of the column so the head count stays true. in_pen(), total() and qualified() ignore dropouts. Use dropped() and brought_up() for them. nearest() and call_hand() treat them like any spotted steer.

## Nerves
nerves.gd moves an animal off its place and back again. column.gd keeps one record per walking animal, herd.gd one per bedded animal and one per returned stray. herd.jostle() runs them all from one list of riders. Working hands count as quiet riders. herd.bunch() lists the strays a called hand is working. Do not hide unseen cattle when drawing. Leave out their markers instead.

## Shaken loose
herd.pound() measures galloping inside the column. shake_loose() moves an animal from the column into lot with loose set. Unlike a dropout it is seen at once and counts in total() and in_pen(), so the ride waits for it. Tune SHAKE and SHAKE_LIMIT in herd.gd.

## Stampede
stampede.gd owns the run: a leader with a heading, a path the others follow, press() for how riders bend him and one commit in leave(). bonus rides end on the unsaved phase calm. Trail hooks are small. herd.gd owns the cut-off: BOLT, CUT_BONUS and cuts. The same rules can drive a breakaway at the river in chapter 3.
