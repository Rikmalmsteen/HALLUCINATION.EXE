extends RefCounted

# The machine has no moral model. It only records the operator's instruction.
signal decided(state: String)
var state := "ORIGINAL"
var locked := false

func decide(choice: String) -> void:
	if locked or not choice in ["APPROVED", "CORRECTED", "UNRESOLVED"]:
		return
	locked = true
	state = choice
	decided.emit(state)

func response() -> String:
	match state:
		"APPROVED": return "Your certainty has been added to the record.\nThe subject has been notified."
		"CORRECTED": return "Correction accepted.\nI have made the subject more like the record."
		"UNRESOLVED": return "No conclusion has been filed.\nThe subject will wait with us."
	return ""
