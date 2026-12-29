extends SceneTree
const Watch = preload("res://src/watch_rules.gd")
var errors = 0

func check(ok, label):
	if not ok:
		push_error(label)
		errors += 1

func _initialize():
	for score in [-1, 0, 1]:
		for visits in [[], ["Tom"], ["Kit"], ["Kit","Tom"], ["roster"], ["Nell"]]:
			for spent in ["", "rest", "Kit", "Tom"]:
				for hunt in ["", "share"]:
					var s = {"nell":score, "done":visits, "spent":spent, "hunt":hunt, "bond":1, "watch_calls":0}
					var before = s.duplicate(true)
					var w = Watch.plan(s)
					var k = spent == "Kit" or "Kit" in visits
					var t = spent == "Tom" or "Tom" in visits
					var late = score < 0 and not k and "roster" not in visits
					check(w.partner == (2 if score > 0 else (1 if k else 3)), "duty order")
					check(w.trusted == (score > 0 or t or k or hunt == "share"), "chase")
					check(w.stamina == (70 if late else (100 if spent == "rest" else 87)), "energy")
					check(w.lesson == t and w.rested == (spent == "rest"), "modifiers")
					check(before == s, "mutated input")
					s.watch_calls = 1
					check(Watch.plan(s).breakfast != w.breakfast, "watch call")
					var lit = s.duplicate(true)
					lit.done.append("lamp")
					for calls in [0,1]:
						lit.watch_calls = calls
						lit.erase("weather")
						var fallback = Watch.plan(lit)
						for weather in ["early", "late"]:
							lit.weather = weather
							var result = Watch.plan(lit)
							check(result.message.begins_with(w.message), "preserve watch reason")
							check(result.trusted == w.trusted and result.partner == w.partner, "lamp leaves duty unchanged")
							check(("rain" in result.message) == (weather == "late"), "rain timing")
							check(("held up" in result.breakfast) == (weather == "late"), "lamp recollection")
							check(("alone" in result.breakfast) == (calls == 0), "lamp recap")
							check("lamp" in result.breakfast.to_lower(), "lamp at breakfast")
							if weather == "late":
								check(result == fallback, "legacy weather")
							for field in ["offer","message","breakfast"]:
								check(result[field].length() <= 68, result[field])
	var day = {"nell":0, "spent":"", "hunt":"", "bond":0, "watch_calls":0,
		"done":["fish","cards","mare","cook"], "logbook":["","","","Two portions of stew."]}
	var stew = Watch.plan(day)
	day.nell = 1
	day.logbook[3] = "Nell takes a biscuit."
	day["meal"] = "biscuits"
	var biscuit = Watch.plan(day)
	check(not stew.trusted and biscuit.trusted and "biscuit" in biscuit.breakfast, "fourth turn")
	print("Watch rule failures: ",errors)
	quit(1 if errors else 0)
