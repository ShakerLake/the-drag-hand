extends RefCounted
## Watch duty and volunteering for the chase are separate commitments.
## Read both 1C's camp ledger and the older single-visit slot.
static func plan(s: Dictionary) -> Dictionary:
	var kit = s.spent == "Kit" or "Kit" in s.done
	var lesson = s.spent == "Tom" or "Tom" in s.done
	var rested = s.spent == "rest"
	var late = s.nell < 0 and not kit and "roster" not in s.done
	var partner = 2 if s.nell > 0 else (1 if kit else 3)
	var trusted = s.nell > 0 or kit or lesson or s.hunt == "share"
	var stamina = 60 if late else (100 if rested else 77)
	var message = "Tom takes first relief. Call him for help."
	var offer = "Tom shakes his head. “I barely know you. I stay with the herd.”"
	var memory = "Tom kept to his post."
	if partner == 2:
		if "Nell" in s.done:
			message = "You covered Nell’s shift. She joins you."
			offer = "Nell tightens her cinch. “You took my shift. I’ll ride.”"
			memory = "Nell thanks you for her shift."
		elif s.hunt == "share":
			message = "You shared supper. Nell rides beside you."
			offer = "Nell grins. “You fed me. I’ll fetch her.”"
			memory = "Nell returns your tin plate."
		elif s.get("meal", "") == "biscuits" or (s.get("meal", "") == "" and "cook" in s.done and s.done.find("cook") < s.get("logbook", []).size() and "biscuit" in s.logbook[s.done.find("cook")]):
			message = "Nell joins you, still eating your biscuit."
			offer = "Nell pockets the last bite. “I owe you a ride.”"
			memory = "Nell asks for another biscuit."
		else:
			message = "You gave Nell credit. She rides beside you."
			offer = "Nell nods. “You spoke up for me. My turn.”"
			memory = "Nell remembers your toast."
	elif partner == 1:
		message = "Kit keeps his ferry promise. Call him."
		offer = "Kit nods. “I said I’d ride for you. I meant it.”"
		memory = "Kit saves you a seat."
	elif lesson:
		message = "Tom’s lesson keeps your cattle calm."
		offer = "Tom nods. “You learned that turn. I can leave you here.”"
		memory = "Tom sketches another turn."
	elif s.hunt == "share":
		message = "Tom saw you share. He takes first relief."
		offer = "Tom nods. “Saw you feed Nell. I’ll go.”"
		memory = "Tom brings you a plate."
	elif "roster" in s.done:
		message = "You checked the slate. Tom’s on time."
		offer = "Tom checks the slate. “I’m on herd duty. You go.”"
		memory = "Tom chalks up the next watch."
	if late:
		message = "Nell gave a false hour. Tom rode extra."
		if not trusted:
			offer = "Tom yawns. “I covered your hour. You chase him.”"
		memory = "Tom yawns over his coffee."
	var recap = ["Kit","Nell","Tom"][partner-1] + " answered your call." if s.watch_calls > 0 else "You turned the strays alone."
	if "lamp" in s.done:
		var rain = s.get("weather", "late") != "early"
		message += " Lamp holds in the rain." if rain else " Lamp lights the trail."
		memory += " “Lamp held up.”" if rain else " “Fine lamp.”"
		recap = "You had help." if s.watch_calls > 0 else "You rode alone."
	return {"partner":partner, "trusted":trusted, "lesson":lesson, "rested":rested,
		"stamina":minf(100, stamina + s.bond * 10), "message":message,
		"offer":offer, "breakfast":memory + " " + recap}
