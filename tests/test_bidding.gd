extends RefCounted
class_name TestBidding

func run() -> int:
	var rules_script: Script = load("res://scripts/rules/BiddingRules.gd")
	var failures := 0
	failures += _test_is_bid_allowed_bounds_with(rules_script)
	failures += _test_last_bid_forbidden_rule_with(rules_script)
	failures += _test_forbidden_value_helper_with(rules_script)
	rules_script = null
	return failures

func _assert_true(cond: bool, label: String) -> int:
	if cond:
		print("✔ ", label); return 0
	print("✘ ", label); return 1

func _ints(values: Array) -> Array[int]:
	var output_values: Array[int] = []
	for value in values:
		output_values.append(int(value))
	return output_values

func _test_is_bid_allowed_bounds_with(rules_script: Script) -> int:
	var failures := 0
	var empty: Array[int] = _ints([])
	failures += _assert_true(not rules_script.call("is_bid_allowed", empty, 0, -1, 5, 4, true), "bid < 0 is rejected")
	failures += _assert_true(not rules_script.call("is_bid_allowed", empty, 0,  6, 5, 4, true), "bid > tricks is rejected")
	failures += _assert_true(    rules_script.call("is_bid_allowed", empty, 0,  0, 5, 4, true), "bid 0 allowed")
	failures += _assert_true(    rules_script.call("is_bid_allowed", empty, 0,  5, 5, 4, true), "bid max allowed")
	return failures

func _test_last_bid_forbidden_rule_with(rules_script: Script) -> int:
	var failures := 0
	var tricks := 5; var players := 4
	var partial: Array[int] = _ints([2, 1, 1])
	failures += _assert_true(not rules_script.call("is_bid_allowed", partial, 3, 1, tricks, players, true), "last bidder forbidden rejected")
	failures += _assert_true(    rules_script.call("is_bid_allowed", partial, 3, 0, tricks, players, true), "last bidder 0 allowed")
	failures += _assert_true(    rules_script.call("is_bid_allowed", partial, 3, 2, tricks, players, true), "last bidder 2 allowed")
	return failures

func _test_forbidden_value_helper_with(rules_script: Script) -> int:
	var failures := 0
	var tricks := 5; var players := 4
	var partial: Array[int] = _ints([2, 1, 1])
	if rules_script.has_method("forbidden_value_for_last_bid"):
		failures += _assert_true(rules_script.call("forbidden_value_for_last_bid", partial, tricks, players, true) == 1, "helper correct forbidden")
		var not_last: Array[int] = _ints([2, 1])
		failures += _assert_true(rules_script.call("forbidden_value_for_last_bid", not_last, tricks, players, true) == -1, "helper -1 when not last")
		failures += _assert_true(rules_script.call("forbidden_value_for_last_bid", partial, tricks, players, false) == -1, "helper -1 when rule off")
	else:
		print("ℹ helper forbidden_value_for_last_bid not present (skipping)")
	return failures
