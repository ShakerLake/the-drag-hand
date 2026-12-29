extends SceneTree
const Loyalty = preload("res://src/loyalty.gd")
const Record = preload("res://src/record.gd")
var failures = 0

class Table:
	var s = Record.DEFAULTS.duplicate(true)
	var phase = "reckoning"
	var choices = []
	var checkpoint = {}
	func enter(next):
		phase = next
		s.phase = next
		checkpoint = s.duplicate(true)
	func card(_title,_who,_body,options,_row=-1):
		choices = options.map(func(option): return option[1])

func check(test,label):
	if not test:
		failures += 1
		printerr("FAIL: ",label)

func act(g,key):
	g.choices.clear()
	Loyalty.card(g)
	check(key in g.choices,"missing button "+key)
	check(Loyalty.action(g,key),"unhandled "+key)
	check(g.checkpoint == g.s,"checkpoint "+key)
	var saved = g.s.duplicate(true)
	Loyalty.action(g,key)
	check(saved == g.s, "repeated "+key)
	var loaded = Record.new().decode(g.checkpoint)
	check(loaded == saved, "decode "+key)
	g.s = loaded

func _initialize():
	var neutral = Table.new()
	var rec = Record.new()
	neutral.s.layout=4294967295
	check(rec.decode(neutral.s)!=null,"max seed")
	neutral.s.layout+=1
	check(rec.decode(neutral.s)==null,"invalid seed")
	check(Loyalty.helper(neutral.s) == 0, "no ally")
	for promise in ["","declined"]:
		neutral.s.promise = promise
		check(not Loyalty.action(neutral,"keep_word"),"no pledge")
	neutral.s.tom = 1
	check(Loyalty.helper(neutral.s) == 3,"Tom")
	neutral.s.nell = 1
	check(Loyalty.helper(neutral.s) == 2,"Nell")
	for ending in ["keep","risk","inspect","repair"]:
		var g = Table.new()
		g.s.promise = "pledged"
		g.s.kit = 2
		g.s.nell = 1
		check(not Loyalty.action(g,"make_amends"),"premature repair")
		if ending == "keep":
			act(g,"keep_word")
			check(g.phase == "saddle" and g.s.verdict == "kept" and Loyalty.helper(g.s) == 1,"Kit joins")
			act(g,"inspect_cinch")
			check(g.s.cinch == "checked","ordinary check")
		else:
			act(g,"break_word")
			check(g.phase == "saddle" and g.s.verdict == "broken" and g.s.nell == 0 and g.s.kit < 0,"witness and rival")
			check(Loyalty.helper(g.s) == 0, "no support")
			match ending:
				"risk":
					act(g,"ride_on")
					check(g.s.cinch == "loose","sabotage")
				"inspect":
					act(g,"inspect_cinch")
					check(g.s.cinch == "fixed" and g.s.verdict == "broken","repair tack only")
				"repair":
					act(g,"make_amends")
					check(g.s.verdict == "repaired" and g.s.nell == 1 and Loyalty.helper(g.s) == 1,"repair trust")
					act(g,"inspect_cinch")
					check(g.s.cinch == "fixed","Kit fixes tack")
		check(g.phase == "result","result "+ending)
	print("Loyalty failures: ",failures)
	quit(1 if failures else 0)
