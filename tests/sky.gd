extends SceneTree
const Weather = preload("res://src/sky.gd")
var failures = 0
func check(ok, detail):
	if not ok:
		failures += 1
		push_error(detail)
func _initialize():
	for weather in ["early","late"]:
		var s = {"weather":weather, "done":[]}
		check(Weather.forecast(s).length()<=50,"forecast overflow")
		for turn in 5:
			var wet = turn < 2 if weather=="early" else turn>=2
			for phase in ["camp","tracks"]:
				check(Weather.wet(s,phase)==wet,phase+" schedule")
				check(Weather.label(s,phase)==str(5+turn)+" PM · "+("Rain" if wet else "Clear"),phase+" clock")
			for phase in ["watch","chase"]:
				check(Weather.wet(s,phase)==(weather=="late"),phase+" night schedule")
			check(not Weather.wet(s,"drive"),"drive always fair")
			s.done.append(turn)
	print("Weather failures: ",failures)
	quit(1 if failures else 0)
