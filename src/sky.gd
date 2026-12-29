extends RefCounted
## The journal clock controls weather. Animation time never spends a camp turn.
const TWILIGHT = [
	Color("f69b461a"), Color("ef733734"), Color("a640454b"),
	Color("5a365e65"), Color("28225385")
]
const SHADOW = [Vector2(-109,0),Vector2(-86,0),Vector2(-86,-16),Vector2(-49,-16),
	Vector2(-49,-27),Vector2(-21,-27),Vector2(-21,-39),Vector2(18,-39),
	Vector2(18,-32),Vector2(44,-32),Vector2(44,-17),Vector2(73,-17),
	Vector2(73,-7),Vector2(105,-7),Vector2(105,7),Vector2(79,7),
	Vector2(79,17),Vector2(23,17),Vector2(23,26),Vector2(-54,26),
	Vector2(-54,14),Vector2(-79,14),Vector2(-79,10),Vector2(-109,10)]
const NIGHT = ["watch", "chase", "stampede"]
const EVENING = ["camp", "tracks"]

static func turn(s):
	return clampi(s.get("done", []).size(), 0, 4)

static func wet(s, phase):
	if phase == "stampede": return true
	var late = s.get("weather", "early") == "late"
	if phase in NIGHT: return late
	if phase not in EVENING: return false
	return late == (turn(s) >= 2)

static func label(s, phase):
	var hour = "4 PM"
	if phase in EVENING: hour = str(5 + turn(s)) + " PM"
	elif phase in NIGHT: hour = "12 AM"
	return hour + (" · Rain" if wet(s, phase) else " · Clear")

static func forecast(s):
	if s.get("weather", "early") == "late":
		return "Clear until 7 PM. Rain through watch."
	return "Rain until 7 PM. Clear through watch."

static func paint(g):
	var rain = wet(g.s, g.phase)
	var dark = g.phase in NIGHT
	if g.phase in EVENING:
		g.box(g.SCREEN, TWILIGHT[turn(g.s)])
	if not dark:
		_shadows(g, rain)
	if rain:
		g.box(g.SCREEN, Color("22335612") if dark else Color("233e6344"))
		_rain(g)

static func _shadows(g, rain):
	# Step-edged cloud shadows drift across the ground in world coordinates.
	var tint = Color("2727411b") if rain else Color("37264d11")
	var wind = 25 if rain else 11
	for i in 5:
		var x = floorf(fposmod(i * 387 + g.clock * wind - g.camera.x, 1120) - 240)
		var y = floorf(fposmod(i * 143 + 97 - g.camera.y, 610) - 120)
		g.draw_set_transform(Vector2(x,y))
		g.draw_colored_polygon(SHADOW, tint)
	g.draw_set_transform(Vector2.ZERO)


static func _rain(g):
	# Stagger two depths of streaks. Impacts burst into two pixels and a ripple.
	var t = floorf(g.clock * 30) / 30.0
	for i in 78:
		var near = i % 3 == 0
		var x = floorf(fposmod(i * 197 - t * (118 if near else 83) - g.camera.x, 648))
		var y = floorf(fposmod(i * 113 + t * (482 if near else 336) - g.camera.y, 376)) - 12
		var tint = Color("e5fbff93") if near else Color("c9e6fa65")
		var h = 4 if near else 2
		g.box(Rect2(x,y,1,h),tint)
		g.box(Rect2(x-1,y+h,1,h),tint)
	for i in 22:
		var beat = int(t * 12) + i * 7
		var frame = beat % 9
		if frame > 2:continue
		var cycle = floori(beat / 9.0)
		var x = floorf(fposmod(i*157 + cycle*211 - g.camera.x, 650))
		var y = floorf(fposmod(i*71 + cycle*137 - g.camera.y, 366))
		var color = Color("ecffff85") if frame < 2 else Color("d4f3ff42")
		g.box(Rect2(x-frame-1,y,3+2*frame,1),color)
		if frame == 1:
			g.box(Rect2(x-3,y-2,1,1),color)
			g.box(Rect2(x+3,y-2,1,1),color)
