## The arithmetic behind a gate such as "+5", "-8" or "x2".
class_name GateRule
extends RefCounted


static func is_good(rule: String) -> bool:
	return not rule.begins_with("-")


static func apply(rule: String, count: int) -> int:
	var amount := rule.substr(1).to_int()
	match rule[0]:
		"+": return count + amount
		"x": return count * amount
	return count - amount


static func label(rule: String) -> String:
	return rule.replace("x", "×").replace("-", "−")
