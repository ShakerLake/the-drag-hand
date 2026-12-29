extends RefCounted
const Ledger = preload("res://src/ledger.gd")
## Slot for a single local campaign. Checkpoint only at explicit story boundaries.
const PATH = "user://bell_1.json"
const STEPS = ["drive","tally","credit","camp","tracks","rabbit","watch","stampede","incident","chase","morning","reckoning","saddle","result","empty","signs","parley","string","supper","second"]
const DEFAULTS = {"version":1,"phase":"drive","tally":"","nell":0,"kit":0,"tom":0,"coin":0,"spent":"","hunt":"","passed":false,"scares":0,"saved":0,"seconds":0,"helper":"","red":false,"watch_calls":0,"mare":"","done":[],"logbook":[],"bond":0,"rations":0,"best":0,"meal":"","weather":"late","layout":1,"promise":"","verdict":"","cinch":"",
	"deeds":[],"signs":[],"deal":"","string":0,"owed":"","vela":0,"suspicion":0,"dawn":{},"dropped":0,"brought":0,"stampede":""}
const SIGNS = ["camp","wire","strap"]
const ACTIVITIES = ["Kit","Nell","Tom","hunt","fish","cook","mare","roster","song","cards","lamp"]
const OPTIONS = {
	"promise":["","pledged","declined"], "verdict":["","kept","broken","repaired"],
	"cinch":["","checked","loose","fixed"],
	"deal":["","terms","report","quiet","pike"],"owed":["","kept","broken"],"stampede":["","turned","ran"],
	"weather":["early","late"],"meal":["","biscuits","stew"], "phase": STEPS, "tally":["","book","coin","cuff"], "helper":["","Kit","Nell","Tom"],
	"hunt":["","share","sell","spare"], "mare":["","lost","rescued","sold","caught"]
}
var data = DEFAULTS.duplicate(true)
var recovered = false
var slot: String

func _init(path: String = PATH):
	slot = path

# Decode into fresh defaults so a partial legacy slot cannot inherit another run's choices.
func decode(raw):
	if typeof(raw) != TYPE_DICTIONARY or not raw.has("version") or not raw.has("phase"):
		return null
	var state = DEFAULTS.duplicate(true)
	for key in DEFAULTS:
		if not raw.has(key): continue
		var value = raw[key]
		if typeof(DEFAULTS[key]) == TYPE_INT:
			# JSON numbers come back as floats.
			if typeof(value) not in [TYPE_FLOAT, TYPE_INT]: return null
			if not is_finite(value) or abs(value) > (4294967295 if key=="layout" else 2147483647) or value != int(value): return null
			if value < 0 and key not in ["kit","nell","tom","vela"]: return null
			value = int(value)
		elif typeof(value) != typeof(DEFAULTS[key]):
			return null
		if OPTIONS.has(key) and value not in OPTIONS[key]: return null
		state[key] = value
	if state.version != 1 or state.best > 5: return null
	if state.verdict != "" and state.promise != "pledged":return null
	if state.phase == "reckoning" and (state.promise != "pledged" or state.verdict != ""):return null
	if state.phase == "saddle" and state.verdict == "":return null
	if not day_two(state): return null
	if state.done.size() > 4 or state.done.size() != state.logbook.size(): return null
	for i in state.done.size():
		var activity = state.done[i]
		if typeof(activity) != TYPE_STRING or activity not in ACTIVITIES or state.done.find(activity) != i:
			return null
		if typeof(state.logbook[i]) != TYPE_STRING: return null
	if not raw.has("meal") and "cook" in state.done:
		state.meal = "biscuits" if "biscuit" in state.logbook[state.done.find("cook")] else "stew"
	return state

# Milestone 4 fields. A slot without them is a first-day save and passes with the defaults.
static func day_two(state):
	if not Ledger.valid(state.deeds) or state.string > 6 or state.brought > state.dropped: return false
	for i in state.signs.size():
		if state.signs[i] not in SIGNS or state.signs.find(state.signs[i]) != i: return false
	if state.phase in ["string","supper","second"] and state.deal == "": return false
	for key in state.dawn:
		var value = state.dawn[key]
		if key not in ["kit","nell","tom","coin"] or typeof(value) not in [TYPE_INT,TYPE_FLOAT]: return false
		if not is_finite(value) or value != int(value) or abs(value) > 2147483647: return false
		state.dawn[key] = int(value)
	return state.dawn.is_empty() or state.dawn.size() == 4

func read_slot(path):
	var file = FileAccess.open(path,FileAccess.READ)
	if not file: return null
	var parser = JSON.new()
	if parser.parse(file.get_as_text()) != OK: return null
	return decode(parser.data)

func keep(phase):
	var candidate = data.duplicate(true)
	candidate.phase = phase
	if decode(candidate) == null: return false
	var stage = slot + ".tmp"
	var backup = slot + ".bak"
	var file = FileAccess.open(stage,FileAccess.WRITE)
	if not file: return false
	var wrote = file.store_string(JSON.stringify(candidate))
	file.flush()
	var valid = wrote and file.get_error() == OK
	file.close()
	if not valid or read_slot(stage) != candidate: return false

	# If interrupted between renames, resume reads the last complete checkpoint.
	# Never rotate a damaged primary onto a good backup.
	if read_slot(slot) != null:
		if DirAccess.rename_absolute(slot,backup) != OK: return false
	if DirAccess.rename_absolute(stage,slot) != OK: return false
	data.phase = phase
	recovered = false
	return true

func resume():
	var saved = read_slot(slot)
	recovered = false
	if saved == null:
		saved = read_slot(slot + ".bak")
		if saved == null: return false
		recovered = true
	# Trail holds an alias to this dictionary.
	data.clear()
	data.merge(saved)
	return true
