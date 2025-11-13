extends SceneTree
class_name TestRunner

func _initialize() -> void:
	var total_failures: int = 0
	total_failures += _run("test_bidding", "res://tests/test_bidding.gd")
	total_failures += _run("test_round_play", "res://tests/test_round_play.gd")
	total_failures += _run("test_round_redo", "res://tests/test_round_redo.gd")
	print("[TestRunner] Failures: ", total_failures)
	quit(total_failures)

func _run(test_name: String, script_path: String) -> int:
	var script: Script = load(script_path)
	assert(script != null, "TestRunner: could not load %s" % script_path)

	var test_instance: Object = script.new()
	assert(test_instance != null, "TestRunner: could not instantiate %s" % script_path)
	assert(test_instance.has_method("run"), "TestRunner: %s has no run() method" % script_path)

	var result = test_instance.call("run")

	var failures: int
	if typeof(result) == TYPE_INT:
		failures = result
	else:
		print("ℹ Test '%s' returned non-int; treating as 1 failure" % test_name)
		failures = 1

	# drop refs so RefCounted can clean up
	test_instance = null
	script = null

	if failures == 0:
		print("✔ ", test_name)
	else:
		print("✘ ", test_name, " (", failures, " failures)")
	return failures
