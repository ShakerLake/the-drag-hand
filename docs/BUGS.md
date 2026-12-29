# 2A review
B01 and B02 below were addressed and regression tested. Original reproduction notes follow.
- B01 • High. evening.gd 70–85 and 103–115. open guards normal entry, but reward handlers can mutate before finish rejects duplicates or a fifth task. Invoke Kit twice and after four completed tasks. Assert unchanged trust, receipts, turns and checkpoint on rejection.
- B02 • High. record.gd 4–20 and evening.gd 82. A malformed v1 can pass the phase check with mismatched done and logbook. Replay a receipt from a truncated journal fixture. Expect safe recovery. Simulate an interrupted write and recover the last valid slot.
- Mobile toolbar overlap • web adjustment deployed separately. Simulated landscape passed Ride out and Take the reins. Physical iPhone retest pending, including Visit camp and touch controls.

# M3 audit
A01 to A06 fixed and regression tested on claude/m3-audit-fixes. Reproduction notes are in [AUDIT_M3](AUDIT_M3.md). Phone checks remain open.
