extends SceneTree
const Ledger=preload("res://src/ledger.gd")
const Record=preload("res://src/record.gd")
var failures=0
func check(ok,label):
	if not ok:
		failures+=1
		printerr("FAIL: ",label)
func fresh(extra={}):
	var s=Record.DEFAULTS.duplicate(true)
	s.phase="result"
	s.merge(extra,true)
	return s
func _initialize():
	var s=fresh({"tally":"cuff","nell":1,"red":true,"mare":"sold"})
	Ledger.first_day(s)
	Ledger.first_day(s)
	check(s.deeds.size()==3,"first day is recorded once")
	check(Ledger.evidence(s)==["nell","mark"],"evidence from day one")
	check(Ledger.knows(s,"Pike","sold_gray") and not Ledger.knows(s,"Kit","sold_gray"),"a secret stays with those who saw it")
	Ledger.tell(s,"Kit","sold_gray")
	Ledger.tell(s,"Kit","sold_gray")
	check(Ledger.knows(s,"Kit","sold_gray") and Ledger.find(s,"sold_gray").told==["Kit"],"news is told once")
	Ledger.tell(s,"Stranger","sold_gray")
	Ledger.tell(s,"Kit","never")
	check(Ledger.valid(s.deeds),"ignore unknown people and deeds")
	var rec=Record.new()
	var back=rec.decode(JSON.parse_string(JSON.stringify(s)))
	check(back==s,"survives a save")
	for bad in [[{"act":"tally"}],[{"act":"nope","saw":[],"told":[],"proof":[]}],[{"act":"tally","saw":["Stranger"],"told":[],"proof":[]}],[3],[s.deeds[0],s.deeds[0]]]:
		check(rec.decode(fresh({"deeds":bad}))==null,"reject "+str(bad))
	check(rec.decode(fresh({"signs":["wire","wire"]}))==null,"duplicate sign")
	check(rec.decode(fresh({"phase":"string"}))==null,"a ride needs a deal")
	check(rec.decode(fresh({"dawn":{"kit":1}}))==null,"partial morning")
	check(rec.decode(fresh({"brought":1}))==null,"more brought than dropped")
	var old=rec.decode({"version":1,"phase":"result","tally":"book","kit":-1})
	check(old!=null and old.deeds==[] and old.dawn=={},"Milestone 3 save loads")
	print("Ledger failures: ",failures)
	quit(1 if failures else 0)
