extends RefCounted
## Roundup volunteers are distinct from the watch partner.
static func helper(s: Dictionary) -> int:
	if s.get("verdict","") in ["kept","repaired"]:return 1
	if s.nell > 0:return 2
	if s.tom > 0:return 3
	if s.kit > 0 and s.get("verdict","") != "broken":return 1
	return 0

static func card(g):
	if g.phase == "reckoning":
		g.card("Your word at breakfast","ADA BELL    /    THE COFFEE POT",[
			"Ada sets down her cup. “Kit wants a place on the roundup.",
			"Would you trust him with the far side of the herd?”",
			"Nell heard your promise. She waits for your answer."],
			[["“I’ll ride with Kit.”   •   Keep your word","keep_word"],
			["“Pick another hand.”   •   Break your word","break_word"]],19)
	elif g.phase == "saddle":
		match g.s.verdict:
			"broken":
				g.card("A slipped knot","NELL MERCER    /    THE PICKET LINE",[
					"“You gave him your word,” Nell says. “I heard it.”",
					"Kit steps away from Juniper, a strap in his hand.",
					"The saddle tilts. A loose cinch will cost you stamina."],
					[["Check the cinch   •   Ride without Kit","inspect_cinch"],
					["Ride on   •   Risk a loose saddle","ride_on"],
					["Apologize to Kit and take his next watch","make_amends"]],10)
			"repaired":
				g.card("A watch for a watch","KIT BELL    /    THE PICKET LINE",[
					"Nell writes your name over Kit’s on the watch slate.",
					"“I slacked your cinch,” Kit admits. He draws it snug.",
					"“I’ll take the first stray. We square?”"],
					[["Check Kit’s knot together","inspect_cinch"]],9)
			_:
				g.card("The far side","KIT BELL    /    THE PICKET LINE",[
					"“You put in that word for me.” Kit passes you the reins.",
					"“Let me bring the first stray in on the roundup.”",
					"Nell tips her cup to you both."],
					[["Check Juniper’s cinch and saddle up","inspect_cinch"]],9)

static func action(g,key) -> bool:
	if g.phase not in ["reckoning","saddle"]:return false
	var s = g.s
	if s.promise != "pledged":return false
	if g.phase == "reckoning":
		if s.verdict != "":return false
		match key:
			"keep_word":
				s.verdict = "kept"
				s.kit = maxi(1,s.kit+1)
			"break_word":
				s.verdict = "broken"
				s.kit = mini(-1,s.kit-1)
				s.nell -= 1
				s.cinch = "loose"
			_:return false
		g.enter("saddle")
		return true
	if s.verdict == "broken" and key == "make_amends":
		s.verdict = "repaired"
		s.kit = 1
		s.nell += 1
		s.cinch = "fixed"
		g.enter("saddle")
		return true
	if key == "inspect_cinch":
		s.cinch = "checked" if s.verdict == "kept" else "fixed"
	elif key != "ride_on" or s.verdict != "broken":
		return false
	g.enter("result")
	return true
