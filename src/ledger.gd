extends RefCounted
## What was done, who saw it, who heard later and what proves it.
## People react only to a deed they saw or were told about. No scene access or file writes.
const PEOPLE = ["Kit","Nell","Tom","Ada","Moss","Inés","Julián","Pike"]
const PROOFS = ["book","nell","mark","wire","camp","strap"]
const ACTS = ["tally","read_mark","sold_gray","horses_traded","horses_reported","horses_taken","horses_sold","wire_ada","wire_kit","wire_hushed"]
const KEYS = ["act","saw","told","proof"]

static func find(s, act):
	for deed in s.deeds:
		if deed.act == act: return deed
	return null

static func note(s, act, saw=[], proof=[]):
	if find(s,act) != null: return
	s.deeds.append({"act":act,"saw":saw.duplicate(),"told":[],"proof":proof.duplicate()})

static func knows(s, who, act):
	var deed = find(s,act)
	return deed != null and (who in deed.saw or who in deed.told)

static func tell(s, who, act):
	var deed = find(s,act)
	if deed == null or who not in PEOPLE or knows(s,who,act): return
	deed.told.append(who)

# Everything the rider can put in front of someone, counted once.
static func evidence(s):
	var found = []
	for deed in s.deeds:
		for item in deed.proof:
			if item not in found: found.append(item)
	for item in s.signs:
		if item not in found: found.append(item)
	return found

# Turn the first day's answers into deeds. Older saves gain them at dawn on day two.
static func first_day(s):
	match s.tally:
		"book": note(s,"tally",["Kit","Ada"],["book"])
		"cuff": note(s,"tally",["Kit","Nell"] if s.nell>0 else ["Kit"],["nell"] if s.nell>0 else [])
		"coin": note(s,"tally",["Kit"])
	if s.red: note(s,"read_mark",[],["mark"])
	if s.mare == "sold": note(s,"sold_gray",["Pike"])

static func valid(deeds):
	var acts = []
	for deed in deeds:
		if typeof(deed) != TYPE_DICTIONARY or deed.size() != KEYS.size(): return false
		for key in KEYS:
			if not deed.has(key): return false
		if typeof(deed.act) != TYPE_STRING or deed.act not in ACTS or deed.act in acts: return false
		acts.append(deed.act)
		for pair in [["saw",PEOPLE],["told",PEOPLE],["proof",PROOFS]]:
			if typeof(deed[pair[0]]) != TYPE_ARRAY: return false
			for item in deed[pair[0]]:
				if item not in pair[1]: return false
	return true
